{ ... }:
{
  # TEMPORARY — Meta Quest 2 over WiVRn, used as a testbed for Star Citizen's
  # experimental VR while deciding on a real headset. Delete this file (and its
  # import in modules/hosts/jezrien/default.nix) once the Bigscreen Beyond 2 is
  # in use; modules/vr/bigscreen-beyond.nix replaces it wholesale.
  flake.modules.nixos.meta-quest-2 =
    { pkgs, ... }:
    {
      # ADB carries the USB stream to the headset. Goes away with this module.
      environment.systemPackages = [ pkgs.android-tools ];

      services.wivrn = {
        enable = true;
        highPriority = true;
        # ADB carries the USB stream, so no LAN firewall ports are needed.
        openFirewall = false;
      };
    };
}
