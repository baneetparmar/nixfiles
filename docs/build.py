"""Build a clean Material site from public option metadata and curated guides."""
import argparse
import json
import re
import subprocess
import sys
from html import escape
from pathlib import Path
from shutil import copyfile, rmtree
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
# A Nix build copies this script and its support files separately.
if (HERE / "generator").is_dir():
    sys.path.insert(0, str(HERE / "generator"))
import reference

OS = {"linux": "Linux", "darwin": "macOS"}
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


def card(row):
    name, scope, systems = row["name"], row["scope"], row["systems"]
    if not re.fullmatch(r"[A-Za-z_][\w-]*(?:\.[A-Za-z_][\w-]*)+", name):
        raise ValueError(f"Unsupported option name {name!r}")
    anchor = row["anchor"]
    sources = []
    for src in row["sources"]:
        if not re.fullmatch(r"modules/[\w/-]+/default\.nix", src):
            raise ValueError(f"Non-module path in {name}")
        sources.append(reference.link(src))
    if not sources:
        raise ValueError(f"No source for {name}")
    value = row.get("example")
    if row["type"] == "boolean":
        value = "false" if row["default"] == "true" else "true"
    sample = ""
    if value is not None:
        code = escape(f"{name} = {value};")
        sample = (f'<div class="sample"><code>{code}</code>'
                  '<button type="button" hidden>Copy</button></div>')
    default = escape(row["default"] or "Withheld")
    note = "".join(f'<p class="source-note">{escape(body)}</p>' for body in row["notes"])
    return f'''<details class="record" data-layer="{scope}" data-os="{' '.join(systems)}">
<summary><h2 id="{anchor}">{name}</h2><span class="badge">{row["platform"]}</span></summary>
<div class="record-body">
<p>{escape(row["description"])}</p>{note}
<div class="facts"><span>Scope <b>{SCOPES[scope]}</b></span><span>Type <b>{escape(row['type'])}</b></span><span>Default <code>{default}</code></span></div>
{sample}
<div class="source">{' · '.join(sources)} <a href="#{anchor}" aria-label="Link to {name}">#</a></div>
</div>
</details>'''


def generate(src, rows, source):
    panels = []
    for scope, title in SCOPES.items():
        entries = [card(row) for row in rows if row["scope"] == scope]
        panels.append(f'<div class="group" data-group="{scope}"><h3>{title}</h3>\n'
                      + "\n".join(entries) + "\n</div>")
    substitutions = {
        "HELPERS": reference.helpers(source["helpers"]),
        "NOTES": reference.notes(source["notes"]),
        "ARCHITECTURE": reference.architecture(source["hosts"], rows),
        "OPTIONS": "\n".join(panels),
        "COUNT": str(len(rows)),
        "LINUX_COUNT": str(sum("linux" in row["systems"] for row in rows)),
        "MAC_COUNT": str(sum("darwin" in row["systems"] for row in rows)),
    }
    for page in src.glob("*.md"):
        text = page.read_text(encoding="utf-8")
        for key, value in substitutions.items():
            text = text.replace("@@" + key + "@@", value)
        page.write_text(text, encoding="utf-8")


def finish_site(out, rows):
    # The Material crawler groups <details> bodies under the parent section.
    # Index each option once so a description search opens the correct card.
    search = out / "search/search_index.json"
    index = json.loads(search.read_text(encoding="utf-8"))
    index["docs"] = [
        entry for entry in index["docs"] if not entry["location"].startswith("options.html#")
    ]
    for row in rows:
        context = SCOPES[row["scope"]] + " · " + row["platform"]
        index["docs"].append({
            "location": "options.html#" + row["anchor"],
            "title": row["name"],
            "text": context + " · " + escape(" ".join([row["description"], *row["notes"]]), quote=False),
        })
    search.write_text(json.dumps(index, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")

    # English search is included in the worker. Extra dictionaries and
    # development source maps take up most of the static archive.
    assets = out / "assets"
    languages = assets / "javascripts/lunr"
    if index["config"]["lang"] == ["en"] and languages.is_dir():
        rmtree(languages)
    for source_map in assets.rglob("*.map"):
        source_map.unlink()
    # With no fixed site URL the sitemap is empty and the generated error
    # page assumes the domain root. Let the static host handle missing pages.
    for name in ("404.html", "sitemap.xml", "sitemap.xml.gz"):
        (out / name).unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("metadata", type=Path)
    parser.add_argument("public", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--source", type=Path, default=HERE / "src")
    parser.add_argument("--config", type=Path, default=HERE / "mkdocs.yml")
    args = parser.parse_args()
    out = args.output.resolve()
    if out.exists():
        parser.error("Use a fresh output path so an existing directory is never cleaned.")
    data = json.loads(args.metadata.read_text(encoding="utf-8"))
    with TemporaryDirectory() as temp:
        root = Path(temp)
        src = root / "src"
        src.mkdir()
        copyfile(args.config, root / "mkdocs.yml")
        for path in args.source.iterdir():
            if path.is_symlink() or not path.is_file():
                raise ValueError(f"Expected a regular guide file: {path.name}")
            if path.suffix == ".md" or path.name in {"guide.css", "options.js", "layers.svg", "NOTICE.txt"}:
                copyfile(path, src / path.name)
        rows = list(records(data))
        public = json.loads(args.public.read_text(encoding="utf-8"))
        for row in rows:
            row["notes"] = [public["notes"][path] for path in row["sources"] if path in public["notes"]]
        generate(src, rows, public)
        subprocess.run([sys.executable, "-m", "mkdocs", "build", "--strict", "--site-dir", str(out)],
                       cwd=root, check=True)
        finish_site(out, rows)


if __name__ == "__main__":
    main()
