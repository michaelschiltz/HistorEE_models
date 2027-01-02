#!/usr/bin/env python3
"""Enforce aligned Markdown tables in this repository's prose.

A table's rows are padded to equal column widths, so the table is legible in the
raw file and not only after rendering. Needs Python 3 and markdown-it-py.

    python3 scripts/check_tables.py [PATH ...]        # report, exit 1 on any
    python3 scripts/check_tables.py --fix [PATH ...]  # align in place

Taken on 2027-01-02 from HistorEE_codebooks (scripts/check_tables.py, logbook 3
there). Only this text, the lists EXCLUDE, OPEN and GENERATED, and the folder
that --new-record accepts differ. Change the logic there first, then copy it here.

Only whitespace between the pipes, and the dashes of the delimiter row, are ever
changed. A table keeps the indent of its header row, so a table inside a list
item stays there. The rewrite is verified by rendering the whole file before and
after and asserting that the two are identical; a table whose rewrite would
change the rendering is left alone and reported as an error, never written.

Lines that look like a table inside code or an HTML block are not a table to the
parser and are left alone.

SEALED FILES ARE ALIGNED ONCE, BEFORE THEIR FIRST COMMIT, AND NEVER AFTER.
Everything in `predictions/` is excluded, from discovery and from explicit paths
alike, except the files in OPEN: the method and the scoring files, which are
open to later amendment or erratum. The one way in is

    python3 scripts/check_tables.py --fix --new-record predictions/FILE.md ...

which opens only the files named, and refuses any that Git already tracks. It
reads `.git/index` directly rather than running `git`, so it leaves no lock
files.
"""
from __future__ import annotations

import argparse
import fnmatch
import re
import struct
import sys
import unicodedata
from pathlib import Path

from markdown_it import MarkdownIt

REPO = Path(__file__).resolve().parent.parent

# Predictions, amendments, trial rules and trial reports stay as they were
# committed: the research-ledger anchors them, and a sealed file is not edited.
EXCLUDE = ["predictions/*"]

# Exceptions to EXCLUDE: open to later amendment or erratum, so checked.
OPEN = ["predictions/METHOD-*.md", "predictions/*-SCORED.md"]

# No Markdown file here is written by a script.
GENERATED: list[str] = []

_MD = MarkdownIt("commonmark").enable("table")


def _match(rel: str, pats: list[str]) -> bool:
    return any(fnmatch.fnmatch(rel, p) for p in pats)


def _excluded(rel: str) -> bool:
    return _match(rel, EXCLUDE) and not _match(rel, OPEN)


def width(text: str) -> int:
    """Display width in a monospace font: East-Asian wide/fullwidth count two."""
    return sum(2 if unicodedata.east_asian_width(c) in ("W", "F") else 1 for c in text)


def pad(text: str, w: int, align: str) -> str:
    slack = w - width(text)
    if slack <= 0:
        return text
    if align == "r":
        return " " * slack + text
    if align == "c":
        left = slack // 2
        return " " * left + text + " " * (slack - left)
    return text + " " * slack


def split_row(line: str) -> list[str]:
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    # An escaped \| belongs to its cell (GFM, inside code spans too).
    return [c.strip() for c in re.split(r"(?<!\\)\|", s)]


def is_delimiter(line: str) -> bool:
    s = line.strip()
    return (s.startswith("|") and s.replace("|", "").strip() != ""
            and set(s.replace("|", "").strip()) <= set("-: "))


def find_tables(lines: list[str]) -> list[tuple[int, int]]:
    """Return (start, end) line indices of each table block, end exclusive."""
    verbatim = set()
    for t in _MD.parse("\n".join(lines)):
        if t.type in ("fence", "code_block", "html_block") and t.map:
            verbatim.update(range(*t.map))
    out, i = [], 0
    while i < len(lines):
        if (i not in verbatim and lines[i].lstrip().startswith("|") and i + 1 < len(lines)
                and is_delimiter(lines[i + 1])):
            j = i
            while j < len(lines) and lines[j].lstrip().startswith("|"):
                j += 1
            out.append((i, j))
            i = j
        else:
            i += 1
    return out


def aligns_of(delim: str) -> list[str]:
    out = []
    for c in split_row(delim):
        left, right = c.startswith(":"), c.endswith(":")
        # "L" is an explicit left (:---), kept because it renders differently.
        out.append("c" if left and right else "r" if right else "L" if left else "l")
    return out


def render(block: list[str]) -> list[str]:
    header, delim, body = block[0], block[1], block[2:]
    # The indent places a table inside a list item; dropping it moves the table out.
    indent = header[:len(header) - len(header.lstrip())]
    aligns = aligns_of(delim)
    rows = [split_row(header)] + [split_row(r) for r in body]
    ncol = len(aligns)
    # A row with the wrong cell count is left exactly as it is: reflowing it
    # would invent or drop a cell, and that is a content change.
    if any(len(r) != ncol for r in rows):
        return block

    widths = [max(width(r[i]) for r in rows) for i in range(ncol)]

    def sep(w: int, a: str) -> str:
        if a == "r":
            return "-" * (w + 1) + ":"
        if a == "c":
            return ":" + "-" * w + ":"
        if a == "L":
            return ":" + "-" * (w + 1)
        return "-" * (w + 2)

    out = ["| " + " | ".join(pad(c, w, a) for c, w, a in zip(rows[0], widths, aligns)) + " |",
           "|" + "|".join(sep(w, a) for w, a in zip(widths, aligns)) + "|"]
    for r in rows[1:]:
        out.append("| " + " | ".join(pad(c, w, a) for c, w, a in zip(r, widths, aligns)) + " |")
    return [indent + line for line in out]


def process(path: Path, fix: bool, generated: bool) -> tuple[int, int]:
    """Return (ragged tables, tables whose rewrite was refused)."""
    original = path.read_text(encoding="utf-8")
    lines = original.split("\n")
    ragged = refused = 0
    rendered = None
    for start, end in reversed(find_tables(lines)):
        block = lines[start:end]
        ncol = len(aligns_of(block[1]))
        if any(len(split_row(r)) != ncol for r in block[:1] + block[2:]):
            # render() leaves such a table as it is, which used to count as
            # aligned: a table could look ragged and pass. Report it instead.
            print(f"{path}:{start + 1}: REFUSED — a row's cell count differs "
                  f"from the delimiter's ({ncol}); an unescaped | inside code "
                  f"splits a cell. Fix by hand", file=sys.stderr)
            refused += 1
            continue
        new = render(block)
        if new == block:
            continue
        # Guard: the whole file must render as before. Comparing the table's
        # cells alone cannot see a table that has left its list item.
        if rendered is None:
            rendered = _MD.render(original)
        if _MD.render("\n".join(lines[:start] + new + lines[end:])) != rendered:
            print(f"{path}:{start + 1}: REFUSED — rewrite would change how the "
                  f"file renders; left untouched", file=sys.stderr)
            refused += 1
            continue
        ragged += 1
        if fix and not generated:
            lines[start:end] = new
    if fix and not generated and ragged:
        path.write_text("\n".join(lines), encoding="utf-8")
    return ragged, refused


def tracked_paths() -> set[str] | None:
    """Paths in the Git index, read from `.git/index` without running `git`.

    Handles index versions 2 and 3 (this repository is at 2). Returns None for
    anything it cannot read with certainty -- no index, version 4, a bad
    signature -- and the caller then refuses every --new-record file, since a
    record wrongly taken for untracked would be rewritten.
    """
    idx = REPO / ".git" / "index"
    try:
        data = idx.read_bytes()
    except OSError:
        return None
    if len(data) < 12 or data[:4] != b"DIRC":
        return None
    version, count = struct.unpack(">II", data[4:12])
    if version not in (2, 3):
        return None
    out, pos = set(), 12
    try:
        for _ in range(count):
            flags = struct.unpack(">H", data[pos + 60:pos + 62])[0]
            head = 62
            if version == 3 and flags & 0x4000:
                head += 2
            end = data.index(b"\0", pos + head)
            out.add(data[pos + head:end].decode("utf-8"))
            length = end - pos + 1
            pos += (length + 7) // 8 * 8
    except (struct.error, ValueError, UnicodeDecodeError):
        return None
    return out


def new_record_targets(paths: list[Path]) -> list[Path] | None:
    """Validate --new-record paths; print every refusal, return None if any."""
    tracked = tracked_paths()
    ok, bad = [], False
    for p in paths:
        p = p.resolve()
        rel = p.relative_to(REPO).as_posix() if REPO in p.parents else str(p)
        if not rel.startswith("predictions/") or not rel.endswith(".md"):
            print(f"{rel}: REFUSED — --new-record takes Markdown files under "
                  f"predictions/ only", file=sys.stderr)
            bad = True
        elif not p.exists():
            print(f"{rel}: REFUSED — does not exist", file=sys.stderr)
            bad = True
        elif tracked is None:
            print(f"{rel}: REFUSED — cannot read .git/index, so cannot show "
                  f"the file is uncommitted", file=sys.stderr)
            bad = True
        elif rel in tracked:
            print(f"{rel}: REFUSED — already tracked; a sealed file is "
                  f"never re-aligned", file=sys.stderr)
            bad = True
        else:
            ok.append(p)
    return None if bad else ok


def discover() -> list[Path]:
    out = []
    for p in sorted(REPO.rglob("*.md")):
        rel = p.relative_to(REPO).as_posix()
        if rel.startswith((".git/", "proposed-of/", "proposed/")):
            continue
        if _excluded(rel):
            continue
        out.append(p)
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("paths", nargs="*", type=Path)
    ap.add_argument("--fix", action="store_true", help="align tables in place")
    ap.add_argument("--new-record", action="store_true",
                    help="open only the predictions/ files named, and only if Git "
                         "does not track them yet")
    args = ap.parse_args()

    if args.new_record:
        if not args.paths:
            ap.error("--new-record needs the predictions/ files named explicitly")
        targets = new_record_targets(args.paths)
        if targets is None:
            return 1
    elif args.paths:
        # An explicit path is held to the same exclusions as discovery, so a
        # sealed file cannot be reformatted by naming it.
        targets = []
        for p in args.paths:
            rp = p.resolve()
            rel = rp.relative_to(REPO).as_posix() if REPO in rp.parents else rp.name
            if _excluded(rel):
                print(f"{rel}: skipped — excluded (sealed); for a predictions/ "
                      f"file not yet committed use --new-record",
                      file=sys.stderr)
                continue
            targets.append(p)
    else:
        targets = discover()
    ragged = refused = checked = gen_ragged = 0
    for path in targets:
        path = path.resolve()
        if not path.exists():
            print(f"warning: {path} does not exist", file=sys.stderr)
            continue
        rel = path.relative_to(REPO).as_posix() if REPO in path.parents else path.name
        generated = _match(rel, GENERATED)
        checked += 1
        r, x = process(path, args.fix, generated)
        refused += x
        if generated and r:
            gen_ragged += r
            print(f"{rel}: {r} ragged table(s) — GENERATED FILE, fix "
                  f"md_table in its build script, not the file", file=sys.stderr)
        elif r:
            ragged += r
            if not args.fix:
                print(f"{rel}: {r} ragged table(s)", file=sys.stderr)

    if refused:
        print(f"\n{refused} table(s) refused: a malformed row, or a rewrite "
              f"that would have changed the rendering. Fix those by hand.",
              file=sys.stderr)
        return 1
    if args.fix:
        print(f"aligned {ragged} table(s) in {checked} file(s).")
        return 1 if gen_ragged else 0
    if ragged or gen_ragged:
        print(f"\n{ragged + gen_ragged} ragged table(s). Run: "
              f"python scripts/check_tables.py --fix", file=sys.stderr)
        return 1
    print(f"{checked} file(s) OK — all Markdown tables aligned.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
