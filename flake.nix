{
  description = "A collection of flake templates";

  outputs = {self}: let
    python = import ./python;
    nodejs = import ./nodejs;
  in {
    templates = {
      basic = {
        path = ./basic;
        description = "Basic direnv dev shell";
      };

      # Python
      inherit (python) python python-poetry python-uv2nix;
      inherit (python) python-telegram-bot;
      # JavaScript / Node.js
      inherit (nodejs) nodejs browser-ext vscode-ext bun2nix;
      # Go
      go = {
        path = ./go;
        description = "Go dev shell";
      };
      # Rust
      rust = {
        path = ./rust;
        description = "Rust dev shell with cargo";
      };

      postgres = {
        path = ./postgres;
        description = "Dev shell with a local PostgreSQL server";
      };
      fullstack = {
        path = ./fullstack;
        description = "React + TypeScript; FastAPI + Python; PostgreSQL";
      };
      tectonic = {
        path = ./tectonic;
        description = "LaTeX project built with Tectonic";
      };

      vm = {
        path = ./vm;
        description = "NixOS VM built with nixos-rebuild build-vm";
      };
      digitalocean = {
        path = ./digitalocean;
        description = "NixOS on a DigitalOcean Droplet, deployed with Terraform";
      };

      default = self.templates.basic;
    };
  };
}
