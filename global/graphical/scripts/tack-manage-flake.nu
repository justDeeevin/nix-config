export def "tack manage-flake" []: nothing -> nothing {
    let prev = bat flake.nix
    let lines = $prev | lines | enumerate

    let start = ($lines | find "BEGIN PINS").index.0 + 1
    let end = ($lines | find "END PINS").index.0 - 1

    let pins = open .tack/pins.toml
    let groups = $pins.groups? | default {}
    let toplevel = $pins.inputs | columns | where $it not-in ($groups | columns)
    let grouped = $groups | columns | each {|group| $pins.inputs | get $group -o | columns } | flatten

    let inputs = $toplevel ++ $grouped
    | each {|input| if ($input | str contains '.') {$"\"($input)\""} else {$input}}
    | sort
    | each {|input| $"    ($input).follows = \"override\";"}

    let lines = if $start < $end {
        $lines.item | drop nth $start..$end
    } else {
        $lines.item
    }

    [
        ...($lines | take $start)
        ...$inputs
        ...($lines | skip $start)
    ] | str join "\n" | save -f flake.nix

    $prev | delta - flake.nix --hunk-header-style omit --file-style omit --keep-plus-minus-markers --diff-args=-U0
}
