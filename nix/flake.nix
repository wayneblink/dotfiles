{
  description = "nix config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      darwin,
      nix-homebrew,
      ...
    }@inputs:
    let
      users = {
        wayne = {
          name = "wayne";
          username = "wayneblink";
          email = "darylblink@ymail.com";
        };
        dblink = {
          name = "dblink";
          username = "wayneblink";
          email = "darylblink@ymail.com";
        };
      };

      mkNixosConfiguration =
        hostname: username:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs hostname;
            userConfig = users.${username};
            nixosModules = "${self}/modules/nixos";
          };
          modules = [
            ./hosts/${hostname}
          ];
        };

      mkHomeConfiguration =
        system: username: hostname:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system; };
          extraSpecialArgs = {
            inherit inputs hostname;
            userConfig = users.${username};
            nhModules = "${self}/modules/home-manager";
          };
          modules = [ ./home/${username}/${hostname} ];
        };

      mkDarwinConfiguration =
        hostname: username:
        darwin.lib.darwinSystem {
          specialArgs = {
            inherit inputs hostname;
            userConfig = users.${username};
          };
          modules = [
            { nixpkgs.hostPlatform = "aarch64-darwin"; }
            ./hosts/${hostname}
            home-manager.darwinModules.home-manager
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                enable = true;
                enableRosetta = true;
                user = username;
              };
            }
          ];
        };

    in
    {
      nixosConfigurations = {
        dev = mkNixosConfiguration "dev" "wayne";
        wsl = mkNixosConfiguration "wsl" "dblink";
      };

      darwinConfigurations = {
        MacBookAir = mkDarwinConfiguration "MacBookAir" "wayne";
      };

      homeConfigurations = {
        "wayne@dev" = mkHomeConfiguration "x86_64-linux" "wayne" "dev";
        "dblink@wsl" = mkHomeConfiguration "x86_64-linux" "dblink" "wsl";
        "wayne@MacBookAir" = mkHomeConfiguration "aarch64-darwin" "wayne" "MacBookAir";
      };
    };
}
