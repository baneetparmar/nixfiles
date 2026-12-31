"""Check the generated site, internal links, option coverage and search index."""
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
            self.record = (attrs["data-layer"], attrs["data-os"].split())
        if tag == "h2" and self.record:
            self.records[attrs["id"]] = self.record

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
    markup = unescape((root / "options.html").read_text(encoding="utf-8"))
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
                expected[key].extend(notes[path] for path in row["sources"] if path in notes)

    search = json.loads((root / "search/search_index.json").read_text(encoding="utf-8"))
    entries = {item["location"]: item for item in search["docs"]}
    records = pages[root / "options.html"].records
    actual = Counter()
    for anchor, (scope, systems) in records.items():
        entry = entries["options.html#" + anchor]
        for os in systems:
            key = (scope, os, entry["title"])
            actual[key] += 1
            if any(text not in unescape(entry["text"]) for text in expected[key]):
                raise ValueError(f"Missing search description or source note for {key}")
    if not expected or actual != Counter(expected.keys()):
        raise ValueError("Option coverage differs from the Nix declarations")
    return len(records)


def check_source(root, pages, source):
    def markup(filename):
        return unescape((root / filename).read_text(encoding="utf-8"))

    helpers = markup("helpers.html")
    for name, entry in source["helpers"].items():
        location = f'{entry["file"]}#L{entry["line"]}'
        if f"lib.custom.{name}</code>" not in helpers or location not in helpers:
            raise ValueError(f"Missing helper or source link for {name}")

    notes = markup("notes.html")
    for path, body in source["notes"].items():
        if path not in notes or f"<p>{body}</p>" not in notes:
            raise ValueError(f"Missing source note for {path}")

    diagram = markup("architecture.html")
    links = pages[root / "architecture.html"].links
    records = pages[root / "options.html"].records
    for host in source["hosts"]:
        if host["source"] not in diagram:
            raise ValueError(f"Missing host {host['hostname']}")
        for feature in host["features"]:
            if not any(
                layer == "system" and host["os"] in systems
                and anchor.endswith(f"-custom.{feature}.enable")
                and ("a", f"options.html#{anchor}") in links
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
    print(f"Verified {len(pages)} pages, {count} option entries, "
          f"{len(source['helpers'])} helpers and {len(source['notes'])} notes")
