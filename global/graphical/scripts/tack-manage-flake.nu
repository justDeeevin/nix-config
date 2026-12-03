export def "tack manage-flake" []: nothing -> nothing {
    let prev = bat flake.nix
    let lines = $prev | lines | enumerate

    let start = ($lines | find "BEGIN PINS" | get index.0) + 1
    let end = ($lines | find "END PINS" | get index.0) - 1

    let prev_inputs = $lines | slice $start..$end | get item | sort
    let inputs = open .tack/pins.toml
    | get inputs
    | columns
    | sort
    | each {|input| $"    ($input).follows = \"override\";"}

    let lines = $lines | drop nth $start..$end | get item

    [
        ...($lines | take $start)
        ...$inputs
        ...($lines | skip $start)
    ] | str join "\n" | save -f flake.nix

    $prev | delta - flake.nix --hunk-header-style omit --file-style omit --keep-plus-minus-markers --diff-args=-U0
}
