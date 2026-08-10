{
  description = "Rust dev shell with cargo";

  inputs = {nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";};

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    targetSystems = ["x86_64-linux" "aarch64-darwin"];
    rev = self.shortRev or self.dirtyShortRev or "dirty";
  in {
    devShells = nixpkgs.lib.genAttrs targetSystems (system: {
      default = import ./shell.nix {
        pkgs = nixpkgs.legacyPackages.${system};
      };
    });

    packages = nixpkgs.lib.genAttrs targetSystems (
      system: {
        default = nixpkgs.legacyPackages.${system}.callPackage ./package.nix {
          inherit rev;
        };
      }
    );

    checks = nixpkgs.lib.genAttrs targetSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
      app = self.packages.${system}.default;
    in {
      # Lint with cargo fmt
      lint =
        pkgs.runCommand "check-lint" {
          nativeBuildInputs = [pkgs.cargo pkgs.rustfmt];
        } ''
          cd ${self}
          cargo fmt --check
          touch $out
        '';

      # Build and test the package (buildRustPackage runs `cargo test`)
      build = app;

      # Runs the binary and checks its output
      run = pkgs.runCommand "check-run" {} ''
        ${app}/bin/app | grep -qx "Hello World!"
        touch $out
      '';

      # Ensure dev shell buildable
      devShell = self.devShells.${system}.default;
    });
  };
}
