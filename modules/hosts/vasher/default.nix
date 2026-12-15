{ inputs, self, ... }:
{
  imports = [ ./_image.nix ];

  flake.nixosConfigurations.vasher = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      inputs.shardpool.modules.nixos.nix-defaults
      self.modules.nixos.dotfiles-overlays
      ./_role.nix
      ./_platform-lxc.nix
      self.modules.nixos.vasher-cache
      self.modules.nixos.vasher-cache-serve
      self.modules.nixos.vasher-prebuild
    ];
    specialArgs = { inherit inputs; };
  };
}
