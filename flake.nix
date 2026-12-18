{
  description = "我的 Mac 配置：nix-darwin + home-manager";

  inputs = {
    # 稳定版。想升级到新版本时，三个分支号一起改，然后 `nix flake update`
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, home-manager, ... }:
    let
      # 每台 Mac 一行。名字用 `scutil --get LocalHostName` 的输出。
      # system: Apple 芯片用 "aarch64-darwin"，Intel 用 "x86_64-darwin"。
      hosts = import ./hosts;

      mkDarwin = hostname: { system, user }:
        nix-darwin.lib.darwinSystem {
          specialArgs = { inherit inputs self hostname user; };
          modules = [
            { nixpkgs.hostPlatform = system; }
            ./modules/darwin
            home-manager.darwinModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "before-nix";
              home-manager.extraSpecialArgs = { inherit inputs hostname user; };
              home-manager.users.${user} = import ./modules/home;
            }
          ] ++ nixpkgs.lib.optional (builtins.pathExists ./hosts/${hostname}.nix) ./hosts/${hostname}.nix;
        };
    in
    {
      darwinConfigurations = builtins.mapAttrs mkDarwin hosts;
    };
}
