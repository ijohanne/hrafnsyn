#!/usr/bin/env fish
set -l repo (path resolve (path dirname (status filename))/../..)
if not set -q HRAFNSYN_MOBILE_SHELL
    cd "$repo"; or exit 1
    exec nix develop "$repo#mobile" -c fish "$repo/mobile/scripts/build-core-android.fish" $argv
end
set -l sdk "$repo/mobile/android/.sdk"
if set -q HRAFNSYN_ANDROID_SDK
    set sdk "$HRAFNSYN_ANDROID_SDK"
else if not test -d "$sdk/ndk"
    set sdk "$ANDROID_HOME"
end
set -l ndk "$sdk/ndk/28.2.13676358"
if not test -d "$ndk"
    echo 'Install Android NDK 28.2.13676358; see mobile/android/README.md.' >&2
    exit 1
end
set -gx RUSTUP_HOME "$repo/mobile/.toolchains/rustup"
set -l rustroot (rustup run stable rustc --print sysroot 2>/dev/null)
if test -z "$rustroot"
    rustup toolchain install stable --profile minimal
    or exit 1
    set rustroot (rustup run stable rustc --print sysroot); or exit 1
end
set -l rustbin "$rustroot/bin"
rustup target add aarch64-linux-android x86_64-linux-android --toolchain stable
or exit 1
set -l ndk_host darwin-x86_64
if test (uname -s) = Linux
    set ndk_host linux-x86_64
    if test (uname -m) != x86_64
        echo 'The Android NDK requires an x86_64 Linux host or a Mac.' >&2
        exit 1
    end
end
set -l llvm "$ndk/toolchains/llvm/prebuilt/$ndk_host/bin"
set -gx PATH "$rustbin" $PATH
# Generate Kotlin bindings with a host library; Android does not need Xcode.
cd "$repo/mobile/core"; or exit 1
if test (uname -s) = Darwin
    set -e SDKROOT
    set -gx CC /usr/bin/clang
    set -gx CXX /usr/bin/clang++
end
cargo build --locked --features bindings; or exit 1
set -l host_library target/debug/libhrafnsyn_mobile.so
if test (uname -s) = Darwin
    set host_library target/debug/libhrafnsyn_mobile.dylib
end
cargo run --locked --features bindings --bin uniffi-bindgen -- generate --library "$host_library" --language kotlin --out-dir ../android/generated --no-format; or exit 1
set -gx PATH "$rustbin" "$llvm" $PATH
for variable in SDKROOT CC CXX LD LDPLUSPLUS AR AS NM RANLIB STRIP
    set -e $variable
end
set -gx CC_aarch64_linux_android "$llvm/aarch64-linux-android26-clang"
set -gx AR_aarch64_linux_android "$llvm/llvm-ar"
set -gx CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER "$llvm/aarch64-linux-android26-clang"
set -gx CC_x86_64_linux_android "$llvm/x86_64-linux-android26-clang"
set -gx AR_x86_64_linux_android "$llvm/llvm-ar"
set -gx CARGO_TARGET_X86_64_LINUX_ANDROID_LINKER "$llvm/x86_64-linux-android26-clang"
set -gx RUSTFLAGS '-C link-arg=-Wl,-z,max-page-size=16384'
for target in aarch64-linux-android x86_64-linux-android
    cargo build --locked --release --target "$target"; or exit 1
end
mkdir -p "$repo/mobile/android/app/src/main/jniLibs/arm64-v8a" "$repo/mobile/android/app/src/main/jniLibs/x86_64"
cp target/aarch64-linux-android/release/libhrafnsyn_mobile.so "$repo/mobile/android/app/src/main/jniLibs/arm64-v8a/"
cp target/x86_64-linux-android/release/libhrafnsyn_mobile.so "$repo/mobile/android/app/src/main/jniLibs/x86_64/"
