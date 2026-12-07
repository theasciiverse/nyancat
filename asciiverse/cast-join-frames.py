#!/usr/bin/env python3
"""Joins the pieces of one frame in an asciicast v3: asciinema reads lavat's
frame in several chunks a few microseconds apart, and a re-encoder sampling
between two of them shows half a frame (a torn row). Output events that
follow the previous one within 5 ms are appended to it.
Usage: cast-join-frames.py in.cast out.cast"""
import json, sys

lines = open(sys.argv[1]).read().splitlines()
out, pending = [lines[0]], None
for line in lines[1:]:
    ev = json.loads(line)
    if pending and ev[1] == "o" and pending[1] == "o" and ev[0] < 0.005:
        pending[2] += ev[2]
        continue
    if pending:
        out.append(json.dumps(pending))
    pending = ev
if pending:
    out.append(json.dumps(pending))
open(sys.argv[2], "w").write("\n".join(out) + "\n")
