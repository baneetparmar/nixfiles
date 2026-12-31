"""Build a self-contained guide from public Nix metadata and Markdown."""
import argparse
import json
import re
import sys
from html import escape
from pathlib import Path

import markdown

HERE = Path(__file__).resolve().parent
# A Nix build copies this script and its support files separately.
if (HERE / "generator").is_dir():
    sys.path.insert(0, str(HERE / "generator"))
import reference

OS = {"linux": "NixOS", "darwin": "macOS"}
SCOPES = {"system": "System", "home": "Home Manager"}


def records(data):
    """Merge shared definitions, keeping OS variants and scopes separate."""
    for scope in SCOPES:
        combined = {}
        for os in OS:
            rows = data[scope][os]
            if not rows:
                raise ValueError(f"No declarations in {scope}/{os}")
            for row in rows:
                key = json.dumps(row, sort_keys=True)
                combined.setdefault(key, (row, []))[1].append(os)
        for row, systems in sorted(combined.values(), key=lambda pair: pair[0]["name"]):
            os_key = "both" if len(systems) == 2 else systems[0]
            yield {
                **row,
                "systems": systems,
                "scope": scope,
                "anchor": f"{scope}-{os_key}-{row['name']}",
                "platform": " + ".join(OS[os] for os in systems),
                "description": " ".join((row["description"] or "No description provided.").split()),
            }


def card(row, number):
    name = row['name']
    if not re.fullmatch(r'custom[.][A-Za-z0-9_.-]+', name):
        raise ValueError(name)
    example = row.get('example')
    if row['type'] == 'boolean':
        example = 'false' if row['default'] == 'true' else 'true'
    sample = f'<pre><code>{escape(name + " = " + example + ";")}</code></pre>' if example else ''
    packages = ' '.join(f'<mark>{escape(p)}</mark>' for p in row['packages'])
    if packages:
        packages = '<small>Package examples</small><p>' + packages + '</p>'
    notes = ''.join(f'<p>{escape(n)}</p>' for n in row['notes'])
    files = ' '.join(reference.link(f) for f in row['sources'])
    attrs = ' '.join(f'data-{k}="{escape(" ".join(sorted(row[k])))}"' for k in ('targets', 'paths'))
    return f"""<details class="record" id="{row['anchor']}" {attrs} data-scope="{row['scope']}">
<summary><small>{number:03}</small><b>{name}</b><small>{row['platform']}</small><small>{SCOPES[row['scope']]}</small></summary>
<div class="body"><p>{escape(row['description'])}</p>{notes}
<small>Type / {escape(row['type'])}　 Default / {escape(row['default'] or 'Withheld')}</small>
{sample}{packages}<div class="source">{files}</div></div></details>"""


def select(key, label, options):
    values = ''.join(f'<option value="{escape(k)}">{escape(v)}</option>' for k, v in options.items())
    return f'<label>{label}<select id="{key}"><option value="">All</option>{values}</select></label>'


def catalogue(rows):
    arches = sorted({t.rsplit('-', 1)[0] for r in rows for t in r['targets']})
    presets = sorted({p for r in rows for p in r['presets']})
    filters = (select('arch', 'CPU architecture', {a:a for a in arches})
               + select('system', 'System', {'linux':'NixOS', 'darwin':'macOS'})
               + select('scope', 'Scope', SCOPES)
               + select('preset', 'Preset', {p:p for p in presets}))
    cards = ''.join(card(row, i) for i, row in enumerate(rows, 1))
    return f"""<form id="filters" class="controls">
<label>Search<input type="search" id="query" placeholder="Name, package or note…" autocomplete="off"></label>
{filters}<button type="button">Reset ×</button></form>
<div class="strip"><span id="count" role="status">{len(rows)} options</span>
<div class="controls"><button id="list" aria-pressed="true">List</button>
<button id="grid" aria-pressed="false">Grid</button></div></div>
<div id="records">{cards}</div>"""


def render(text):
    return markdown.markdown(text, extensions=['fenced_code', 'tables'])


def build(src, data, source):
    rows = list(records(data))
    reference.annotate(rows, source)
    tree = reference.architecture(source['hosts'], rows)
    notes = ''.join(f'<details class="note"><summary>{escape(path)}</summary><p>{escape(body)}</p>'
                    f'{reference.link(path)}</details>' for path, body in source['notes'].items()
                    if not body.startswith('Packages: '))
    parts = dict(TREE=tree, OPTIONS=catalogue(rows), HELPERS=render(reference.helpers(source['helpers'])),
                 COUNT=str(len(rows)), HOSTS=f"{len(source['hosts']):02}", FUNCTIONS=str(len(source['helpers'])), NOTES=notes)
    for name in ('install', 'sops', 'layout'):
        parts[name.upper()] = render((src / f'{name}.md').read_text(encoding='utf-8'))
    for key, filename in [('CSS','guide.css'), ('JS','guide.js')]:
        parts[key] = (src / filename).read_text(encoding='utf-8')
    template = (src / 'page.html').read_text(encoding='utf-8')
    return re.sub(r'@@([A-Z]+)@@', lambda m: parts[m[1]], template)


# Keep existing bookmarks, including deep links to individual options.
ALIASES = {
    'architecture': 'architecture', 'modules': 'layout', 'notes': 'layout',
    'setup': 'install', 'linux': 'install', 'mac': 'install', 'niri': 'install',
    'recovery': 'install', 'shell': 'install', 'publish': 'layout',
    'options': 'modules', 'access': 'sops', 'helpers': 'helpers'
}

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ('metadata', 'public', 'output'):
        parser.add_argument(key, type=Path)
    parser.add_argument('--source', type=Path, default=HERE / 'src')
    args = parser.parse_args()
    page = build(args.source, json.loads(args.metadata.read_text()), json.loads(args.public.read_text()))
    args.output.mkdir()
    (args.output / 'index.html').write_text(page, encoding='utf-8')
    for old, section in ALIASES.items():
        target = f'index.html#{section}'
        (args.output / f'{old}.html').write_text(
            '<!doctype html><meta charset="utf-8"><title>Nixfiles</title>'
            f'<script>location.replace("index.html"+(/^#(home|system)-/.test(location.hash)?location.hash:"#{section}"))</script>'
            f'<meta http-equiv="refresh" content="0;url={target}"><a href="{target}">Open guide</a>',
            encoding='utf-8')
