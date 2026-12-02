export def "jj swap" [left: string, right: string]: nothing -> nothing {
    let labels = [
        {
            text: "left"
            span: (metadata $left).span
        }
        {
            text: "right"
            span: (metadata $right).span
        }
    ]

    let left = jj log -r $left --no-graph -T 'change_id'
    let right = jj log -r $right --no-graph -T 'change_id'

    if $left == $right {
        error make {msg: "Left and right changes are identical", labels: $labels}
    }

    if (jj log --no-graph -r $"($right) & ($left)::" | is-empty) {
        error make {msg: "Right change is not a child of left change", labels: $labels}
    }

    jj rebase -s $right -d $"($left)-"
    jj rebase -s $"($right)+" -d $left
    jj rebase -s $left -d $right
}
