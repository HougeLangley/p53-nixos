{
  description = "ThinkPad P53 NixOS with ZFS and Caelestia";

  inputs = {
    nixpkgs.url = "https://mirrors.ustc.edu.cn/nix-channels/nixos-unstable/nixexprs.tar.xz";
    home-manager = {
      url = "git+file:///etc/nixos/sources/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    caelestia-shell = {
      url = "git+file:///etc/nixos/sources/caelestia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Local prototype pin for the verified nvdriver stack (commit a803cc0b).
    # Replace with github:nvdriver/nvdriver/<commit> once the branch is pushed.
    nvdriver-src = {
      url = "git+file:///home/hougelangley/nvdriver?rev=a803cc0b96255c89899eb77325a16483f8ae38e3";
      flake = false;
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, caelestia-shell, ... }:
    let
      commonModules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.hougelangley = import ./home.nix;
        }
      ];
      mkSystem = extraModules: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = commonModules ++ extraModules;
      };
    in
    {
      nixosConfigurations = {
        p53 = mkSystem [ ];
      };

      packages.x86_64-linux =
        let
          p53 = self.nixosConfigurations.p53;
          nvdriver-kmod = p53.pkgs.callPackage ./pkgs/nvdriver {
            kernel = p53.config.boot.kernelPackages.kernel;
            src = inputs.nvdriver-src;
          };
        in
        {
          inherit nvdriver-kmod;
          default = nvdriver-kmod;
        };
    };
}
