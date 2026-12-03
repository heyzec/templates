{
  description = "Full-stack dev shell: React + TypeScript; FastAPI + Python; PostgreSQL";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };
    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
    };
  };

  outputs = {nixpkgs, ...} @ inputs: let
    systems = ["x86_64-linux" "aarch64-darwin"];

    # Backend virtualenv, built by nix from backend/pyproject.toml and backend/uv.lock
    mkBackendVenv = pkgs: let
      python = pkgs.python3;
      workspaceRoot = pkgs.lib.sourceByRegex ./backend [
        "pyproject.toml"
        "uv.lock"
      ];
      workspace = inputs.uv2nix.lib.workspace.loadWorkspace {inherit workspaceRoot;};
      overlay = workspace.mkPyprojectOverlay {
        sourcePreference = "wheel";
      };
      baseSet = pkgs.callPackage inputs.pyproject-nix.build.packages {inherit python;};
      pythonSet = baseSet.overrideScope (
        pkgs.lib.composeManyExtensions [
          inputs.pyproject-build-systems.overlays.default
          overlay
        ]
      );
    in
      pythonSet.mkVirtualEnv "backend-venv" workspace.deps.default;
  in {
    devShells = nixpkgs.lib.genAttrs systems (system: let
      pkgs = nixpkgs.legacyPackages.${system};

      backendVenv = mkBackendVenv pkgs;

      # Frontend node_modules built by nix from frontend/package-lock.json
      frontendDeps = pkgs.importNpmLock.buildNodeModules {
        npmRoot = ./frontend;
        inherit (pkgs) nodejs;
      };
    in {
      default = pkgs.mkShellNoCC {
        packages = with pkgs;[
          # Task runner (see justfile)
          just
          # Frontend
          nodejs
          typescript-language-server
          # Backend
          uv
          backendVenv
          # Database
          pkgs.postgresql # for psql client
        ];

        # https://pyproject-nix.github.io/uv2nix/usage/getting-started.html
        env = {
          UV_NO_SYNC = "1"; # uv must not create .venv (the nix venv is used)
          UV_PYTHON = pkgs.python3.interpreter; # same interpreter as backendVenv
          UV_PYTHON_DOWNLOADS = "never"; # uv must not fetch its own Python
        };

        shellHook = ''
          # Link nix-built packages into frontend/node_modules (dir stays writable).
          if [ -d frontend ]; then
            mkdir -p frontend/node_modules
            for entry in ${frontendDeps}/node_modules/* ${frontendDeps}/node_modules/.[!.]*; do
              [ -e "$entry" ] || continue
              target="frontend/node_modules/$(basename "$entry")"
              rm -rf "$target"
              ln -s "$entry" "$target"
            done
          fi

          echo "Node $(node --version), $(python3 --version), $(psql --version)"
        '';
      };
    });
  };
}
