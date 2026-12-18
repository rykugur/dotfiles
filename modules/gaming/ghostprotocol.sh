# ghostprotocol: run EVE Frontier's ghostprotocol.exe against the running game.
# The game runs inside Steam's FHS sandbox, whose private /tmp hides the prefix's
# wineserver socket from the host. Enter that sandbox and reuse the game's own Wine
# and Wine environment, so this joins the game's wineserver and sees its named pipes.

pid=$(pgrep -f '\\EVE Frontier\\stillness\\bin64\\exefile\.exe' | head -n1 || true)
if [[ -z $pid ]]; then
  echo "ghostprotocol: EVE Frontier is not running; start the game first" >&2
  exit 1
fi

# /proc/PID/exe is <proton>/files/lib/wine/<arch>-unix/wine64-preloader.
exe=$(readlink "/proc/$pid/exe")
wine="${exe%/lib/wine/*}/bin/wine"

# argv[0] is the game's Windows path. Read only argv[0]: the rest holds a login token.
game=$(tr '\0' '\n' <"/proc/$pid/cmdline" | head -n1)
gp="${game%\\*}\\ghostprotocol.exe"

mapfile -t envs < <(tr '\0' '\n' <"/proc/$pid/environ" |
  grep -E '^(WINEPREFIX|WINEESYNC|WINEFSYNC|WINEDLLPATH|LD_LIBRARY_PATH|WINEDLLOVERRIDES)=')

run=(nsenter -t "$pid" -U -m --preserve-credentials --
  env "${envs[@]}" WINEDEBUG=-all "$wine")

# Wine's console prints the program's VT escape codes as text, so a terminal on
# stdout garbles cockpit's full-screen view. msyspty puts the program's stdout on an
# MSYS-style pty pipe instead (Rust's IsTerminal still says "terminal", which
# CONFIGURATION/F4 needs) and relays the bytes; `| cat` keeps msyspty's own stdout
# off the console too. Keys and the terminal size still come through Wine's console
# on stdin. MCP use (stdout is a pipe) needs none of it.
if [[ -t 1 ]]; then
  "${run[@]}" "$MSYSPTY" "$gp" "$@" | cat
  exit
fi
exec "${run[@]}" "$gp" "$@"
