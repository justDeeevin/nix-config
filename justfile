set shell := ["nu", "-c"]
set lists
set unstable

switch:
    nh os switch .

switch-bell:
    just switch | ignore; print "\a"

clean:
    nh clean all --no-direnv

packages-path := "global/graphical/home-packages.json"

[arg("noswitch", long, short='N', flag)]
@install package noswitch:
    print -e $"(ansi attr_bold)add to file(ansi reset)"

    open {{packages-path}} \
    | if {{package}} in $in { print -e "already installed"; exit 1 } else { $in } \
    | append {{package}} \
    | sort -i \
    | save -f {{packages-path}}

    {{ if !noswitch {"just switch"} }}

[arg("noswitch", long, short='N', flag)]
@uninstall package noswitch:
    print -e $"(ansi attr_bold)remove from file(ansi reset)"

    open {{packages-path}} \
    | if {{package}} not-in $in { print -e "not installed"; exit 1 } else { $in } \
    | where $it != {{package}} \
    | save -f {{packages-path}}

    {{ if !noswitch {"just switch"} }}
