#!/usr/bin/env python3
import argparse
import json
import re
import sys
from pathlib import Path


STRINGS_AND_COMMENTS = re.compile(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*[\s\S]*?\*/')
STRINGS_AND_TRAILING_COMMAS = re.compile(r'"(?:\\.|[^"\\])*"|,(?=\s*[}\]])')
DISK = {
    "paths": ["/"],
    "format": "󰋊 {percentage_used}%",
    "tooltip-format": "{free} free on {path}",
}


def parse_config(source):
    source = STRINGS_AND_COMMENTS.sub(
        lambda match: match[0] if match[0].startswith('"') else " ",
        source,
    )
    source = STRINGS_AND_TRAILING_COMMAS.sub(
        lambda match: match[0] if match[0].startswith('"') else "",
        source,
    )
    return json.loads(source)


def module_lists(bar):
    for key, value in bar.items():
        if key in {"modules-left", "modules-center", "modules-right"}:
            if isinstance(value, list):
                yield value
        elif key.startswith("group/") and isinstance(value, dict):
            members = value.get("modules")
            if isinstance(members, list):
                yield members


def module_name(module):
    return module.split("#", 1)[0] if isinstance(module, str) else None


def desktop_layout(bar, hidden):
    lists = list(module_lists(bar))
    has_disk = any(module_name(item) == "disk" for modules in lists for item in modules)

    for modules in lists:
        visible = []
        for item in modules:
            name = module_name(item)
            if name == "battery" and name in hidden and not has_disk:
                visible.append("disk")
                bar.setdefault("disk", DISK)
                has_disk = True
            elif name not in hidden:
                visible.append(item)
        modules[:] = visible

    for key, value in bar.items():
        if key.startswith("group/") and isinstance(value, dict):
            drawer = value.get("drawer")
            if isinstance(drawer, dict) and module_name(drawer.get("leader")) in hidden:
                drawer.pop("leader")


def main():
    parser = argparse.ArgumentParser(description="Apply hardware capabilities to a Waybar config.")
    parser.add_argument("config", type=Path)
    parser.add_argument("--hide", action="append", default=[])
    args = parser.parse_args()

    try:
        config = parse_config(args.config.read_text(encoding="utf-8"))
        bars = config if isinstance(config, list) else [config]
        for bar in bars:
            if not isinstance(bar, dict):
                raise ValueError("expected a Waybar object or an array of bar objects")
            desktop_layout(bar, set(args.hide))
        json.dump(config, sys.stdout, ensure_ascii=False, indent=2)
        print()
    except (OSError, ValueError) as error:
        parser.exit(1, f"Waybar profile: {error}\n")


if __name__ == "__main__":
    main()
