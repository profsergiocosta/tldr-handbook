#!/usr/bin/env python3
"""Build the .zip downloads of the example files (sprites, songs and code).

The zips are not kept in the repository. They are made from the pages
every time the book is built, so they can never fall behind the files the
chapters link to.

How it works:

* A page asks for a zip by linking to it, for example
  `[Download ...](../downloads/drawing-the-bedroom.zip)`.
* That zip gets every real-size example file the same page links to under
  `../images/` or `../audio/` (the enlarged pictures under `preview/` are
  left out), inside a folder with the zip's name.
* A page with multiple zips must mark each group using
  `<!-- example-zip: zip-name -->`; subsequent asset links belong to that
  group until the next marker. Each linked zip needs its own group.
* A code snapshot uses `<!-- code-zip: zip-name -->` and
  `<!-- end-code-zip -->` around the table of GML links under `../examples/`.
  Code bundles are independent of the artwork ZIP on the same page.
* `all-example-files.zip` is special: it gets every example file of the
  book, one folder per zip (or per page, for a page with no zip of its own).

MkDocs runs this file as a hook (see `hooks:` in mkdocs.yml), so
`mkdocs build`, `mkdocs serve` and `mkdocs gh-deploy` all include the zips
and check the links to them. It can also run on its own:

    python3 tools/example_downloads.py --list          # what goes in each zip
    python3 tools/example_downloads.py --out dist/     # write the zips there

The zips are reproducible: the same files always give the same bytes.
"""
import argparse
import os
import re
import sys
import struct
import tempfile
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
DOCS = os.path.normpath(os.path.join(HERE, "..", "docs"))

ALL = "all-example-files"
ZIP_LINK = re.compile(r"\]\((?:\.\./)*downloads/([a-z0-9-]+)\.zip\)")
ASSET_LINK = re.compile(r"\]\(((?:\.\./)+(?:images|audio)/[^)\s]+)\)")
GROUP = re.compile(r"<!--\s*example-zip:\s*([a-z0-9-]+)\s*-->")
CODE_GROUP = re.compile(r"<!--\s*code-zip:\s*([a-z0-9-]+)\s*-->(.*?)<!--\s*end-code-zip\s*-->", re.S)
CODE_LINK = re.compile(r"\]\(((?:\.\./)+examples/[^)\s]+\.gml)\)")
FIXED_TIME = (1980, 1, 1, 0, 0, 0)


def plan(docs=DOCS):
    """Return {zip name: [(path on disk, name inside the zip), ...]}."""
    zips = {}
    loose = {}   # pages with example files but no zip of their own
    wanted_all = False
    for root, _, names in os.walk(docs):
        for name in sorted(names):
            if not name.endswith(".md"):
                continue
            page = os.path.join(root, name)
            with open(page, encoding="utf-8") as f:
                text = f.read()
            wanted = set(ZIP_LINK.findall(text))
            if ALL in wanted:
                wanted_all = True
                wanted.discard(ALL)
            # Code archives use explicit groups so that adding an example
            # link cannot accidentally alter an existing artwork bundle.
            rel = os.path.relpath(page, docs)
            for zname, section in CODE_GROUP.findall(text):
                if zname not in wanted or zname in zips:
                    raise SystemExit(f"{rel}: invalid code-zip group {zname}")
                paths = []
                for link in CODE_LINK.findall(section):
                    path = os.path.normpath(os.path.join(root, link))
                    if not os.path.isfile(path):
                        raise SystemExit(f"{rel}: {os.path.relpath(path, docs)} does not exist")
                    if path not in paths:
                        paths.append(path)
                if not paths:
                    raise SystemExit(f"{rel}: empty code-zip group {zname}")
                zips[zname] = [(p, f"{zname}/{os.path.basename(p)}") for p in paths]
                wanted.remove(zname)
            assets = []
            for link in ASSET_LINK.findall(text):
                if "/preview/" in link:
                    continue
                path = os.path.normpath(os.path.join(root, link))
                if path not in assets:
                    assets.append(path)
            rel = os.path.relpath(page, docs)
            for path in assets:
                if not os.path.isfile(path):
                    raise SystemExit(f"{rel}: {os.path.relpath(path, docs)} does not exist")
            if not wanted:
                if assets:
                    loose[os.path.splitext(name)[0]] = assets
                continue
            if not assets:
                raise SystemExit(f"{rel} links to a zip but to no example file")
            groups = {zname: assets for zname in wanted}
            if len(wanted) > 1:
                # Split only explicitly grouped multi-download chapters.
                # Single-download chapters keep their original behavior.
                chunks = GROUP.split(text)
                if len(chunks) == 1 or any("/preview/" not in link
                        for link in ASSET_LINK.findall(chunks[0])):
                    raise SystemExit(f"{rel}: mark every asset group with example-zip")
                groups = {}
                for zname, section in zip(chunks[1::2], chunks[2::2]):
                    if zname in groups or zname not in wanted:
                        raise SystemExit(f"{rel}: invalid example-zip group {zname}")
                    paths = []
                    for link in ASSET_LINK.findall(section):
                        if "/preview/" not in link:
                            path = os.path.normpath(os.path.join(root, link))
                            if path not in paths:
                                paths.append(path)
                    if not paths:
                        raise SystemExit(f"{rel}: empty example-zip group {zname}")
                    groups[zname] = paths
                if set(groups) != wanted:
                    raise SystemExit(f"{rel}: every linked zip must have a group")
            for zname, paths in groups.items():
                if zname in zips:
                    raise SystemExit(f"{zname}.zip is linked from two pages")
                zips[zname] = [(p, f"{zname}/{os.path.basename(p)}") for p in paths]
    if wanted_all:
        folders = {z: [p for p, _ in e] for z, e in zips.items()}
        for stem, assets in loose.items():
            if stem in folders:
                raise SystemExit(f"{stem}.md has the same name as a zip")
            folders[stem] = assets
        zips[ALL] = [(p, f"{ALL}/{folder}/{os.path.basename(p)}")
                     for folder in sorted(folders) for p in folders[folder]]
    for entries in zips.values():
        validate_entries(entries)
    return zips


def validate_entries(entries):
    """Reject ambiguous archive names and malformed horizontal PNG strips."""
    seen = set()
    for path, inner in entries:
        if inner.casefold() in seen:
            raise SystemExit(f"Duplicate archive path: {inner}")
        seen.add(inner.casefold())
        match = re.search(r"_strip(\d+)\.png$", path, re.I)
        if path.lower().endswith(".png"):
            with open(path, "rb") as f:
                header = f.read(24)
            if len(header) != 24 or header[:8] != b"\x89PNG\r\n\x1a\n" or header[12:16] != b"IHDR":
                raise SystemExit(f"Invalid PNG header: {path}")
            width, height = struct.unpack(">II", header[16:24])
            frames = int(match.group(1)) if match else 1
            if frames < 1 or width < 1 or height < 1 or width % frames:
                raise SystemExit(f"Invalid sprite strip: {path} ({width} x {height}, {frames} frames)")


def write_zip(target, entries):
    validate_entries(entries)
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        for path, inner in entries:
            info = zipfile.ZipInfo(inner, date_time=FIXED_TIME)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            with open(path, "rb") as f:
                z.writestr(info, f.read())


def write_all(out_dir, docs=DOCS):
    os.makedirs(out_dir, exist_ok=True)
    made = []
    for zname, entries in sorted(plan(docs).items()):
        target = os.path.join(out_dir, zname + ".zip")
        write_zip(target, entries)
        made.append(target)
    return made


# ---- MkDocs hook --------------------------------------------------------

_tmp = None


def on_files(files, config):
    """Add the zips to the site as if they were files under docs/downloads/."""
    from mkdocs.structure.files import File

    global _tmp
    _tmp = tempfile.TemporaryDirectory(prefix="tldr-downloads-")
    out = os.path.join(_tmp.name, "downloads")
    for target in write_all(out, config["docs_dir"]):
        files.append(File(
            "downloads/" + os.path.basename(target),
            src_dir=_tmp.name,
            dest_dir=config["site_dir"],
            use_directory_urls=config["use_directory_urls"],
        ))
    return files


# ---- Command line -------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", help="folder to write the zips to")
    parser.add_argument("--list", action="store_true", help="print what goes in each zip")
    args = parser.parse_args()
    zips = plan()
    if args.list or not args.out:
        for zname, entries in sorted(zips.items()):
            print(f"{zname}.zip")
            for path, inner in entries:
                print(f"    {inner}  ({os.path.getsize(path) // 1024 or 1} KB)")
    if args.out:
        for target in write_all(args.out):
            print(f"wrote {target} ({os.path.getsize(target) // 1024 or 1} KB)")


if __name__ == "__main__":
    sys.exit(main())
