{
  inputs,
}:
let
  username = "qitoy";
  system = "x86_64-linux";
in
inputs.nixpkgs.lib.nixosSystem {
  inherit system;
  specialArgs = { inherit username; };
  modules = [
    inputs.xremap.nixosModules.default
    ../../nixos
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t14-amd-gen5

    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        extraSpecialArgs = {
          inherit inputs username;
        };
        useUserPackages = true;
        useGlobalPkgs = true;
        users."${username}" = import ./home-manager.nix;
      };
    }
  ];
}
