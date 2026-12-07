{ inputs, ... }:
{
  # This one brings our custom packages from the 'pkgs' directory
  additions =
    final: _prev:
    import ../pkgs {
      pkgs = final;
      inherit inputs;
    };

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications =
    final: prev:
    let
      system = prev.stdenv.hostPlatform.system;
    in
    {
      # Backport https://github.com/NixOS/nixpkgs/pull/596428 until the pin
      # includes it: Discord's new bootstrapper must use the bundled modules.
      discord =
        if prev.stdenv.hostPlatform.isLinux then
          prev.discord.override {
            unwrappedDiscord = prev.discord.unwrappedDiscord.overrideAttrs (old: {
              postInstall = (old.postInstall or "") + ''
                for app in "$out"/opt/*/; do
                  ${prev.jq}/bin/jq --arg root "''${app}modules" \
                    '. + { disableUpdater: true, localModulesRoot: $root }' \
                    "$app/resources/build_info.json" > build_info.json
                  install -m444 build_info.json "$app/resources/build_info.json"
                done
              '';
            });
          }
        else
          prev.discord;

      # Backport https://github.com/pyfa-org/Pyfa/pull/2835 while nixpkgs still
      # depends on insecure python-jose. Drop once nixpkgs ships the migration.
      pyfa = prev.pyfa.overridePythonAttrs (old: {
        dependencies = builtins.filter (dep: dep.pname != "python-jose") old.dependencies ++ [
          prev.python3Packages.pyjwt
        ];
        # Release sources use CRLF; fetchpatch normalizes the diff to LF.
        prePatch = (old.prePatch or "") + ''
          ${prev.dos2unix}/bin/dos2unix service/esiAccess.py
        '';
        patches = (old.patches or [ ]) ++ [
          (prev.fetchpatch {
            url = "https://github.com/pyfa-org/Pyfa/commit/d1b4651ab111916669a86b0ce1a2b838d4fb51ba.patch";
            includes = [ "service/esiAccess.py" ];
            hash = "sha256-S7TekzWrCEoqB/SyMTuzUg1pODljIHFKqj8jNSXvuMM=";
          })
        ];
      });

      # 0.9.5 port of martinholy/herdr copy-on-select-primary + paste-on-middle-click.
      # Upstream does not take outside PRs; drop when a release ships these settings.
      herdr = prev.herdr.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./herdr-primary-selection.patch ];
      });

      # Ghostty GTK swallows left-click when the render widget was unfocused
      # (meant for Ghostty splits). That drops the first click into Herdr.
      # Pass it through; Jezrien does not use Ghostty splits.
      ghostty = prev.ghostty.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ prev.lib.optionals prev.stdenv.hostPlatform.isLinux [
          ./ghostty-unfocused-left-click.patch
        ];
      });

      # nixpkgs' dart-fixup-hook passes LD_LIBRARY_PATH to wrapProgram with
      # literal `"` characters around it, so makeWrapper bakes a leading `"` into
      # the first entry and a trailing `"` into the last. dart:ffi's
      # DynamicLibrary.open("libsqlite3.so") then fails, Fladder's synced-item
      # lookup throws on every playback attempt, and the UI only says "There was
      # an error finding a compatible media type". Re-wrap the cached build rather
      # than rebuilding Flutter for a one-line fix; drop this once nixpkgs ships
      # the corrected hook (already fixed on master).
      fladder = prev.runCommand "fladder-${prev.fladder.version}" { inherit (prev.fladder) meta; } ''
        mkdir -p $out/bin
        sed "/LD_LIBRARY_PATH/{s|'\"/nix/store|'/nix/store|g; s|/lib\"'|/lib'|g}" \
          ${prev.fladder}/bin/fladder > $out/bin/fladder
        chmod +x $out/bin/fladder
        ln -s ${prev.fladder}/share $out/share
      '';

      # openldap's syncreplication test (test017) is timing-sensitive and flaky in Nix's sandbox
      openldap = prev.openldap.overrideAttrs (_: {
        doCheck = false;
      });
      rtk = prev.rtk.overrideAttrs (_: {
        doCheck = false;
      });
      # 3.2.1 still calls obs_properties_add_button; OBS 32.2 deprecates it and the plugin's -Werror fails the build.
      obs-studio-plugins = prev.obs-studio-plugins // {
        obs-move-transition = prev.obs-studio-plugins.obs-move-transition.overrideAttrs (old: {
          cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DCMAKE_COMPILE_WARNING_AS_ERROR=OFF" ];
        });
      };

      audiorelay = prev.callPackage "${inputs.ryze312-stackpkgs}/packages/audiorelay.nix" { };
      hyprprop = inputs.hyprland-contrib.packages.${system}.hyprprop;
      hyprland-qtutils = inputs.hyprland-qtutils.packages."${system}".default;

      kubernetes-helm-wrapped = prev.wrapHelm prev.kubernetes-helm {
        plugins = with prev.kubernetes-helmPlugins; [
          helm-diff
          helm-secrets
          helm-s3
        ];
      };
      karabiner-elements = prev.karabiner-elements.overrideAttrs (old: {
        version = "14.13.0";
        src = prev.fetchurl {
          inherit (old.src) url;
          hash = "sha256-gmJwoht/Tfm5qMecmq1N6PSAIfWOqsvuHU8VDJY8bLw=";
        };
      });

      lib = prev.lib // {
        fetch7z =
          { url, sha256 }:
          let
            filename = baseNameOf url;
            pname = final.lib.strings.removeSuffix ".7z" filename;
            archive = prev.fetchurl { inherit url sha256; };
          in
          prev.runCommand pname
            {
              src = archive;
              nativeBuildInputs = [ prev.p7zip ];
              preferLocalBuild = true;
              allowSubstitutes = false;
              # outputHashMode = "recursive";
              # outputHashAlgo = "sha256";
            }
            ''
              mkdir -p $out
              7za x $src -o$out

              # strip top-level dir
              if [ "$(ls -A $out)" = "${pname}" ] || [ "$(ls -A $out)" = "GraphicsLib_1.12.1" ]; then  # Adjust if needed
                mv $out/* $out/ 2>/dev/null || true
                rmdir $out/$(ls -A $out 2>/dev/null) 2>/dev/null || true
              fi          
            '';
      };
    };
}
