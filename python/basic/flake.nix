{
  description = "Python dev shell with packages from nixpkgs, no package manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = {nixpkgs, ...}: let
    systems = ["x86_64-linux" "aarch64-darwin"];
  in {
    devShells = nixpkgs.lib.genAttrs systems (system: {
      default = let
        pkgs = nixpkgs.legacyPackages.${system};

        # Define Python version here
        python-interpreter = pkgs.python3;
        python-packages = ps:
          with ps; [
            pandas
            requests
            (let
              pname = "openlocationcode";
              version = "1.0.1";
            in
              ps.buildPythonPackage {
                inherit pname version;
                pyproject = true;
                build-system = [ps.setuptools];
                src = pkgs.fetchPypi {
                  inherit pname version;
                  sha256 = "sha256-b8AQioIUtl10lkEFvWlkWop1KSN/Deaq3PqDzDNzs1k=";
                };
                doCheck = false;
              })
          ];
      in
        pkgs.mkShellNoCC {
          packages = [
            (python-interpreter.withPackages python-packages)
          ];
        };
    });
  };
}
