{ ... }:
{
  # EVE Frontier's GHOST PROTOCOL (the game's external-program API) for omp. The
  # game runs under Proton; see Arcanum: wiki/Reference/EVE Frontier Controllers.md.
  # Move/Sui dev tooling is the separate `eve-frontier-dev` module.
  flake.modules.homeManager.eve-frontier =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Windows helper giving ghostprotocol.exe an MSYS-style pty pipe; see msyspty.c.
      msyspty = pkgs.pkgsCross.mingw-msvcrt-x86_64.stdenv.mkDerivation {
        name = "msyspty";
        src = ./msyspty.c;
        dontUnpack = true;
        buildPhase = "$CC -O2 -municode -Wall -Werror -o msyspty.exe $src";
        installPhase = "install -Dm755 msyspty.exe $out/bin/msyspty.exe";
      };

      ghostprotocol = pkgs.writeShellApplication {
        name = "ghostprotocol";
        runtimeInputs = with pkgs; [
          coreutils
          gnugrep
          procps
          util-linux
        ];
        text = ''
          MSYSPTY=${msyspty}/bin/msyspty.exe
        ''
        + builtins.readFile ./ghostprotocol.sh;
      };

      # omp reads project MCP config from its launch dir, so the server loads only
      # in sessions started here, not in every omp session.
      playDir = "eve-frontier-omp";

      frontier-omp = pkgs.writeShellApplication {
        name = "frontier-omp";
        text = ''
          # Play EVE Frontier through GHOST PROTOCOL: Sonnet unless --model is given.
          model=(--model anthropic/claude-sonnet-5)
          for arg in "$@"; do
            case $arg in --model | --model=*) model=() ;; esac
          done
          exec omp --cwd "${config.xdg.dataHome}/${playDir}" --only-mcp ghostprotocol "''${model[@]}" "$@"
        '';
      };
    in
    {
      home.packages = [
        ghostprotocol
        frontier-omp
      ];

      # "omp" is the program name the game paired; changing it needs a new pairing.
      xdg.dataFile."${playDir}/.omp/mcp.json".text = builtins.toJSON {
        mcpServers.ghostprotocol = {
          type = "stdio";
          command = lib.getExe ghostprotocol;
          args = [
            "--program"
            "omp"
            "mcp"
          ];
        };
      };
    };
}
