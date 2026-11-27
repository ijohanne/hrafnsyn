#!/usr/bin/env fish
# Run from any working directory; Nix's shell hook must run in this repository.
set -l repo (path resolve (path dirname (status filename))/../..)
cd "$repo"; or exit 1
exec nix develop "$repo#mobile" -c fish "$repo/mobile/scripts/run-mobile.fish" ios-release $argv
