{ ... }:
{
  # Bigscreen Beyond 2 — wired DisplayPort, Lighthouse-tracked, AMD GPUs only.
  #
  # NOT imported by any host yet: Jezrien still streams to a Quest 2. When the
  # headset arrives, swap `meta-quest-2` for `bigscreen-beyond` in
  # modules/hosts/jezrien/default.nix and delete modules/vr/meta-quest-2.nix.
  #
  # Needs at least one SteamVR base station, and SteamVR installed through
  # Steam: Monado's steamvr_lh driver loads SteamVR's own lighthouse driver at
  # runtime rather than reimplementing it.
  flake.modules.nixos.bigscreen-beyond =
    { pkgs, ... }:
    {
      # The panel does not light up on a stock kernel. Two AMD-side patches:
      #
      #  * drm/edid series (7 parts) — VESA vendor-specific data blocks, DSC DPP
      #    passthru and MSO handling, which is what makes the display usable.
      #    Submitted upstream, so this entry should disappear once it lands:
      #    https://lore.kernel.org/all/20251202110218.9212-1-iam@lach.pw/
      #  * amdgpu DSC QP tables — without it, fine geometry (fences, lettering,
      #    cockpit text) shows "rainbow static" artifacts.
      #
      # Both variants here target kernel 7.3+, matching Jezrien's zen kernel.
      # Pinned by hash: if the wiki edits a file in place the build fails loudly
      # instead of quietly changing the kernel.
      boot.kernelPatches = [
        {
          name = "bigscreen-beyond-display";
          patch = pkgs.fetchurl {
            url = "https://vronlinux.org/docs/hardware/bigscreen-beyond/bigscreen-beyond-kernel.patch";
            hash = "sha256-+5GJqkxVifzsMWuE4/M/GfZs8+cCWTkNOyS+ahJh3HM=";
          };
        }
        {
          name = "bigscreen-beyond-amd-dsc";
          patch = pkgs.fetchurl {
            url = "https://vronlinux.org/docs/hardware/bigscreen-beyond/amd-bsb-dsc-fix.patch";
            hash = "sha256-dczA89gYN3bPYo0HW4FlTTkNA6muo9BDkiKP5poPcSg=";
          };
        }
      ];

      # Vendor 35bd. GROUP rather than TAG+="uaccess": NixOS writes extraRules
      # into 99-local.rules, which runs after logind's seat rules, so uaccess
      # tagging there is unreliable. dusty is already in plugdev.
      services.udev.extraRules = ''
        # Bigscreen Beyond
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="35bd", ATTRS{idProduct}=="0101", MODE="0660", GROUP="plugdev"
        # Bigscreen Beyond Firmware Mode
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="35bd", ATTRS{idProduct}=="4004", MODE="0660", GROUP="plugdev"
        # Bigscreen Beyond Error Mode
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="35bd", ATTRS{idProduct}=="1001", MODE="0660", GROUP="plugdev"
      '';

      services.monado = {
        enable = true;
        highPriority = true;
        defaultRuntime = true;
      };

      # Turns on Monado's steamvr_lh driver, which provides headset and base
      # station tracking. Without it Monado starts but nothing is tracked.
      systemd.user.services.monado.environment.STEAMVR_LH_ENABLE = "true";
    };
}
