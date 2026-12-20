#!/bin/sh
# Run from the repository root. Optionally pass an installed skill directory.
set -eu
skill=plugin/skills/uikit-expert
legacy=uikit-expert

if [ ! -L "$legacy" ] || [ "$(readlink "$legacy")" != "$skill" ]; then
    echo "Expected $legacy to link to $skill" >&2
    exit 1
fi

test -f "$legacy/SKILL.md"
guides=$(grep -Eo 'references/[a-z0-9-]+[.]md' "$legacy/SKILL.md" | sort -u)
test -n "$guides"
for guide in $guides; do
    if [ ! -f "$legacy/$guide" ]; then
        echo "Missing guide: $guide" >&2
        exit 1
    fi
done
if [ "$#" -gt 0 ]; then
    cmp "$skill/SKILL.md" "$1/SKILL.md"
    diff -r "$skill/references" "$1/references"
fi
