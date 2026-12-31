"""Render public source comments and the same feature edges used by Nix."""
from html import escape
from itertools import groupby
from pathlib import PurePosixPath
from textwrap import dedent
from urllib.parse import quote

BLOB = "https://github.com/baneetparmar/nixfiles/blob/dev/"


def link(path, line=None):
    if PurePosixPath(path).is_absolute() or ".." in PurePosixPath(path).parts or not path.endswith(".nix"):
        raise ValueError(f"Invalid source path {path}")
    suffix = f"#L{int(line)}" if line else ""
    return f'<a href="{BLOB}{quote(path)}{suffix}">{escape(path)}{suffix}</a>'


def helpers(items):
    """Only the adjacent docblock of an exported helper reaches this page."""
    pages = []
    for name, entry in sorted(items.items(), key=lambda item: (item[1]["file"], item[1]["line"])):
        first, _, rest = entry["text"].partition("\n")
        body = first + "\n" + dedent(rest)
        # Retain Nix code fences while keeping angle brackets in prose literal.
        parts = body.split("```")
        if len(parts) % 2 == 0:
            raise ValueError(f"Unclosed code block for {name}")
        body = "```".join(part if i % 2 else escape(part, quote=False) for i, part in enumerate(parts))
        pages.append(f'## `lib.custom.{name}`\n\n{body.strip()}\n\n'
                     f'<div class="source">{link(entry["file"], entry["line"])}</div>')
    return "\n\n".join(pages)


def notes(items):
    """Treat #| comments as plain text, even if they contain HTML."""
    groups = []
    for folder, entries in groupby(sorted(items.items()), key=lambda item: item[0].split("/")[0]):
        heading = folder if folder.endswith(".nix") else folder.capitalize()
        groups.append(f"## {heading}")
        for path, body in entries:
            groups.append(f'<div class="note"><div class="source">{link(path)}</div>'
                          f'<p>{escape(body)}</p></div>')
    return "\n\n".join(groups)


def architecture(hosts, rows):
    sections = []
    for host in sorted(hosts, key=lambda h: (h["os"] != "linux", h["hostname"])):
        # Shared declarations can have the same name but different OS definitions.
        index = {row["name"]: row for row in rows
                 if row["scope"] == "system" and host["os"] in row["systems"]}

        def branch(paths, ancestors=()):
            groups, leaves = [], []
            for path in paths:
                if path in ancestors:
                    raise ValueError("Feature cycle " + " -> ".join((*ancestors, path)))
                name = f"custom.{path}.enable"
                if name not in index or index[name]["type"] != "boolean":
                    raise ValueError(f'Unknown switch {name} for {host["hostname"]}')
                item = index[name]
                label = (f'<a href="options.html#{item["anchor"]}" '
                         f'title="{escape(item["description"])}">{escape(path)}</a>')
                if item.get("enables"):
                    children = branch(item["enables"], (*ancestors, path))
                    groups.append(f'<li class="branch">{label}{children}</li>')
                else:
                    leaves.append(label)
            if leaves:
                groups.append('<li class="leaves">' + "".join(leaves) + "</li>")
            return '<ul>' + "".join(groups) + '</ul>'

        title, system = host["hostname"], host["system"]
        tree = branch(host["features"]) if host["features"] else "<p>No preset selected.</p>"
        sections.append(f'## {title}\n\n<div class="arch-map">'
                        f'<div class="machine">{link(host["source"])}<strong>{escape(system)}</strong></div>'
                        f'{tree}</div>')
    return "\n\n".join(sections)
