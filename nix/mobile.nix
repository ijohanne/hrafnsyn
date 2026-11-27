{ pkgs }:
let
  commands = [ "android" "ios" "ios-release" "ios-test" ];
  entrypoint = command: {
    type = "app";
    program = toString (pkgs.writeScript "hrafnsyn-${command}" ''
      #!${pkgs.fish}/bin/fish
      set -l repo (${pkgs.git}/bin/git rev-parse --show-toplevel 2>/dev/null)
      if test -z "$repo"; or not test -f "$repo/mobile/scripts/run-mobile.fish"
          echo 'Run this command from a Hrafnsyn checkout (including its subdirectories).' >&2
          exit 2
      end
      cd "$repo"; or exit 1
      exec ${pkgs.nix}/bin/nix develop "$repo#mobile" -c fish \
          "$repo/mobile/scripts/run-mobile.fish" ${command} $argv
    '');
  };
in
{
  apps = builtins.listToAttrs (map (command: {
    name = command;
    value = entrypoint command;
  }) commands);

  shell = pkgs.mkShell {
    packages = with pkgs; [ fish git python3 openssl rustup jdk17 pkg-config ]
      ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.xcodegen ];
    JAVA_HOME = "${pkgs.jdk17}";
    HRAFNSYN_MOBILE_SHELL = "1";
  };
}
