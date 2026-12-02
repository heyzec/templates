# Adapted from https://zeroes.dev/p/nix-recipe-for-postgresql/
{
  description = "Dev shell with a local PostgreSQL server";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    postgresql = pkgs.postgresql_18;

    postgresConf = pkgs.writeText "postgresql.conf" ''
      # Add Custom Settings
      log_min_messages = warning
      log_min_error_statement = error
      log_min_duration_statement = 100  # ms
      log_connections = on
      log_disconnections = on
      log_duration = on
      #log_line_prefix = '[] '
      log_timezone = 'UTC'
      log_statement = 'all'
      log_directory = 'pg_log'
      log_filename = 'postgresql-%Y-%m-%d_%H%M%S.log'
      logging_collector = on
    '';

    # Define your scripts/aliases
    # https://github.com/direnv/direnv/issues/73#issuecomment-2478178424
    scripts = [
      (pkgs.writeShellScriptBin "start" ''pg_ctl -o "-p 5432 -k '$PGDATA'" start "$@"'')
      (pkgs.writeShellScriptBin "pg" ''psql -p 5432 -U postgres "$@"'')
      (pkgs.writeShellScriptBin "stop" ''pg_ctl stop "$@"'')
    ];
  in {
    devShells.${system}.default = pkgs.mkShellNoCC {
      packages =
        [
          postgresql
        ]
        ++ scripts;

      inherit postgresConf;

      # ENV Variables
      # LD_LIBRARY_PATH = "${pkgs.geos}/lib:${pkgs.gdal}/lib";

      # Post Shell Hook
      shellHook = ''
        echo Using $(postgres --version)

        # Setup: other env variables
        export PGDATA="$(pwd)/.pg"
        export PGHOST="$PGDATA"
        # Setup: DB
        [ ! -d "$PGDATA" ] && pg_ctl initdb -o "-U postgres" && cat "$postgresConf" >> "$PGDATA/postgresql.conf"

        echo ============================================================
        echo ============================================================
        echo 'Start the server: `start`'
        echo 'Connect to the server: `pg`'
        echo 'Stop the server: `stop`'
        echo ============================================================
        echo ============================================================
      '';
    };

    # Run with `nix flake check`
    checks.${system}.postgres = pkgs.runCommand "postgres-smoke-test" {
      nativeBuildInputs = [postgresql];
    } ''
      export PGDATA=$TMPDIR/pg PGHOST=$TMPDIR
      initdb -U postgres >/dev/null
      cat ${postgresConf} >> $PGDATA/postgresql.conf
      pg_ctl -w -o "-k $PGHOST -c listen_addresses=" start >/dev/null
      test "$(psql -U postgres -tAc 'select 41+1')" = 42
      test "$(psql -U postgres -tAc 'show log_statement')" = all
      pg_ctl stop >/dev/null
      touch $out
    '';
  };
}
