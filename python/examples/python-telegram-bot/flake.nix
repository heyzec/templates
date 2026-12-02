{
  description = "Telegram bot using python-telegram-bot";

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
            python-dotenv
            python-telegram-bot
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
