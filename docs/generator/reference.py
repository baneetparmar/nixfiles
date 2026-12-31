"""Render public source comments and the same feature edges used by Nix."""
from html import escape
import re
from pathlib import PurePosixPath
from textwrap import dedent
from urllib.parse import quote

BLOB = "https://github.com/baneetparmar/nixfiles/blob/main/"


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


def annotate(rows, source):
    """Read the optional first public line of a module as package examples."""
    for row in rows:
        row.update(packages=[], notes=[], presets=set(), paths=set())
        for path in row['sources']:
            note = source['notes'].get(path, '')
            if note.startswith('Packages: '):
                # Package lists end at a vertical bar or at the end of the note.
                names, _, note = note[10:].partition(' | ')
                for name in names.split():
                    if not re.fullmatch(r'[a-zA-Z0-9_.+-]+', name):
                        raise ValueError(f'Invalid package example in {path}: {name}')
                    row['packages'].append(name)
            if note:
                row['notes'].append(note)
        row['targets'] = {host['system'] for host in source['hosts'] if host['os'] in row['systems']}


def architecture(hosts, rows):
    """Trace declared defaults. Never evaluate program settings or credentials."""
    buttons, trees = [], []
    for num, host in enumerate(sorted(hosts, key=lambda h: h['os'] != 'linux')):
        index = {r['name']: r for r in rows
                 if r['scope'] == 'system' and host['os'] in r['systems']}
        title = escape(host['hostname'])
        system = escape(host['system'])
        buttons.append(f'<button aria-pressed="{str(num == 0).lower()}" aria-controls="host-{num}">'
                       f'{system} <b> / {title}</b></button>')

        def node(path, parents=()):
            if path in parents:
                raise ValueError('Feature cycle ' + ' -> '.join((*parents, path)))
            key = f'custom.{path}.enable'
            if key not in index or index[key]['type'] != 'boolean':
                raise ValueError(f'Unknown switch {key} for {title}')
            row = index[key]
            chain = parents + (path,)
            for parent in chain:
                if parent.startswith(('archetypes.', 'suites.')):
                    row['presets'].add(parent)
                    row['paths'].add(host['system'] + '/' + parent)
            children = ''.join(node(p, chain) for p in row.get('enables', []))
            anchor = row['anchor']
            if row['packages']:
                children += '<li class="packages">' + ''.join(
                    f'<a href="#{anchor}" title="Package in {escape(path)}">{escape(p)}</a>'
                    for p in row['packages']) + '</li>'
            label = f'<a class="edge" href="#{anchor}">{escape(path)}</a>'
            if not children:
                return f'<li>{label}</li>'
            opened = ' open' if path.startswith('archetypes.') or path in (
                'suites.desktop', 'desktops.niri') or host['os'] == 'darwin' else ''
            return ('<li>'
                    f'<a class="jump" aria-label="Inspect {escape(path)}" href="#{anchor}">↗</a>'
                    f'<details{opened}><summary>{escape(path)}</summary><ul>{children}</ul></details></li>')

        nodes = ''.join(node(path) for path in host['features'])
        trees.append(f'<div class="tree" id="host-{num}"><strong>{title}</strong>'
                     f'<ul>{nodes}</ul><small>{link(host["source"])}</small></div>')
    return ('<div class="hostbar controls">' + ''.join(buttons) + '</div>'
            '<div class="workspace"><div class="forest"><div class="strip">Feature tree'
            '<button id="expand" class="controls">Expand all +</button></div>'
            + ''.join(trees) + '</div><aside id="trace" aria-live="polite"></aside></div>')
