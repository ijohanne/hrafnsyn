defmodule Mix.Tasks.Security do
  use Mix.Task

  alias Mix.Dep.Lock

  @shortdoc "Runs the local dependency and Phoenix security checks"
  @moduledoc """
  Runs the blocking local scanners and writes their reports to `tmp/security/`.

  Raw scanner reports are retained. The known Gun catalog alias is classified
  as source-fixed only after validating the pinned Cowlib source and encoder.
  Sobelow reports the production HTTPS configuration handled by ProxySSL.
  See `docs/dependency-security.md` for the scope of that finding.
  """

  @requirements ["loadpaths"]
  @reviewed_gun_version "2.7.0"
  @fixed_cowboy_repo "https://github.com/ninenines/cowboy.git"
  @fixed_cowboy_ref "3a630c07e1521abf63a1b9ea080509aa1337b60d"
  @fixed_cowlib_repo "https://github.com/ninenines/cowlib.git"
  @fixed_cowlib_ref "a3b15e29b3067644bfd580246c87f7af7a90b3b8"
  @fixed_encoder_sha256 "8bea38f7ede96e4a404e37d53e27613f1ce6ed4a3b967674a5ca7d3019dc30aa"
  @catalog_aliases ~w(EEF-CVE-2026-43966 GHSA-w4f7-4cxr-rv3c CVE-2026-43966)
  @sobelow_https_finding %{
    "type" => "Config.HTTPS: HTTPS Not Enabled",
    "file" => "config/prod.exs",
    "line" => 0
  }

  @impl Mix.Task
  def run(_args) do
    ensure_reviewed_sources!()
    ensure_no_sobelow_fingerprint_skips!()

    report_dir = Path.expand("tmp/security")
    File.mkdir_p!(report_dir)

    checks = [
      {"Hex retirement", "mix", ["hex.audit"], "hex-audit.log"},
      {"MixAudit", "mix", ["deps.audit", "--format", "json"], "mix-audit.json"},
      {"OSV-Scanner", "osv-scanner",
       ["scan", "source", "--lockfile=mix.lock", "--format=json", "--config", "osv-scanner.toml"],
       "osv-scanner.json"},
      {"Sobelow", "mix",
       [
         "sobelow",
         "--private",
         "--format",
         "json",
         "--threshold",
         "low",
         "--exit",
         "medium",
         "--skip"
       ], "sobelow.json"}
    ]

    failures = Enum.flat_map(checks, &run_check(&1, report_dir))

    if failures != [] do
      Mix.raise("security checks failed: #{Enum.join(failures, ", ")}")
    end
  end

  defp run_check({name, command, args, report_name}, report_dir) do
    report = Path.join(report_dir, report_name)

    case System.find_executable(command) do
      nil ->
        File.write!(report, "#{command} executable not found; enter the Nix developer shell\n")
        Mix.shell().error("#{name}: missing scanner (#{Path.relative_to_cwd(report)})")
        [name]

      executable ->
        execute_check(name, executable, args, report)
    end
  end

  defp execute_check(name, executable, args, report) do
    {output, status} =
      System.cmd(executable, args, env: [{"MIX_ENV", Atom.to_string(Mix.env())}])

    File.write!(report, output)

    cond do
      status == 0 ->
        Mix.shell().info("#{name}: passed (#{Path.relative_to_cwd(report)})")
        []

      status == 1 and source_fixed_catalog_only?(name, output) ->
        Mix.shell().info(
          "#{name}: source-fixed Cowlib alias retained in raw report " <>
            "(#{Path.relative_to_cwd(report)})"
        )

        []

      status == 1 and name == "Sobelow" and proxy_ssl_finding_only?(output) ->
        Mix.shell().info(
          "Sobelow: ProxySSL handles the reported production HTTPS check " <>
            "(#{Path.relative_to_cwd(report)})"
        )

        []

      true ->
        Mix.shell().error("#{name}: exit #{status} (#{Path.relative_to_cwd(report)})")
        [name]
    end
  end

  @doc false
  def source_fixed_catalog_only?(name, output) do
    case Jason.decode(output) do
      {:ok, %{"vulnerabilities" => vulnerabilities}} when name == "MixAudit" ->
        vulnerabilities != [] and
          Enum.all?(vulnerabilities, fn finding ->
            finding["dependency"]["package"] == "gun" and
              finding["dependency"]["version"] == @reviewed_gun_version and
              finding["advisory"]["id"] == "GHSA-w4f7-4cxr-rv3c"
          end)

      {:ok, %{"results" => results}} when name == "OSV-Scanner" ->
        packages = Enum.flat_map(results, &Map.get(&1, "packages", []))
        findings = Enum.filter(packages, &(Map.get(&1, "vulnerabilities", []) != []))

        findings != [] and
          Enum.all?(findings, fn finding ->
            finding["package"]["name"] in ~w(gun cowlib) and
              Enum.all?(finding["vulnerabilities"], &(&1["id"] in @catalog_aliases))
          end)

      _ ->
        false
    end
  end

  @doc false
  def proxy_ssl_finding_only?(output) do
    case Jason.decode(output) do
      {:ok,
       %{
         "findings" => %{"high_confidence" => [@sobelow_https_finding], "medium_confidence" => []}
       }} ->
        true

      _ ->
        false
    end
  end

  @doc false
  def ensure_reviewed_sources!(lock \\ Lock.read()) do
    case lock[:gun] do
      {:hex, :gun, @reviewed_gun_version, _, _, _, _, _} -> :ok
      _ -> Mix.raise("gun changed; review the source-fixed Cowlib advisory classification")
    end

    ensure_fixed_cowboy!(lock)
    ensure_fixed_cowlib!(lock)
    ensure_osv_config!()
  end

  defp ensure_fixed_cowboy!(lock) do
    case lock[:cowboy] do
      {:git, @fixed_cowboy_repo, @fixed_cowboy_ref, _opts} -> :ok
      _ -> Mix.raise("cowboy must resolve to the reviewed upstream pipelining fix")
    end
  end

  defp ensure_fixed_cowlib!(lock) do
    case lock[:cowlib] do
      {:git, @fixed_cowlib_repo, @fixed_cowlib_ref, _opts} -> :ok
      _ -> Mix.raise("cowlib must resolve to the reviewed upstream encoder fix")
    end

    source_hash =
      :sha256
      |> :crypto.hash(File.read!("deps/cowlib/src/cow_http_struct_hd.erl"))
      |> Base.encode16(case: :lower)

    if source_hash != @fixed_encoder_sha256 do
      Mix.raise("cowlib encoder source differs from the reviewed upstream fix")
    end

    Enum.each(Enum.to_list(0..31) ++ Enum.to_list(127..255), fn byte ->
      rejects? =
        try do
          :cow_http_struct_hd.item({:item, {:string, <<"check", byte, "header">>}, []})
          false
        rescue
          FunctionClauseError -> true
        end

      unless rejects?, do: Mix.raise("cowlib encoder accepts non-VCHAR byte #{byte}")
    end)
  end

  defp ensure_osv_config! do
    comments_only? =
      "osv-scanner.toml"
      |> File.stream!()
      |> Stream.map(&String.trim/1)
      |> Enum.all?(&(&1 == "" or String.starts_with?(&1, "#")))

    unless comments_only?,
      do: Mix.raise("OSV-Scanner must report all advisory and package results")

    :ok
  end

  defp ensure_no_sobelow_fingerprint_skips! do
    case File.lstat(".sobelow-skips") do
      {:error, :enoent} -> :ok
      _ -> Mix.raise("Sobelow fingerprint skips require security review")
    end
  end
end
