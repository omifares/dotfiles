#!/usr/bin/env bash
code=$(driftwm msg --json state 2>/dev/null | python3 -c 'import sys,json; print(json.load(sys.stdin)["Ok"]["State"]["layout_short"])' 2>/dev/null) || code="?"
printf '%s\n' "${code^^}"
