### Building and Applying Configurations

NixOS:
```
sudo nixos-rebuild switch --flake .#{machine}
```

nix-darwin:
```
sudo darwin-rebuild switch --flake .#{machine}
```

home-manager:
```
home-manager switch --flake .#{user}@{machine}
```

NOTE: on fresh systems, bootstrap Home Manager first:
```
nix run github:nix-community/home-manager -- switch --flake .#{user}@{machine}
```


### Updating flakes

Routine update (system + tooling):
```
nix flake update nixpkgs
```

Full update (also refreshes nix-darwin, nix-homebrew, NixOS-WSL):
```
nix flake update
nix flake check
```
