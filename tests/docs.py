"""Check the generated site, internal links, option coverage and source annotations."""
import json
import re
import sys
from collections import Counter
from html import unescape
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.ids = set()
        self.links = set()
        self.records = {}
        self.record = None
        self.bodies = {}
        text = path.read_text(encoding="utf-8")
        if re.search(r"@@[A-Z_]+@@|/nix/store/", text):
            raise ValueError(f"Unexpanded variable or private path in {path.name}")
        self.feed(text)
        self.close()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if "id" in attrs:
            ident = attrs["id"]
            if ident in self.ids:
                raise ValueError(f"Duplicate id {ident}")
            self.ids.add(ident)
        for key in ("href", "src"):
            if key in attrs:
                self.links.add((tag, attrs[key]))
        if tag == "details" and "record" in attrs.get("class", "").split():
            self.record = attrs['id']
            systems = {t.rsplit('-', 1)[1] for t in attrs["data-targets"].split()}
            self.records[self.record] = (attrs["data-scope"], systems)
            self.bodies[self.record] = []

    def handle_data(self, text):
        if self.record:
            self.bodies[self.record].append(text)

    def handle_endtag(self, tag):
        if tag == "details":
            self.record = None


def check_site(root):
    pages = {}
    for path in root.rglob("*"):
        if path.is_symlink():
            raise ValueError(f"Unexpected symlink {path}")
        if path.is_dir():
            continue
        if path.suffix not in {".html", ".css", ".js", ".png", ".svg", ".json", ".txt"}:
            raise ValueError(f"Unexpected site file {path}")
        if path.suffix == ".html":
            pages[path] = Page(path)
    for path, page in pages.items():
        for tag, target in page.links:
            url = urlsplit(target)
            if tag == "a" and (url.scheme == "https" or target == "http://127.0.0.1:8000"):
                continue
            dest = (path.parent / unquote(url.path)).resolve() if url.path else path
            if url.scheme or url.netloc or not dest.is_relative_to(root) or not dest.is_file():
                raise ValueError(f"{path.name} has a broken link or external asset {target}")
            if url.fragment and unquote(url.fragment) not in pages[dest].ids:
                raise ValueError(f"{path.name} has a missing anchor {target}")
    return pages


def check_options(root, pages, metadata, notes):
    expected = {}
    markup = unescape((root / "index.html").read_text(encoding="utf-8"))
    for scope in ("system", "home"):
        for os in ("linux", "darwin"):
            for row in metadata[scope][os]:
                key = (scope, os, row["name"])
                if key in expected or not row["name"].startswith("custom."):
                    raise ValueError(f"Invalid declaration {key}")
                if row["default"] not in {None, "No default", "true", "false", "[ ]", "{ }", '"gdm"', '"sddm"'}:
                    raise ValueError(f"Unexpected public default for {key}")
                if "example" in row:
                    snippet = f"{row['name']} = {row['example']};"
                    if f"<code>{snippet}</code>" not in markup:
                        raise ValueError(f"Missing example for {key}")
                expected[key] = [" ".join((row["description"] or "").split())]
                for path in row['sources']:
                    note = notes.get(path, '')
                    if note.startswith('Packages: '):
                        names, _, note = note[10:].partition(' | ')
                        expected[key].extend(names.split())
                    if note:
                        expected[key].append(note)

    page = pages[root / "index.html"]
    records = page.records
    actual = Counter()
    for anchor, (scope, systems) in records.items():
        name = anchor.split("-", 2)[-1]
        body = " ".join(page.bodies[anchor])
        for os in systems:
            key = (scope, os, name)
            actual[key] += 1
            if any(text not in body for text in [name] + expected[key]):
                raise ValueError(f"Missing option or public metadata for {key}")
    if not expected or actual != Counter(expected.keys()):
        raise ValueError("Option coverage differs from the Nix declarations")
    return len(records)


def check_source(root, pages, source):
    page = pages[root / "index.html"]
    if not {"architecture", "install", "modules", "sops", "helpers", "arch", "system", "scope", "preset"} <= page.ids:
        raise ValueError("Missing a guide section or filter")
    markup = unescape((root / "index.html").read_text(encoding="utf-8"))
    for name, entry in source["helpers"].items():
        location = f'{entry["file"]}#L{entry["line"]}'
        if f"lib.custom.{name}</code>" not in markup or location not in markup:
            raise ValueError(f"Missing helper or source link for {name}")

    for path, body in source["notes"].items():
        if body.startswith("Packages: "):
            continue
        if path not in markup or f"<p>{body}</p>" not in markup:
            raise ValueError(f"Missing source note for {path}")

    links = page.links
    records = page.records
    for host in source["hosts"]:
        if host["source"] not in markup:
            raise ValueError(f"Missing host {host['hostname']}")
        for feature in host["features"]:
            if not any(
                layer == "system" and host["os"] in systems
                and anchor.endswith(f"-custom.{feature}.enable")
                and ("a", f"#{anchor}") in links
                for anchor, (layer, systems) in records.items()
            ):
                raise ValueError(f"Missing diagram link for {feature}")


def read_metadata(filename):
    raw = Path(filename).read_text(encoding="utf-8")
    if "/nix/store/" in raw:
        raise ValueError("Store path in metadata")
    return json.loads(raw)


if __name__ == "__main__":
    root = Path(sys.argv[1]).resolve()
    pages = check_site(root)
    source = read_metadata(sys.argv[3])
    check_source(root, pages, source)
    count = check_options(root, pages, read_metadata(sys.argv[2]), source["notes"])
    print(f"Verified 5 sections and {len(pages)-1} legacy links, {count} option entries, "
          f"{len(source['helpers'])} helpers and {len(source['notes'])} public headers")
