#!/usr/bin/env python3
"""Turn the Drive connector's markdown-escaped text back into plain SQL.

The connector returns Google Doc contents as markdown, so every character
markdown treats as syntax arrives backslash-escaped: `\\[SeqNumber\\]`,
`a \\> b`, `/\\* ... \\*/`, `Primary\\_ID`, `\\#tmp`. Reconstructing that by
hand is slow and, worse, unverifiable. This does it deterministically so the
result can be diffed against the source if anyone doubts it.

Only backslash escapes are removed. No reformatting of the SQL itself beyond
dropping the connector's whitespace-only padding lines and trailing
hard-break spaces, both of which markdown added and the Doc does not contain.
"""
import re
import sys

# Markdown escapes a fixed set of punctuation. A backslash before any of these
# was added by the renderer; a backslash before anything else was in the Doc.
ESCAPABLE = r"\\\\`*_{}\[\]()#+\-.!<>|~"
UNESCAPE = re.compile(r"\\([" + ESCAPABLE + r"])")


def unescape(text: str) -> str:
    out = []
    for line in text.split("\n"):
        line = UNESCAPE.sub(r"\1", line)
        line = line.rstrip()          # markdown hard-break double space
        out.append(line)
    # The connector pads every paragraph with whitespace-only lines.
    collapsed = re.sub(r"\n{2,}", "\n\n", "\n".join(out))
    return collapsed.strip() + "\n"


if __name__ == "__main__":
    src = sys.stdin.read() if len(sys.argv) < 2 else open(sys.argv[1], encoding="utf-8").read()
    sys.stdout.write(unescape(src))
