#!/usr/bin/env python3
import pathlib
import sys

def read_config(path):
    settings = {}
    for line in pathlib.Path(path).read_text().splitlines():
        if line.startswith("CONFIG_") and "=" in line:
            name, value = line.split("=", 1)
            settings[name] = value
        elif line.startswith("# CONFIG_") and line.endswith(" is not set"):
            settings[line[2:-11]] = "n"
    return settings

before, after = map(read_config, sys.argv[1:3])
for name in sorted(before.keys() | after.keys()):
    if before.get(name) != after.get(name):
        print(f"{name}: {before.get(name, '<absent>')} -> {after.get(name, '<absent>')}")
