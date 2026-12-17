# Installed Steam games that have a Proton prefix (compatdata/<appid>), i.e.
# what protontricks can act on. Native Linux games and Proton/runtime tools
# have no prefix and drop out. Scans only the default Steam library.
def "nu-complete proton-apps" [] {
    let steamapps = ($env.HOME | path join ".local/share/Steam/steamapps")
    let entries = (
        glob ($steamapps | path join "appmanifest_*.acf")
        | each {|f|
            let text = (open --raw $f)
            let appid = ($text | parse --regex '"appid"\s+"(?<v>\d+)"' | get v.0?)
            if $appid != null and ($steamapps | path join "compatdata" $appid | path exists) {
                let name = ($text | parse --regex '"name"\s+"(?<v>[^"]+)"' | get v.0?)
                {value: $appid, description: ($name | default "unknown")}
            }
        }
        | compact
    )
    {
        options: {completion_algorithm: "fuzzy", match_description: true},
        completions: $entries,
    }
}

# Tab-completes protontricks' APPID with game titles (fuzzy). Options after
# APPID are winetricks' own and pass through untouched. Nushell sends declared
# flags by their long name (-c -> --command), so every long name must exist.
extern "protontricks" [
    appid?: string@"nu-complete proton-apps"   # Steam AppID
    ...winetricks_args: string                 # winetricks verbs/options
    --help (-h)
    --verbose (-v)                              # more logging
    --no-term
    --no-runtime                                # disable Steam Runtime
    --no-bwrap                                  # disable bwrap containerization
    --background-wineserver
    --no-background-wineserver
    --cwd-app                                   # run in the game's install dir
    --search (-s): string                       # search installed games by name
    --search-all (-S): string                   # search all Steam installations
    --list (-l)                                 # list installed games
    --list-all (-L)                             # list games in all Steam installations
    --command (-c): string                      # run a shell command in the prefix env
    --gui
    --version (-V)
]
