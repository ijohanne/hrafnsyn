# Hrafnsyn mobile

Native SwiftUI + MapKit for iPhone and iPad, and Kotlin + Jetpack Compose + MapLibre for Android phones and tablets, with a Rust gRPC core shared through UniFFI-generated Swift and Kotlin bindings. iOS requires iOS/iPadOS 18 or later. Android requires Android 8 or later. There is no web view or shared UI toolkit. See [Android build and distribution](android/README.md) for APK builds and installation.

From the repository root:

```fish
nix run .#android        # shared core + Kotlin bindings + debug APK
nix run .#ios            # shared core + Swift bindings + Simulator app
nix run .#ios-release    # signed IPA, verified and published to your configured instance
```

Run any command with `-- --help` for its arguments. Builds use the writable checkout
and its ignored configuration, not a read-only Nix store copy. From elsewhere in
the checkout, use a path to its flake, for example `nix run ..#android` from
`mobile/`. Private release configuration, signing keys, tokens and device lists
are not embedded in the wrapper or shell derivations.

Nix supplies Fish, Java 17, Rustup, Python, OpenSSL and (on macOS) XcodeGen from
`flake.lock`. The Android SDK/NDK must be installed once as described in the
[Android guide](android/README.md). iOS needs an Apple Silicon Mac with Xcode;
publishing also needs the [private release setup](../docs/ios-release.md).
The mobile shell does not start or reset Postgres or prepare Phoenix dependencies.

These are `nix run` workflows, not sandboxed `nix build` packages: Gradle and Cargo
may fetch dependencies, Rustup keeps the existing local stable toolchain, and
Apple's SDK and Keychain remain outside the Nix store. Cargo uses its lockfile
and the Gradle wrapper verifies its distribution checksum. For lower-level work,
enter `nix develop .#mobile` or use `nix develop .#mobile -c fish SCRIPT`.

Open `mobile/ios/Hrafnsyn.xcodeproj` to run or sign the app. The first build downloads a local Rust toolchain into ignored `mobile/.toolchains`; nothing is installed globally. Device and Apple Silicon simulator libraries are assembled into an ignored XCFramework. The Xcode project and generated bindings are committed; the commands regenerate them after changes to the shared core or protobuf contract.

The setup screen accepts the **gRPC** host and port, not the Phoenix HTTP endpoint. TLS is mandatory except for loopback development. Certificates are checked against WebPKI public roots; private/self-signed certificate authorities are not currently supported. Public servers open directly. Restricted servers prompt for a username and password; the password is discarded after submission. Tokens are isolated by canonical server origin and stored in non-synchronizing, device-only Keychain entries. Refresh token rotation is serialized in the shared core and persisted after requests, including failed requests. Revoked/expired credentials return to sign-in.

The app fetches current positions every five seconds while active (15 seconds during reconnect), pauses when backgrounded, and loads six hours of history on selection. This first client uses unary gRPC calls; it does not yet subscribe to `StreamTrackUpdates`. Empty feeds, unreachable servers, retry, search, aircraft/vessel filters, sign-out and changing servers are supported. iPad uses a persistent traffic sidebar, map and selected-track inspector; iPhone uses map-first navigation and native sheets.

## Verification

```fish
nix develop .#mobile -c fish mobile/scripts/test-core.fish http://localhost:50051
nix run .#ios-test -- YOUR_SIMULATOR_UDID
```

The smoke example connects to a real server and loads active tracks and route history. For restricted servers set `HRAFNSYN_TEST_USERNAME` and `HRAFNSYN_TEST_PASSWORD` in your local environment; it revokes its own session on completion and never prints credentials. Enable a local server by setting `GRPC_PORT=50051` alongside this flake's normal database environment. Do not expose the unencrypted loopback endpoint remotely.

See [distribution and platform architecture](../docs/mobile.md) for Ad Hoc sharing and the shared client architecture.
