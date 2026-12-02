# Build the VM using:
# nixos-rebuild build-vm --flake .#vm
# nixos-rebuild build-vm-with-bootloader --flake .#vm
{
  description = "NixOS VM built with nixos-rebuild build-vm";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = {
    self,
    nixpkgs,
    ...
  } @ inputs: let
    inherit (self) outputs;
  in {
    nixosConfigurations = {
      "vm" = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs outputs;
        };
        modules = [
          {
            nixpkgs.hostPlatform = "x86_64-linux"; # needed for flakes
            users.users = {
              "user" = {
                initialPassword = "password";
                isNormalUser = true;
                extraGroups = ["wheel"];
              };
            };
            system.stateVersion = "26.11";

            # Placeholders so the full system evaluates (`nix flake check`).
            # build-vm and build-vm-with-bootloader use their own disk instead.
            fileSystems."/" = {
              device = "/dev/disk/by-label/nixos";
              fsType = "ext4";
            };
            boot.loader.grub.device = "nodev";
          }
        ];
      };
    };
  };
}
