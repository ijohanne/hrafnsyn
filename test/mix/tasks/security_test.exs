defmodule Mix.Tasks.SecurityTest do
  use ExUnit.Case, async: true

  alias Mix.Dep.Lock
  alias Mix.Tasks.Security

  test "a changed Gun version requires a new advisory review" do
    lock = Map.update!(Lock.read(), :gun, &put_elem(&1, 2, "2.7.1"))

    assert_raise Mix.Error, ~r/gun changed; review the source-fixed Cowlib/, fn ->
      Security.ensure_reviewed_sources!(lock)
    end
  end

  test "the reviewed fixed source needs no date-based exception" do
    assert :ok = Security.ensure_reviewed_sources!()
    refute File.read!("osv-scanner.toml") =~ "[[IgnoredVulns]]"
    refute File.exists?(".sobelow-skips")
  end

  test "a different Cowlib source cannot reuse the fixed-source classification" do
    lock = Map.update!(Lock.read(), :cowlib, &put_elem(&1, 2, String.duplicate("0", 40)))

    assert_raise Mix.Error, ~r/cowlib must resolve to the reviewed upstream encoder fix/, fn ->
      Security.ensure_reviewed_sources!(lock)
    end
  end

  test "a different Cowboy source cannot reuse the reviewed HTTP stack" do
    lock = Map.update!(Lock.read(), :cowboy, &put_elem(&1, 2, String.duplicate("0", 40)))

    assert_raise Mix.Error, ~r/cowboy must resolve to the reviewed upstream pipelining fix/, fn ->
      Security.ensure_reviewed_sources!(lock)
    end
  end

  test "raw catalog classification rejects additional unrelated advisories" do
    finding = %{
      dependency: %{package: "gun", version: "2.7.0"},
      advisory: %{id: "GHSA-w4f7-4cxr-rv3c"}
    }

    assert Security.source_fixed_catalog_only?(
             "MixAudit",
             Jason.encode!(%{vulnerabilities: [finding]})
           )

    unrelated = put_in(finding.advisory.id, "GHSA-unknown-new-risk")

    refute Security.source_fixed_catalog_only?(
             "MixAudit",
             Jason.encode!(%{vulnerabilities: [finding, unrelated]})
           )
  end

  test "Sobelow classification covers only the production HTTPS finding" do
    https = %{
      "type" => "Config.HTTPS: HTTPS Not Enabled",
      "file" => "config/prod.exs",
      "line" => 0
    }

    unrelated = %{https | "type" => "Config.CSRF: Missing CSRF Protections"}

    report = fn high, medium ->
      Jason.encode!(%{findings: %{high_confidence: high, medium_confidence: medium}})
    end

    assert Security.proxy_ssl_finding_only?(report.([https], []))

    refute Security.proxy_ssl_finding_only?(
             report.([%{https | "file" => "config/other.exs"}], [])
           )

    refute Security.proxy_ssl_finding_only?(report.([https, unrelated], []))
    refute Security.proxy_ssl_finding_only?(report.([https], [unrelated]))
    refute Security.proxy_ssl_finding_only?("scanner error")
  end
end
