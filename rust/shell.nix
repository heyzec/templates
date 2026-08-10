{pkgs ? import <nixpkgs> {}}:
pkgs.mkShell {
  packages = with pkgs; [
    # Compilers
    rustc
    cargo

    # Tools
    rust-analyzer
    rustfmt
    clippy
  ];
}
