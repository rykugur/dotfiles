{ ... }:
{
  flake.modules.nixos.vr =
    { pkgs, ... }:
    {
      # Temporary ADB support for Quest 2 USB streaming.
      # Remove android-tools when switching to Bigscreen Beyond 2.
      environment.systemPackages = [ pkgs.android-tools ];

      services.wivrn = {
        enable = true;
        highPriority = true;
        # ADB carries the USB stream, so no LAN firewall ports are needed.
        openFirewall = false;
      };
    };
}
