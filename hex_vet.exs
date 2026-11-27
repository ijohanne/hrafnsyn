%{
  policy: %{criteria_required: :safe_to_deploy, block_on_unvetted: :new_only},
  imports: %{},
  audits: [
    %{
      version: "0.3.1",
      package: "dns_cluster",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-10-16],
      notes:
        "User explicitly accepted this Rule 6 publisher change as safe to deploy on 2026-10-16. chrismccord -> josevalim; both current Hex owners, upstream release commit by josevalim. All eight native rules ran on old/new tarballs; no other native findings."
    },
    %{
      version: "4.1.0",
      package: "geo",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-10-16],
      notes:
        "User explicitly accepted this Rule 6 publisher change as safe to deploy on 2026-10-16. tylerayoung -> axelson; Felt organization owns Hex package, upstream v4.1.0 release authored by axelson. All eight native rules ran on old/new tarballs; no other native findings."
    },
    %{
      version: "2.4.1",
      package: "phoenix_pubsub",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-10-16],
      notes:
        "User explicitly accepted this Rule 6 publisher change as safe to deploy on 2026-10-16. josevalim -> steffend; both current Hex owners, upstream tag commit by SteffenDE. All eight native rules ran on old/new tarballs; no other native findings."
    },
    %{
      version: "4.4.0",
      package: "phoenix_html",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-11-06],
      notes:
        "User explicitly approved Phoenix.HTML 4.4.0 for deployment on 2026-11-06 after reviewing the Rule 6 publisher change josevalim -> steffend. Hex lists steffend as a current owner; upstream v4.4.0 points to GitHub-verified commit 15ba2aa signed by SteffenDE. All eight native rules ran on both release tarballs; no other findings. Reviewed source changes add attribute-name validation (CVE-2026-117645) and JSON escaping. https://hex.pm/packages/phoenix_html https://github.com/phoenixframework/phoenix_html/releases/tag/v4.4.0"
    },
    %{
      version: "1.0.6",
      package: "grpc",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-11-06],
      notes:
        "User explicitly approved grpc, grpc_core and grpc_server exact versions 1.0.6 for production on 2026-11-06 after reviewing Rule 6 publisher changes eigr -> polvalente. Both accounts are current Hex owners; upstream v1.0.6 was released by polvalente and points to commit 2301aa044cdb999254c7328151d1d723f65ece38 authored/committed by that account. The commit is unsigned, not signature-verified. All eight native rules ran on old/new tarballs with no other findings. grpc_server adds cumulative streaming-request size enforcement for CVE-2026-71397; grpc repairs connection recovery; grpc_core changes release metadata. Full precommit (239 tests) and Nix release passed. https://hex.pm/api/packages/grpc https://github.com/elixir-grpc/grpc/releases/tag/v1.0.6"
    },
    %{
      version: "1.0.6",
      package: "grpc_core",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-11-06],
      notes:
        "User explicitly approved grpc, grpc_core and grpc_server exact versions 1.0.6 for production on 2026-11-06 after reviewing Rule 6 publisher changes eigr -> polvalente. Both accounts are current Hex owners; upstream v1.0.6 was released by polvalente and points to commit 2301aa044cdb999254c7328151d1d723f65ece38 authored/committed by that account. The commit is unsigned, not signature-verified. All eight native rules ran on old/new tarballs with no other findings. grpc_server adds cumulative streaming-request size enforcement for CVE-2026-71397; grpc repairs connection recovery; grpc_core changes release metadata. Full precommit (239 tests) and Nix release passed. https://hex.pm/api/packages/grpc_core https://github.com/elixir-grpc/grpc/releases/tag/v1.0.6"
    },
    %{
      version: "1.0.6",
      package: "grpc_server",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-11-06],
      notes:
        "User explicitly approved grpc, grpc_core and grpc_server exact versions 1.0.6 for production on 2026-11-06 after reviewing Rule 6 publisher changes eigr -> polvalente. Both accounts are current Hex owners; upstream v1.0.6 was released by polvalente and points to commit 2301aa044cdb999254c7328151d1d723f65ece38 authored/committed by that account. The commit is unsigned, not signature-verified. All eight native rules ran on old/new tarballs with no other findings. grpc_server adds cumulative streaming-request size enforcement for CVE-2026-71397; grpc repairs connection recovery; grpc_core changes release metadata. Full precommit (239 tests) and Nix release passed. https://hex.pm/api/packages/grpc_server https://github.com/elixir-grpc/grpc/releases/tag/v1.0.6"
    },
    %{
      version: "1.2.0",
      package: "nimble_options",
      reviewer: "ij@opsplaza.com",
      criteria: :safe_to_deploy,
      reviewed_at: ~D[2026-11-27],
      notes:
        "User explicitly approved nimble_options 1.2.0 for production on 2026-11-27 after reviewing Rule 6 publisher change josevalim -> whatyouhide. whatyouhide is a current Hex owner and tagged upstream v1.2.0; annotated tag deb3a09c69d84278c128d462964a9d039263fd64 is unsigned. All eight native rules ran against old/new tarballs with no other findings for this package. Source delta contains validation/redaction features and fixes. Full precommit (253 tests), security checks and Nix release build passed. https://hex.pm/api/packages/nimble_options https://github.com/dashbitco/nimble_options/releases/tag/v1.2.0"
    }
  ]
}
