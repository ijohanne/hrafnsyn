# Dependency Security Review

This note records the dependency reviews through December 2026. The latest
review is `hrafnsyn-1d1`. The narrow local gate classifications are described
at the end.

## December 14, 2026 gRPC runtime and IPA metadata

The public gRPC service decodes Protobuf messages before handling auth calls.
The application nixpkgs pin brings OTP 29.1.1 to [29.2](https://www.erlang.org/patches/OTP-29.2)
for [CVE-2026-125415](https://cna.erlef.org/cves/CVE-2026-125415.html).

Authenticated IPA uploads can contain XML or binary property lists. Expat
2.11.0 remains affected by CVE-2026-137992 and CVE-2026-141595. The reader
now rejects internal DTD subsets before processing their declarations.
Apple's external plist doctype remains valid without loading the external
resource. The binary reader and the size and time limits are unchanged.

| Dependency | Upgrade | Addressed advisories |
| --- | --- | --- |
| [Decimal](https://hex.pm/packages/decimal/advisories) | 3.2.0 → 3.2.1 | CVE-2026-137152 |
| [HPAX](https://hex.pm/packages/hpax/advisories) | 1.1.0 → 1.1.1 | CVE-2026-129527, CVE-2026-139970, CVE-2026-144493 |
| [Mint](https://hex.pm/packages/mint/advisories) | 1.11.0 → 1.12.0 | CVE-2026-134902, CVE-2026-140329, CVE-2026-142018, CVE-2026-143856, CVE-2026-144881, CVE-2026-144982 |

The eight native package checks and YARA found no issues. Hex records the
same actor, `ericmj`, via the new release workflows for all three packages.
Semgrep could not run the optional Elixir parser.

## December 11, 2026 HTTP and audit dependency update

| Package | Previous | Updated | Advisories |
| --- | --- | --- | --- |
| Phoenix | 1.8.17 | 1.8.18 | [CVE-2026-121807](https://github.com/phoenixframework/phoenix/security/advisories/GHSA-mp48-9ff3-7rrv) |
| Phoenix LiveView | 1.2.15 | 1.2.16 | [CVE-2026-144442](https://github.com/phoenixframework/phoenix_live_view/security/advisories/GHSA-j3px-pm98-mpw3) |
| Plug | 1.20.4 | 1.20.5 | [CVE-2026-130409 and CVE-2026-135639](https://github.com/elixir-plug/plug/blob/v1.20.5/CHANGELOG.md) |
| yaml_elixir | 2.12.2 | 2.13.0 | [CVE-2026-140436](https://github.com/KamilLelonek/yaml-elixir/security/advisories/GHSA-598v-rvxm-fcp8) |

Phoenix fixes excessive memory use decoding messages on the public `/live`
socket. Plug caps query parameter counts, bounds memory use in JSON decoding,
and limits headers in each multipart part. LiveView validates dynamic tag
names and Hrafnsyn has no `dynamic_tag/1` calls. `yaml_elixir` limits alias
expansion in the YAML parser used by the local MixAudit tool.

The focused LiveView, session, HTTPS and mobile upload suite passed all 50
tests. `mix precommit` passed warnings-as-errors compilation, formatting,
strict Credo, the security gate, and all 253 tests. The baseline OSV scan
reported Phoenix, LiveView and `yaml_elixir`. The final scan passed with 73
lockfile entries. The upstream Plug release carries both Plug fixes.

The Hex tarball audit found no new blocks or warnings in the four updated
packages. Hex records the same Phoenix and LiveView release-workflow actor
before and after the updates. Plug and `yaml_elixir` retain their publishers.
YARA's two base64 matches were present in the earlier Phoenix package. Semgrep
could not scan Elixir source because its optional parser was unavailable.
The native Elixir source checks completed. Reports are in the ignored
`tmp/security/20261211T103454Z/` directory.

## November 27, 2026 compatible dependency refresh

`hrafnsyn-nen` refreshes the versions allowed by the current requirements while
adding Nix mobile build entry points. The reviewed Cowboy/Cowlib source pins and
Gun version remain unchanged; no requirement or security classification was
broadened. The resolved Hex changes are:

| Package | Previous | Updated |
| --- | --- | --- |
| bandit | 1.14.1 | 1.15.0 |
| db_connection | 2.10.2 | 2.10.3 |
| finch | 0.24.0 | 0.25.0 |
| fine | 0.1.6 | 0.2.0 |
| joken | 2.7.0 | 2.8.0 |
| lazy_html | 0.1.13 | 0.1.16 |
| nimble_options | 1.1.1 | 1.2.0 |
| nimble_pool | 1.1.0 | 1.2.0 |
| postgrex | 0.22.4 | 0.23.0 |
| ranch | 2.3.0 | 2.4.0 |
| telemetry | 1.4.2 | 1.4.3 |
| websock_adapter | 0.6.0 | 0.7.2 |

DBConnection 2.10.3 removes the stream-enumeration MFA behavior reported by
[CVE-2026-133555](https://github.com/elixir-ecto/db_connection/security/advisories/GHSA-gmmq-fw75-wq46).
The upstream advisory requires an application to construct and enumerate an
attacker-controlled struct; the package alone does not expose such an endpoint.
The update clears the fresh OSV finding without an advisory exception.

Packaged changelogs and full Hex diffs were captured before/after the update.
Finch 0.25 uses an idle HTTP/2 receive timeout and adds a separate total request
timeout; it requires NimblePool 1.2. Postgrex 0.23 adds channel-binding support
and connection/type fixes. LazyHTML's update includes its matching Fine 0.2
native interface and fixes invalid-selector crashes. The project compiles with
warnings as errors, all 253 tests pass, and `mix security` passes.

The Mode B audit scans both old and new tarballs with all eight native rules.
Its only new BLOCK was rule 6 for `nimble_options` 1.2.0:
`josevalim` → `whatyouhide`. The new publisher is a current
[Hex owner](https://hex.pm/api/packages/nimble_options) and tagged the
[upstream v1.2.0 release](https://github.com/dashbitco/nimble_options/releases/tag/v1.2.0).
The annotated tag `deb3a09c69d84278c128d462964a9d039263fd64` is unsigned;
GitHub does not verify it. The package diff contains validation/redaction changes
and fixes, with an Elixir 1.15 minimum. The user explicitly approved exactly
`nimble_options` 1.2.0 for production on November 27; `hex_vet.exs` records that
decision. The full precommit gate and Nix release build also passed.

YARA's three matches were inspected: Bandit's changelog contains a curl mention
and an HTTP example; Ranch's build helper contains curl and an unrelated PropEr
homepage; Joken contains an existing documentation-only sample PEM key. The
Joken base64 signal remains INFO through old/new differential comparison.
Semgrep was invoked but could not parse Elixir because its optional language
plugin is absent; this is recorded as unavailable, not a clean scan. Native
Elixir AST checks did run. Full evidence is under ignored
`tmp/mobile-deps-refresh/` and `.claude/deps-update/2026-11-27/`, with the current
lock hash in `.claude/deps-audit/last-run.json` and command trace alongside it.

## November 6, 2026 gRPC follow-up

`hrafnsyn-6du` updates `grpc`, `grpc_core`, and `grpc_server` together from
1.0.5 to 1.0.6. The new
[CVE-2026-71397 advisory](https://cna.erlef.org/cves/CVE-2026-71397.html)
was published after the earlier security update. The
[upstream fix](https://github.com/elixir-grpc/grpc/commit/0b663ca53dbf0f36f7f67ff1d0026f4482a18915)
checks cumulative streaming request bytes before forwarding chunks to the
decoder, returning `RESOURCE_EXHAUSTED` once `max_body_size` is exceeded.
Both direct gRPC requirements now have a 1.0.6 minimum. Existing Google APIs,
Gun, Cowboy and Cowlib overrides remain unchanged.

This limit applies to the entire client-streaming request, not each message.
Hrafnsyn retains the upstream 4 MiB default. A long-lived `StreamObservations`
publisher must handle status 8 by opening a new RPC and reconciling observation
acknowledgements; blindly replaying unacknowledged writes is not an exactly-once
guarantee. No publisher/reconnect implementation exists in this repository's
collectors or native clients. Native read calls and the server-streaming
`StreamTrackUpdates` method send unary requests, so response-stream duration
does not consume this request-body allowance. The security cap is not raised
or disabled by this update.

Mode B scanned old/new Hex tarballs with all eight native audit rules. Rules
1–5, 7 and 8 found no issues. Rule 6 reports three publisher changes, one for
each exact 1.0.6 package: `eigr` → `polvalente`. Both accounts are current
owners in the [grpc](https://hex.pm/api/packages/grpc),
[grpc_core](https://hex.pm/api/packages/grpc_core), and
[grpc_server](https://hex.pm/api/packages/grpc_server) metadata. The
[v1.0.6 release](https://github.com/elixir-grpc/grpc/releases/tag/v1.0.6)
was published by `polvalente`; its tag points to
`2301aa044cdb999254c7328151d1d723f65ece38`, also authored and committed by
that account. GitHub reports that commit as unsigned, not signature-verified.
This corroborates current ownership and release provenance, not historical
ownership or absence of compromise. Ian explicitly accepted all three exact
1.0.6 versions for production on November 6. Their `hex_vet.exs` entries retain
this evidence and downgrade only those version-specific findings from BLOCK
to INFO. The final audit has zero BLOCKs, zero WARNs and three INFOs.

The actual Hex server diff contains the cumulative-byte guard; the core diff
changes release metadata only. Client changes repair supervised transport
recovery and return `UNAVAILABLE` for dead channels. No packaged changelogs
exist; full package diffs and upstream comparison evidence are saved under
ignored `tmp/grpc-security/`. The audit sidecar is
`.claude/deps-audit/last-run.json`.

`mix precommit` passed compilation with warnings as errors, formatting, strict
Credo, security and all 239 tests. OSV comparison removes
`EEF-CVE-2026-71397`, introduces no records and retains only the previously
source-fixed Gun/Cowlib alias. No advisory ignore, gate classification or
scanner rule was broadened. The dependency fixed-output hash was regenerated
and both the dependency derivation and full release built on aarch64-darwin.
Publication and production activation of this gRPC patch remain pending.

## November 6, 2026 security update

`hrafnsyn-5ww` addresses the six advisories found by the deployment precommit
gate. The resolved dependency changes are:

| Package | Previous | Updated | Advisory |
| --- | --- | --- | --- |
| Bandit | 1.14.0 | 1.14.1 | CVE-2026-116078 |
| Cowboy | Hex 2.20.0 | Git `3a630c07e1521abf63a1b9ea080509aa1337b60d` | CVE-2026-115701 |
| Cowlib | Git `4401b858f2229abb3ea115c60924f6c77e5f8aa3` | Git `a3b15e29b3067644bfd580246c87f7af7a90b3b8` | CVE-2026-113431 |
| Ecto | 3.14.2 | 3.14.3 | CVE-2026-118391 |
| Phoenix.HTML | 4.3.0 | 4.4.0 | CVE-2026-117645 |
| ssl_verify_fun | 1.1.7 | 1.1.9 | CVE-2026-117666 |

Cowboy and Cowlib have no patched Hex releases at review time. Their pins
use the exact fixes in the maintained upstream repositories:
[Cowboy HTTP/1 pipelining](https://github.com/ninenines/cowboy/commit/3a630c07e1521abf63a1b9ea080509aa1337b60d)
and [Cowlib HTTP/2 header-list bounds](https://github.com/ninenines/cowlib/commit/a3b15e29b3067644bfd580246c87f7af7a90b3b8).
The upstream source deltas were inspected separately from the Hex audit.
Cowboy's unused removed APIs have no application or transport call sites.
Cowlib's changed structured-date representation is likewise unused here;
the project already uses OTP 29. An explicit Ranch override preserves the
existing 2.3.0 release because Cowboy's Git build otherwise requests Ranch 1.x.
No application or database migration is needed.

The Cowlib pin retains the previous printable-ASCII encoder fix. The gate
now verifies both exact Git refs and the updated encoder SHA-256
`8bea38f7ede96e4a404e37d53e27613f1ce6ed4a3b967674a5ca7d3019dc30aa`.
Its exhaustive byte-rejection checks remain active. No advisory IDs, scanner
rules, Sobelow fingerprints, or expiration dates were added or relaxed.
New regression tests exercise HPACK repeated-header expansion, malicious
HTML attribute names, and rejection of an unreviewed Cowboy revision.

`mix precommit` passed compilation, formatting, strict Credo, the retirement
and vulnerability checks, Sobelow, and all **161 tests**. The six advisories
are absent from the current raw scanner reports; the existing source-fixed
Gun catalog alias remains visible and narrowly classified as before.
The fixed-output Nix dependency hash was regenerated and the dependency
derivation and full application release built successfully on the configured
x86_64-linux builder.

The separate Mode B supply-chain audit ran all eight rules on both versions
of the four changed Hex packages. It identified **one publisher-change finding, rule 6**:
Phoenix.HTML's release publisher changed from `josevalim` to `steffend`.
[Hex lists `steffend` as a current owner](https://hex.pm/packages/phoenix_html),
and [the upstream v4.4.0 tag](https://github.com/phoenixframework/phoenix_html/releases/tag/v4.4.0)
points to a GitHub-verified commit signed by `SteffenDE`. The reviewed source
delta contains attribute-name validation and a JSON-escaping helper. This
evidence is consistent with an authorized maintainer release, but does not
prove historical ownership. After reviewing this finding, the user explicitly
approved **Phoenix.HTML 4.4.0** for deployment on November 6. `hex_vet.exs`
records only that exact version as `safe_to_deploy`; the publisher-change
finding remains visible as INFO on the subsequent audit. This review does
not approve future versions or change the ledger policy. The subsequent
Mode B audit reports zero BLOCKs, zero WARNs, and one INFO, with
`audit_passed: true` for the current lockfile SHA-256.

## October 26, 2026 local update

Accepted dependency work (`hrafnsyn-dbi`) updates the following packages and
includes the authorized source/security migrations:

| Package | Version change |
| --- | --- |
| Bandit | 1.13.1 → 1.14.0 |
| Plug.Crypto | 2.2.0 → 2.2.1 |
| Phoenix | 1.8.15 → 1.8.16 |
| Phoenix LiveView | 1.2.12 → 1.2.13 |
| CAStore | 1.0.21 → 1.0.22 |
| elixir_make | 0.10.0 → 0.10.1 |
| esbuild wrapper | 0.10.0 → 0.10.1 |
| Tailwind wrapper | 0.5.1 → 0.5.2 |
| JOSE | 1.11.12 → 1.11.13 |
| Cowlib | Hex 2.21.0 → exact upstream Git fix `4401b858f2229abb3ea115c60924f6c77e5f8aa3` |
| MapLibre GL JS/CSS | 5.19.0 → 6.4.1 |

[Bandit 1.14.0](https://github.com/mtrudel/bandit/releases/tag/1.14.0)
fixes CVE-2026-108525, CVE-2026-108529, CVE-2026-109584,
CVE-2026-110314, CVE-2026-110499, CVE-2026-111101,
CVE-2026-111103, CVE-2026-113436, CVE-2026-114213,
CVE-2026-114216, and CVE-2026-115269. The fixes bound HTTP/2
resource use, enforce HTTP/1 chunk grammar, and harden WebSocket closing
and fragmentation. [Plug.Crypto 2.2.1 fixes CVE-2026-105963](https://cna.erlef.org/cves/CVE-2026-105963.html),
which could expose secrets in exception arguments after wrong-typed input.
Fresh unfiltered OSV queries against the actual resolved lock clear these
twelve records. Regression tests exercise malformed crypto input and a bare
newline in an HTTP chunk extension through a loopback Bandit server.

All eight native supply-chain rules ran on both versions of the nine changed
Hex packages. There are zero BLOCK or WARN findings. Cowlib's six-commit
upstream delta is reviewed separately because it now uses an immutable Git
source rather than a Hex release. CAStore's new Hex release
uses trusted publishing: its registry OIDC repository is `elixir-mint/castore`
and its actor `ericmj` matches the previous publisher. This provenance change
remains an INFO signal; no new vet entry or exception was added.

Cowlib now resolves to [the exact CNA-identified upstream fix](https://github.com/ninenines/cowlib/commit/4401b858f2229abb3ea115c60924f6c77e5f8aa3)
for CVE-2026-43966. This source still advertises version 2.21.0, so the
immutable Git revision is essential. It is six commits after the Hex release:
the reviewed changes update erlang.mk, HTTP/Host parsing and structured fields
to RFC 9651, then restrict serialized strings to printable ASCII. Regression
tests reject every byte outside `0x20..0x7e` directly at the encoder, and
round-trip every allowed byte including escaped quotes/backslashes. This is
the underlying encoder fix, independent of Cowboy/Gun transport validation.

The old OSV vulnerability ignore and MixAudit ignore flag have been removed.
Raw reports remain intact. Gun 2.7.0's catalog alias may still report
`GHSA-w4f7-4cxr-rv3c` because its registry range assumes an affected Cowlib
dependency and names an unavailable Gun 2.16.0 fix. Before classifying only
this existing alias as source-fixed, `mix security` requires the exact
Cowlib repository/ref, SHA-256 of `cow_http_struct_hd.erl`, and exhaustive
runtime rejection of non-VCHAR bytes. Any other advisory fails the gate.
Cowboy/Gun validation defaults remain enabled as defense in depth.
The separate Sobelow HTTPS fingerprint and **2026-11-16** expiration remain.

### MapLibre attribution fix and browser migration

The original bundled version 5.19.0 was affected by
[CVE-2026-85061 / GHSA-jrc7-96c5-q579](https://github.com/maplibre/maplibre-gl-js/security/advisories/GHSA-jrc7-96c5-q579):
its attribution sanitizer could skip adjacent unsafe attributes. Upstream lists
versions through 6.4.0 as affected and **6.4.1** as fixed. Hrafnsyn enables
the attribution control and loads a third-party OpenFreeMap style, so
malicious upstream attribution is a relevant input boundary. The browser
CSP's `script-src 'self'` restricts inline event handlers, but is defense in
depth and does not remove the vulnerable vendor code.

The official 6.4.1 main/shared/worker ES modules and CSS are now vendored
together, with registry integrity, SHA-256 checksums and license recorded in
`priv/static/vendor/maplibre-manifest.json`. The app uses an ESM namespace
import and serves workers from the same origin; no CSP relaxation or new
external CDN is introduced. WebGL2/ES2022 are required by this major release;
unavailable map contexts show an explanatory status instead of throwing from
the LiveView hook.

`scripts/check_maplibre.py` serves a local browser regression fixture with
**no CSP**. Its positive control proves inline event handlers can execute,
then the real attribution control must remove adjacent dangerous attributes
and prevent payload execution. The same fixture exercises ESM/worker loading,
WebGL2, controls, GeoJSON feature selection, route/visibility updates and a
marker popup. `--baseline-ref c17d935` can demonstrate the original failure.
No vendor advisory ignore was added.

### JOSE security release

[JOSE 1.11.13](https://github.com/potatosalad/erlang-jose/releases/tag/1.11.13)
was published after the initial proposal. Its eight confirmed primary
advisories are CVE-2026-65625, CVE-2026-65626, CVE-2026-65627,
CVE-2026-65628, CVE-2026-65629, CVE-2026-65630,
CVE-2026-65631 and CVE-2026-65632. The patch bounds JWE decompression and
RSA work, hardens signature/tag/key validation and export parameters, and
corrects the shipped variable-time crypto fallback default to false.
Hrafnsyn's first-party signer uses HS256; regression tests verify signed-token
round-trips, tamper rejection and native crypto with fallback disabled.
Upstream records remain authoritative while advisory databases catch up.

The asset wrapper updates preserve the Nix-selected esbuild and Tailwind
binaries. Runtime/OS packages, deeper vendor dependencies and dump1090
data/native inputs remain separate coverage layers. No database migration is
added by this change. These are local
changes; publication, downstream pins, and production activation remain pending.

## October 16, 2026 review

Updated 18 Hex packages, including Geo 4 and Peep 5, after saving the old
changelogs and inspecting the release diffs. LiveView 1.2 required declaring
the shared button component's existing `type` attribute. No database migration
is required. Frontend Phoenix modules are imported directly from `deps/`;
there is no npm manifest to synchronize.

| Package | Version change | Native audit risk |
| --- | --- | --- |
| bandit | 1.12.5 → 1.13.1 | clean |
| cowboy | 2.19.0 → 2.20.0 | clean |
| cowlib | 2.20.0 → 2.21.0 | clean |
| decimal | 3.1.1 → 3.2.0 | clean |
| dns_cluster | 0.2.0 → 0.3.1 | low (vetted) |
| finch | 0.23.0 → 0.24.0 | clean |
| geo | 3.6.0 → 4.1.0 | low (vetted) |
| googleapis | 0.1.0 → 0.2.0 | clean |
| gun | 2.6.0 → 2.7.0 | clean |
| peep | 4.4.0 → 5.0.1 | clean |
| phoenix_live_dashboard | 0.8.7 → 0.9.1 | clean |
| phoenix_live_view | 1.1.33 → 1.2.12 | clean |
| phoenix_pubsub | 2.3.0 → 2.4.1 | low (vetted) |
| protobuf | 0.17.0 → 0.17.1 | clean |
| req | 0.7.4 → 0.7.5 | clean |
| sobelow | 0.15.0 → 0.16.0 | clean |
| swoosh | 1.28.1 → 1.29.0 | clean |
| thousand_island | 1.5.0 → 1.6.0 | clean |

The raw OSV comparison clears five advisory records: Bandit's
`EEF-CVE-2026-105659` and `EEF-CVE-2026-105660`, Decimal's
`EEF-CVE-2026-97853`, Protobuf's `EEF-CVE-2026-104635`, and Cowlib's
`EEF-CVE-2026-43969`. No advisory was introduced. The cookie exception is
removed because [Cowlib 2.21.0 fixes that advisory](https://cna.erlef.org/cves/CVE-2026-43969.html).

Two raw scanner records remain: Cowlib `EEF-CVE-2026-43966` and Gun
`GHSA-w4f7-4cxr-rv3c`. Cowlib 2.21.0 still permits CRLF in its
structured-field encoder. The [CNA documents the Cowboy/Gun validation
mitigation](https://cna.erlef.org/cves/CVE-2026-43966.html); the new source
retains `error_terminate` and `raise` respectively. Repository searches still
find no structured-field encoder call or production Gun client. The sole
remaining OSV exception and exact-version guard were reviewed for Cowboy
2.20.0, Cowlib 2.21.0, and Gun 2.7.0, with a new deadline of **2026-11-16**.
The same review retains the exact Sobelow HTTPS fingerprint: ProxySSL still
performs trusted-proxy rewriting before the production HTTPS redirect.
No new advisory or scanner-rule suppression was added.

All eight native supply-chain rules ran on old/new package tarballs. Rules
1–5, 7, and 8 produced no findings. Rule 6 retains three publisher changes:

| Package | Publisher change | Corroborating evidence |
| --- | --- | --- |
| DNSCluster 0.3.1 | chrismccord → josevalim | Both are current Hex owners; the upstream v0.3.1 tag points to a release commit by josevalim. |
| Geo 4.1.0 | tylerayoung → axelson | Hex lists the Felt organization as owner; the upstream v4.1.0 release is authored by axelson. |
| Phoenix PubSub 2.4.1 | josevalim → steffend | Both are current Hex owners; the upstream v2.4.1 tag points to a commit by SteffenDE. |

These are review signals, not proof of compromise or proof of historical
ownership. Ian explicitly accepted all three exact versions as safe to deploy
on October 16. Their entries in `hex_vet.exs` downgrade these findings from
BLOCK to INFO, retaining the original findings and review evidence. The
final native audit has zero BLOCKs and three INFOs. The detailed local report
is `.claude/deps-audit/last-run.json`.

The Google APIs override is required by grpc_core 1.0.5's old `~> 0.1.0`
constraint; its status-details interface is checked by a round-trip test.
PromEx 1.12 still requires Peep 3/4; its `child_spec`, metric collection,
and Prometheus export interface remains compatible with Peep 5 and is
covered by a real telemetry-event/export test. The existing Gun override
remains necessary because gRPC 1.0.5 still declares `~> 2.4.0`.

The Nix dependency fixed-output hash has been regenerated. Both its derivation
and the full Nix release built successfully on aarch64-darwin. Review evidence
and changelog snapshots remain local.
`mix precommit` passed compilation with warnings as errors, formatting,
strict Credo, the four security checks with the reviewed exceptions, and
all 149 tests. LiveView's new test diagnostics warn about the existing
search form lacking an ID; the tests pass, but that form has no automatic
recovery after reconnect. The final Hex inventory reports every dependency
at its latest release.

## September 2026 follow-up

### Follow-up on remaining findings

Gun was subsequently upgraded from 2.4.1 to the latest Hex release, 2.6.0, together with `grpc`, `grpc_core`, and `grpc_server` from 1.0.2 to 1.0.5. Even gRPC 1.0.5 declares `~> 2.4.0` for its optional Gun transport, so the application explicitly overrides that constraint. The full 142-test suite, including the gRPC authentication tests, passes with this combination. The Nix dependency hash was regenerated again.

The three remaining scanner records persist at these latest versions. A direct runtime check confirmed that Cowlib 2.20.0 still emits CRLF from a structured-field string and accepts `; admin=1` inside a cookie value, while Gun 2.6.0 rejects the resulting CRLF request header with `invalid_request_header` before sending it. These behaviors were checked without making a network request.

- **CVE-2026-43966:** upstream closed [Cowlib PR 163](https://github.com/ninenines/cowlib/pull/163) and [PR 166](https://github.com/ninenines/cowlib/pull/166), explaining that Cowboy and Gun reject invalid header characters downstream. There is no published Cowlib encoder fix to upgrade to.
- **CVE-2026-43969:** the CNA references a [preliminary patch in the EEF fork](https://github.com/erlef/cowlib/commit/177953d). It is not in the current Cowlib release. Adopting it would require carrying a patch or fork, not an ordinary Hex update.
- **GHSA-w4f7-4cxr-rv3c:** the GitHub record lists a Gun fixed version of 2.16.0, inconsistent with the [CNA's Gun 2.4.0 mitigation](https://cna.erlef.org/cves/CVE-2026-43966.html). Upgrading Gun to 2.6.0 therefore does not clear that scanner record, although the runtime rejection is confirmed.

Mint's earlier publisher-change flag is a supply-chain review signal, not a vulnerability or a missing security update. The supporting owner/tag evidence remains below; it has not been silently vetted or suppressed. The current Mode B scan covers the four follow-up package changes, and retains the previous Mint finding as historical review context.

### Initial update

The September 20 review compared the working lockfile with HEAD (Mode B), scanned old and new Hex tarballs with all eight native audit rules, and ran Semgrep, YARA, `mix hex.audit`, `mix deps.audit`, and OSV-Scanner. Seven OSV advisory records disappeared after these updates:

| Package | Previous | Updated | Resolved advisories |
| --- | --- | --- | --- |
| Bandit | 1.12.4 | 1.12.5 | [CVE-2026-74836](https://cna.erlef.org/cves/CVE-2026-74836.html), [CVE-2026-75484](https://cna.erlef.org/cves/CVE-2026-75484.html) |
| Cowlib | 2.19.0 | 2.20.0 | [CVE-2026-43971](https://cna.erlef.org/cves/CVE-2026-43971.html) |
| Mint | 1.9.3 | 1.10.1 | [CVE-2026-82672](https://cna.erlef.org/cves/CVE-2026-82672.html), [CVE-2026-82728](https://cna.erlef.org/cves/CVE-2026-82728.html), [CVE-2026-82729](https://cna.erlef.org/cves/CVE-2026-82729.html) |
| Phoenix LiveView | 1.1.32 | 1.1.33 | [CVE-2026-64941](https://cna.erlef.org/cves/CVE-2026-64941.html) |

Resolution also updated Phoenix to 1.8.14, Cowboy to 2.19.0, Ranch to 2.3.0, Phoenix PubSub to 2.3.0, Castore to 1.0.21, LazyHTML to 0.1.12, and elixir_make to 0.10.0. The Nix fixed-output dependency hash was regenerated and its build verified. `mix precommit` passed compilation with warnings treated as errors, formatting, strict Credo, and all 142 tests.

The native audit retains one **BLOCK, rule 6**: Mint's release publisher changed from `whatyouhide` (1.9.3) to `ericmj` (1.10.1). [Hex lists both accounts as owners](https://hex.pm/packages/mint), and the [upstream 1.10.1 tag](https://github.com/elixir-mint/mint/releases/tag/v1.10.1) was also created by `ericmj`. This is consistent with publication by another project owner, but does not prove historical ownership or eliminate supply-chain risk. The finding remains unsuppressed; no vet ledger entry was added. The audit therefore does not qualify for the zero-BLOCK gate below.

Semgrep reported no findings. YARA matched build-tool HTTP strings and embedded base64 data in both old and new packages; these remain informational under the differential audit rule. This scan covers direct source patterns in changed packages, not arbitrary runtime behavior or every possible compile-time call chain.

OSV still reports Cowlib CVE-2026-43966 and CVE-2026-43969, which list no fixed release, and Gun GHSA-w4f7-4cxr-rv3c. `mix deps.audit` still exits nonzero for the Gun record. The reachability and default-validation assessments below were rechecked against `lib/`, `config/`, and `test/`; none of these records were added to an ignore list. `mix hex.audit` found no retired packages. Detailed findings and the lockfile SHA-256 are in the local `.claude/deps-audit/last-run.json` sidecar.

## Resolved by dependency updates

The lockfile now uses:

- Bandit 1.12.5, beyond the 1.12.1 fix for [CVE-2026-65623](https://cna.erlef.org/cves/CVE-2026-65623.html)
- Cowboy 2.19.0, beyond the 2.18.0 fix for [CVE-2026-65624](https://cna.erlef.org/cves/CVE-2026-65624.html)
- Cowlib 2.20.0, beyond the 2.19.0 fix for [CVE-2026-59248](https://cna.erlef.org/cves/CVE-2026-59248.html)

These are remotely triggerable resource-exhaustion issues, so the version upgrades are the mitigation; the application does not rely on reachability arguments for them.

## Header-validation defaults

Hrafnsyn uses Bandit for the Phoenix endpoint. Cowboy is used by two optional listeners: the gRPC listener and PromEx's standalone metrics listener when `METRICS_PORT` is set. The gRPC child passes only the listen IP in `adapter_opts`; the PromEx configuration passes only `port` and `path` and does not set `cowboy_opts`. Neither path sets Cowboy's `invalid_response_headers` option, so Cowboy 2.19.0 retains its default `error_terminate` behavior, which rejects response header values containing carriage returns or line feeds before they are sent.

Hrafnsyn has no production call sites for Gun or generated gRPC stubs. Gun is present as the transport used by the gRPC client library; the only repository call site creates a loopback client in `test/hrafnsyn/grpc/auth_server_test.exs`. Neither application nor test configuration sets Gun's `invalid_request_headers` request option, so Gun 2.6.0 retains its default `raise` behavior for request header values containing carriage returns or line feeds.

Do not change either default to `ignore`. Any future Cowboy protocol options or Gun request options must preserve these validation modes.

## Conditional Cowlib advisories

### CVE-2026-43966 and GHSA-w4f7-4cxr-rv3c

[CVE-2026-43966](https://cna.erlef.org/cves/CVE-2026-43966.html) concerns attacker-controlled strings passed to Cowlib's structured-header encoder. There are no calls to `cow_http_struct_hd` in `lib/`, `config/`, or `test/`. Hrafnsyn does not build structured HTTP fields from request data, and the Cowboy/Gun transport validation described above remains enabled. Gun 2.6.0 is therefore covered by the upstream default mitigation referenced by the related GHSA record.

### CVE-2026-43969

[CVE-2026-43969](https://cna.erlef.org/cves/CVE-2026-43969.html) concerns attacker-controlled cookie names or values passed to `cow_cookie:cookie/1`. Hrafnsyn has no direct `cow_cookie` calls. Browser cookies are produced through Plug's signed session and response-cookie APIs. The only Gun-backed client is the loopback gRPC test client, which sends an application-generated bearer token as metadata and does not accept or serialize external cookie input.

The current application therefore has no path from attacker-controlled values to the affected encoder. This conclusion must be revisited if Hrafnsyn adds a production Gun/gRPC client, forwards caller-supplied metadata, constructs structured HTTP fields, or imports external cookies into a Gun cookie store.

## Revalidation

After any HTTP-stack lockfile change:

1. Run the full Mode B Hex dependency audit from the Nix development shell.
2. Confirm `.claude/deps-audit/last-run.json` was regenerated for the current `mix.lock` hash.
3. Require `summary.blocks_total` to be zero.
4. Review the exact advisory records, their owner and tracking issue, and the expiration of any local gate exception.

## Local security gate

`mix security` runs `mix hex.audit`, `mix deps.audit --format json`,
`osv-scanner scan source --lockfile=mix.lock --format=json`, and Sobelow with
`--private --format json --threshold low --exit medium --skip`. It saves their output
under ignored `tmp/security/`; `mix precommit` runs this gate before tests.
Semgrep and YARA remain optional investigation tools in the Nix shell.

The current lockfile uses the exact upstream Cowlib encoder fix. There are no
OSV vulnerability ignores or MixAudit ignore flags. Raw Gun/Cowlib catalog
aliases remain visible when the scanner cannot model that fixed source.
The gate classifies only those exact records after validating the source/ref,
encoder file hash and actual runtime byte rejection; unrelated findings fail.
The earlier reachability-only exception is retired. Reassess any future
HTTP dependency, source pin or transport-option change.

Sobelow's `Config.HTTPS` check reads only `config/prod.exs`. Hrafnsyn instead
uses `HrafnsynWeb.Plugs.ProxySSL` before routing: it accepts forwarded scheme
headers only from configured trusted proxies, and applies `Plug.SSL` to direct
requests when `HRAFNSYN_FORCE_SSL` is enabled (the production default). The
Nix nginx helper handles HTTPS itself and disables the app redirect. Adding
Phoenix's compile-time `force_ssl` would run before this trusted-proxy logic.
The fingerprint tracked in `hrafnsyn-fhv` expired on 2026-11-16 and was retired.
The gate retains the exact `Config.HTTPS` finding for `config/prod.exs:0` in
the raw report and classifies it as covered by ProxySSL only when no other
high- or medium-confidence findings are present. Fingerprint skips fail the
gate. A regression test applies the production runtime configuration to the
endpoint and verifies a normal HTTP request redirects to HTTPS by default.

`MobileBuildController.send_current_ipa/2` has a function-local
`Traversal.SendDownload` annotation: `MobileBuilds.with_download/2` creates the
path from the configured private storage directory and a server-generated UUID,
never a request value or uploaded filename. Authentication precedes the context
call; a request-scoped hard link keeps downloads stable across replacement and is
removed after sending. Context and controller regression tests cover authorization,
replacement, exact download bytes and snapshot cleanup. This annotation does not
disable traversal checking for other controllers or change `.sobelow-skips`.
`MobileInstallController.send_ipa/2` has the same function-local annotation and
uses the same generated snapshot path. Before serving it, the installation
context verifies the IPA-purpose grant, its absolute expiry, the account's
continued existence, and the snapshot's SHA-256. Separate manifest grants cannot
download the IPA. Tests cover purpose confusion, expiry, tampering, account
deletion, and replacement. Grant URLs are excluded from Phoenix and nginx logs;
responses use `no-store` and `no-referrer`.
ProxySSL's redirect, proxy trust, and HSTS behavior have dedicated tests.

The former Sobelow hardcoded JWT secret and missing CSP findings were fixed.
Development/test JWT signing keys are generated per runtime start when no
environment key is configured; production requires a configured key. Browser
pages now send a CSP, and the theme script is a local static file. The policy
allows Google Fonts and HTTPS map tile/style requests; `unsafe-inline` styles
remain necessary for MapLibre's generated element styles. Sobelow's remaining
low-confidence findings concern an operator-configured aircraft database path
and literal, parameterized SQL queries; they remain visible in the report and
are not suppressed.
