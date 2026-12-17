{ ... }:
{
  # Home-side Proton helpers. protontricks itself is installed at the NixOS
  # layer via programs.steam.protontricks (modules/gaming/steam.nix).
  flake.modules.homeManager.proton = {
    # nushell vendor autoload, same mechanism as depot-fill.nu.
    xdg.dataFile."nushell/vendor/autoload/proton.nu".source = ./proton.nu;
  };
}
