{
  description = "Firefox/Chrome browser extension";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = {nixpkgs, ...}: let
    systems = ["x86_64-linux" "aarch64-darwin"];
  in {
    devShells = nixpkgs.lib.genAttrs systems (system: {
      default = let
        pkgs = nixpkgs.legacyPackages.${system};
      in
        pkgs.mkShellNoCC {
          packages = with pkgs;
            [
              nodejs
              typescript-language-server
              firefox-devedition
            ]
            # chromium for darwin not on nixpkgs, install with homebrew instead
            ++ lib.optional stdenv.isLinux chromium;
        };
    });
  };
}
