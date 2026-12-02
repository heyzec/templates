{
  description = "Node.js dev shell with yarn";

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
          packages = with pkgs; [
            nodejs
            yarn
            # If nodejs is hard-coded to a specific version, node version in yarn also needs to be overridden
            # Otherwise, `node --version` will not align with `yarn node --version`
            # (yarn.override { nodejs = nodejs; })
            typescript-language-server
          ];
        };
    });
  };
}
