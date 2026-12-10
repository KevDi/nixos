{
  description = "ThinkPad T450s - NixOS + Hyprland Konfiguration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      mkHost =
        {
          withNvidia,
          isVm ? false,
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/thinkpad-nixos/configuration.nix
            ./hosts/thinkpad-nixos/hardware-configuration.nix
            ./modules/hyprland.nix
            ./modules/networking.nix
            ./modules/sddm.nix
            ./modules/podman.nix
            ./modules/firefox.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup"; # bereits vorhandene Dateien sichern statt abbrechen
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.kev = import ./home/kev/home.nix;
            }
          ]
          ++ nixpkgs.lib.optional withNvidia ./modules/nvidia.nix
          ++ nixpkgs.lib.optional isVm ./modules/vm-guest.nix;
        };
    in
    {
      nixosConfigurations = {
        # Echtes ThinkPad T450s (mit NVIDIA Optimus / Offload)
        thinkpad-nixos = mkHost { withNvidia = true; };

        # Testsystem in einer virtuellen Maschine (ohne NVIDIA)
        thinkpad-nixos-vm = mkHost {
          withNvidia = false;
          isVm = true;
        };
      };
    };
}
