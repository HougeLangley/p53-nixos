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
    # Verified nvdriver v0.5.0 upstream release (tag v0.5.0, commit 9d0dd32c), pinned for reproducible builds.
    nvdriver-src = {
      url = "github:nvdriver/nvdriver/9d0dd32c1a08968b77a6ede0cebad6ed4d700868";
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
