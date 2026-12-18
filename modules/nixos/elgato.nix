{ ... }:
{
  # Elgato hardware. The Wave:3 needs nothing here: its audio interfaces use the
  # kernel's snd-usb-audio driver, and no Linux tool uses its vendor control
  # interface. The Stream Deck runs through OpenDeck.
  flake.modules.nixos.elgato =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.opendeck ];
      # Upstream's rules list exact Stream Deck product IDs (original 0060/006d
      # included), so other Elgato devices such as the Wave:3 are untouched.
      services.udev.packages = [ pkgs.opendeck ];
    };
}
