#!/usr/bin/env fish
set -l repo (path resolve (path dirname (status filename))/../..)
set -l action $argv[1]
set -e argv[1]
if contains -- --help $argv
    switch $action
        case android
            echo 'nix run .#android [-- GRADLE_TASKS...]'
            echo 'Rebuilds Rust libraries and Kotlin bindings, then builds a debug APK by default.'
            echo 'Requires Android SDK 36 and NDK 28.2.13676358; set HRAFNSYN_ANDROID_SDK if needed.'
        case ios
            echo 'nix run .#ios [-- XCODEBUILD_ARGUMENTS...]'
            echo 'Rebuilds the shared core and builds the iOS Simulator app. Requires Apple Silicon and Xcode.'
        case ios-test
            echo 'nix run .#ios-test -- SIMULATOR_UDID'
            echo 'Rebuilds the shared core and runs native tests on the selected Simulator.'
        case ios-release
            echo 'nix run .#ios-release [-- --config /absolute/path/release.json]'
            echo 'Builds, signs, verifies and PUBLISHES a new IPA using the ignored signing configuration.'
    end
    exit 0
end
cd "$repo"; or exit 1
if contains -- $action ios ios-test ios-release
    if test (uname -s) != Darwin; or test (uname -m) != arm64
        echo 'iOS builds require an Apple Silicon Mac with Xcode installed.' >&2
        exit 1
    end
    set -e SDKROOT
    set -e DEVELOPER_DIR
    /usr/bin/xcrun --sdk iphoneos --show-sdk-path >/dev/null; or exit 1
end
switch $action
    case android
        fish mobile/scripts/build-core-android.fish; or exit 1
        exec fish mobile/scripts/build-android.fish $argv
    case ios
        fish mobile/scripts/build-core.fish; or exit 1
        exec fish mobile/scripts/build-ios.fish $argv
    case ios-test
        if test (count $argv) -ne 1
            echo 'Usage: nix run .#ios-test -- SIMULATOR_UDID' >&2
            exit 2
        end
        fish mobile/scripts/build-core.fish; or exit 1
        exec fish mobile/scripts/test-ios.fish $argv
    case ios-release
        exec python3 mobile/scripts/release_ios.py $argv
    case '*'
        echo 'Unknown mobile command.' >&2
        exit 2
end
