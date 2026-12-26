#!/usr/bin/env python3
"""Generate and check Swift package documentation."""

from __future__ import annotations

import argparse
import html
import json
import os
import re
import subprocess
import sys
import textwrap
import unicodedata
from collections import Counter
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Set, Tuple
from urllib.parse import quote, unquote, urlparse, urlsplit


_SNIPPET_MARKER = re.compile(r"^\s*<!--\s*snippet:\s*([A-Za-z0-9_.-]+)\s*-->\s*$")
_SOURCE_BEGIN = re.compile(r"^\s*//\s*docs:begin\s+([A-Za-z0-9_.-]+)\s*$")
_SOURCE_END = re.compile(r"^\s*//\s*docs:end\s+([A-Za-z0-9_.-]+)\s*$")
_ATX_HEADING = re.compile(r"^ {0,3}(#{1,6})(?:[ \t]+(.*)|[ \t]*)$")
_SETEXT_HEADING = re.compile(r"^ {0,3}(=+|-+)[ \t]*$")
_REFERENCE_DEF = re.compile(r"^\s{0,3}\[([^\]]+)\]:\s*(?:<([^>]+)>|(\S+))(?:\s+.+)?\s*$")
_REFERENCE_LINK = re.compile(r"(!?)\[((?:\\.|[^\]])+)\](?:\[([^\]]*)\])?(?!\s*\()")
_HTML_IMAGE = re.compile(r"<img\b[^>]*?\bsrc\s*=\s*(?:\"([^\"]+)\"|'([^']+)'|([^\s>]+))", re.I)
_HTML_LINK = re.compile(r"""<a\b[^>]*?\bhref\s*=\s*(?:"([^"]+)"|'([^']+)'|([^\s>]+))""", re.I)
_HTML_ID = re.compile(r"\b(?:id|name)\s*=\s*(?:\"([^\"]+)\"|'([^']+)'|([^\s>]+))", re.I)


def github_slug(text: str) -> str:
    """Return the base heading ID used by GitHub, including for Japanese text."""
    value = html.unescape(text)
    value = re.sub(r"<[^>]*>", "", value)
    value = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", value)
    value = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", value)
    value = re.sub(r"\[([^\]]+)\]\[[^\]]*\]", r"\1", value)
    value = value.replace("`", "")
    value = unicodedata.normalize("NFC", value).lower().strip()

    pieces: List[str] = []
    for char in value:
        category = unicodedata.category(char)
        if char.isspace():
            pieces.append("-")
        elif char in "-_" or not category.startswith(("P", "S")):
            pieces.append(char)
    return "".join(pieces)


def _fence_open(line: str) -> Optional[Tuple[str, int, str]]:
    match = re.match(r"^ {0,3}(`{3,}|~{3,})(.*)$", line)
    if not match:
        return None
    fence = match.group(1)
    info = match.group(2).strip()
    if fence[0] == "`" and "`" in info:
        return None
    return fence[0], len(fence), info


def _fence_close(line: str, char: str, length: int) -> bool:
    match = re.match(r"^ {0,3}(`+|~+)[ \t]*$", line)
    return bool(match and match.group(1)[0] == char and len(match.group(1)) >= length)


def _fence_mask(lines: Sequence[str]) -> List[bool]:
    mask = [False] * len(lines)
    active: Optional[Tuple[str, int]] = None
    for index, line in enumerate(lines):
        line = re.sub(r"^(?: {0,3}>[ \t]?)+", "", line)
        if active is None:
            opened = _fence_open(line)
            if opened:
                active = (opened[0], opened[1])
                mask[index] = True
        else:
            mask[index] = True
            if _fence_close(line, active[0], active[1]):
                active = None
    return mask


def _snippet_markers(lines: Sequence[str]) -> List[Tuple[int, str]]:
    fenced = _fence_mask(lines)
    found: List[Tuple[int, str]] = []
    for index, line in enumerate(lines):
        if fenced[index]:
            continue
        match = _SNIPPET_MARKER.match(line)
        if match:
            found.append((index, match.group(1)))
    return found


def _eligible_snippet_markdown(root: Path) -> List[Path]:
    docs = root / "docs"
    paths: Set[Path] = set()
    paths.update(docs.glob("*.md"))
    guides = docs / "guides"
    ja = docs / "ja"
    if guides.is_dir():
        paths.update(guides.glob("*.md"))
    if ja.is_dir():
        paths.update(ja.rglob("*.md"))
    return sorted(path.resolve() for path in paths if path.is_file())


def _normalize_region(lines: Sequence[str]) -> str:
    start = 0
    end = len(lines)
    while start < end and not lines[start].strip():
        start += 1
    while end > start and not lines[end - 1].strip():
        end -= 1
    return textwrap.dedent("\n".join(lines[start:end])).strip("\n")


def _source_regions(root, problems):
    regions = {}
    seen = set()
    for path in sorted((root / "Examples/Sources").rglob("*.swift")):
        relative = path.relative_to(root)
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except (OSError, UnicodeError) as error:
            problems.append(f"{relative}: cannot read Swift source: {error}")
            continue
        active = {}
        for line_number, line in enumerate(lines, start=1):
            begin = _SOURCE_BEGIN.match(line)
            end = _SOURCE_END.match(line)
            if begin:
                name = begin[1]
                if name in seen:
                    problems.append(f"{relative}:{line_number}: duplicate Swift snippet name {name}")
                seen.add(name)
                active.setdefault(name, []).append((line_number, []))
            elif end:
                name = end[1]
                if not active.get(name):
                    problems.append(f"{relative}:{line_number}: unmatched docs:end {name}")
                    continue
                _, body = active[name].pop()
                regions.setdefault(name, _normalize_region(body))
            else:
                for ranges in active.values():
                    for _, body in ranges:
                        body.append(line)
        for name, ranges in active.items():
            for line_number, _ in ranges:
                problems.append(f"{relative}:{line_number}: unclosed docs:begin {name}")
    return regions


def _render_snippets(content: str, path: Path, regions: Dict[str, str],
                     used: Set[str], problems: List[str]) -> str:
    newline = "\r\n" if "\r\n" in content else "\n"
    had_final_newline = content.endswith(("\n", "\r"))
    lines = content.splitlines()
    markers = _snippet_markers(lines)
    seen: Set[str] = set()
    output: List[str] = []
    marker_by_line = dict(markers)
    index = 0
    while index < len(lines):
        name = marker_by_line.get(index)
        if name is None:
            output.append(lines[index])
            index += 1
            continue
        if name in seen:
            problems.append(f"{path}: duplicate snippet marker {name} at line {index + 1}")
        seen.add(name)
        used.add(name)
        if name not in regions:
            problems.append(f"{path}: unknown Swift snippet {name} at line {index + 1}")

        output.append(lines[index])
        next_line = index + 1
        while next_line < len(lines) and not lines[next_line].strip():
            next_line += 1
        opened = _fence_open(lines[next_line]) if next_line < len(lines) else None
        is_swift = bool(opened and re.match(r"(?i)^swift(?:\s|$)", opened[2]))
        if is_swift:
            close_line = next_line + 1
            while close_line < len(lines) and not _fence_close(
                lines[close_line], opened[0], opened[1]
            ):
                close_line += 1
            if close_line >= len(lines):
                problems.append(f"{path}: unclosed Swift fence for snippet {name}")
                index += 1
                continue
            output.extend(lines[index + 1:next_line + 1])
            body = regions.get(name, "")
            body_lines = body.splitlines()
            fence_char = opened[0]
            longest_body_fence = max(
                [
                    len(match.group(1))
                    for body_line in body_lines
                    if (match := re.match(r"^ {0,3}(`+|~+)[ \t]*$", body_line))
                    and match.group(1)[0] == fence_char
                ] or [0]
            )
            required_length = opened[1]
            if longest_body_fence >= required_length:
                required_length = longest_body_fence + 1
                prefix = re.match(r"^( {0,3})", lines[next_line]).group(1)  # type: ignore[union-attr]
                info = opened[2]
                output[-1] = prefix + fence_char * required_length + (
                    " " + info if info else ""
                )
            if name in regions:
                output.extend(body_lines)
            closing_prefix = re.match(r"^( {0,3})", lines[close_line]).group(1)  # type: ignore[union-attr]
            closing = lines[close_line]
            if required_length > opened[1]:
                closing = closing_prefix + fence_char * required_length
            output.append(closing)
            index = close_line + 1
        else:
            body = regions.get(name, "")
            body_lines = body.splitlines()
            longest = max([
                len(match.group(1)) for body_line in body_lines
                if (match := re.match(r"^ {0,3}(`+)[ \t]*$", body_line))
            ] or [2])
            fence = "`" * max(3, longest + 1)
            output.extend([fence + "swift"])
            output.extend(body_lines)
            output.append(fence)
            index += 1

    rendered = newline.join(output)
    if had_final_newline and output:
        rendered += newline
    return rendered


def snippet_outputs(root: Path, problems: List[str]) -> Dict[Path, str]:
    """Render marked Swift ranges into eligible Markdown files.

    The returned paths are absolute. Only files whose contents change are
    returned, so callers can write the mapping without touching other pages.
    """
    root = Path(root).resolve()
    regions = _source_regions(root, problems)
    used: Set[str] = set()
    rendered_by_path: Dict[Path, str] = {}
    for path in _eligible_snippet_markdown(root):
        try:
            original = path.read_bytes().decode("utf-8")
        except (OSError, UnicodeError) as error:
            problems.append(f"{path.relative_to(root)}: cannot read Markdown: {error}")
            continue
        rendered = _render_snippets(original, path.relative_to(root), regions, used, problems)
        if rendered != original:
            rendered_by_path[path.resolve()] = rendered

    for name in sorted(set(regions) - used):
        problems.append(f"unused Swift snippet {name}")
    return rendered_by_path


def _check_markdown_files(root: Path) -> List[Path]:
    docs = root / "docs"
    paths: Set[Path] = {root / "README.md", root / "README.ja.md"}
    if docs.is_dir():
        paths.update(docs.glob("*.md"))
        for directory in (docs / "api", docs / "guides", docs / "ja"):
            if directory.is_dir():
                paths.update(directory.rglob("*.md"))
    return sorted(path.resolve() for path in paths if path.is_file())


def _is_scoped_markdown(root: Path, path: Path) -> bool:
    try:
        relative = path.relative_to(root)
    except ValueError:
        return False
    if relative in (Path("README.md"), Path("README.ja.md")):
        return True
    parts = relative.parts
    if len(parts) == 2 and parts[0] == "docs" and path.suffix.lower() == ".md":
        return True
    return (
        len(parts) >= 3 and parts[0] == "docs"
        and parts[1] in {"api", "guides", "ja"}
        and path.suffix.lower() == ".md"
    )


def _is_docs_unapproved(root: Path, path: Path) -> bool:
    try:
        relative = path.relative_to(root)
    except ValueError:
        return False
    if not relative.parts or relative.parts[0] != "docs":
        return False
    if len(relative.parts) == 1:
        return False
    if len(relative.parts) == 2:
        return relative.parts[1] not in {"api", "guides", "ja", "images"} and path.suffix.lower() != ".md"
    return relative.parts[1] not in {"api", "guides", "ja", "images"}


def _heading_text(raw: str) -> str:
    value = re.sub(r"\s+#+\s*$", "", raw).strip()
    value = re.sub(r"`([^`]*)`", r"\1", value)
    value = re.sub(r"!\[([^\]]*)\]\([^)]*\)", r"\1", value)
    value = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", value)
    value = re.sub(r"<[^>]*>", "", value)
    return html.unescape(value)


def _headings(lines: Sequence[str]) -> List[Tuple[int, str]]:
    fenced = _fence_mask(lines)
    result: List[Tuple[int, str]] = []
    for index, line in enumerate(lines):
        if fenced[index]:
            continue
        match = _ATX_HEADING.match(line)
        if match:
            result.append((len(match.group(1)), _heading_text(match.group(2) or "")))
            continue
        setext = _SETEXT_HEADING.match(line)
        if setext and index > 0 and not fenced[index - 1] and lines[index - 1].strip():
            if not _ATX_HEADING.match(lines[index - 1]):
                result.append((1 if setext.group(1).startswith("=") else 2,
                               _heading_text(lines[index - 1])))
    return result


def _heading_ids(headings: Sequence[Tuple[int, str]]) -> List[str]:
    used: Set[str] = set()
    output: List[str] = []
    for _, text in headings:
        base = github_slug(text)
        candidate = base
        suffix = 0
        while candidate in used:
            suffix += 1
            candidate = f"{base}-{suffix}"
        used.add(candidate)
        output.append(candidate)
    return output


def _markdown_links(lines: Sequence[str]) -> List[Tuple[bool, str]]:
    fenced = _fence_mask(lines)
    definitions: Dict[str, str] = {}
    visible: List[Tuple[int, str]] = []
    for index, line in enumerate(lines):
        if fenced[index]:
            continue
        definition = _REFERENCE_DEF.match(line)
        if definition:
            definitions[definition.group(1).strip().casefold()] = (
                definition.group(2) or definition.group(3)
            )
            continue
        visible.append((index, line))

    events: List[Tuple[int, int, int, bool, str]] = []
    sequence = 0
    for line_number, line in visible:
        masked = re.sub(r"`+[^`]*`+", "", line)
        inline_links = _inline_markdown_links(masked)
        inline_spans = [(start, end) for start, end, _, _ in inline_links]
        for start, _, is_image, destination in inline_links:
            events.append((line_number, start, sequence, is_image, destination))
            sequence += 1

        for match in _REFERENCE_LINK.finditer(masked):
            if any(start <= match.start() < end for start, end in inline_spans):
                continue
            label = match.group(3) if match.group(3) is not None else match.group(2)
            key = (label or match.group(2)).strip().casefold()
            if key in definitions:
                events.append((line_number, match.start(), sequence,
                               bool(match.group(1)), definitions[key]))
                sequence += 1

        for pattern, is_image in ((_HTML_IMAGE, True), (_HTML_LINK, False)):
            for match in pattern.finditer(masked):
                events.append((line_number, match.start(), sequence, is_image,
                               next(value for value in match.groups() if value is not None)))
                sequence += 1
    events.sort(key=lambda event: (event[0], event[1], event[2]))
    return [(is_image, destination) for _, _, _, is_image, destination in events]


def _inline_markdown_links(line: str) -> List[Tuple[int, int, bool, str]]:
    """Scan inline links with balanced parentheses and nested image labels."""
    links: List[Tuple[int, int, bool, str]] = []
    index = 0
    while index < len(line):
        image = line.startswith("![", index)
        if not image and index > 0 and line[index - 1] == "!":
            index += 1
            continue
        opening = index + 1 if image else index
        if line[opening:opening + 1] != "[":
            index += 1
            continue
        label_end = opening + 1
        bracket_depth = 1
        while label_end < len(line) and bracket_depth:
            if line[label_end] == "\\":
                label_end += 2
                continue
            if line[label_end] == "[":
                bracket_depth += 1
            elif line[label_end] == "]":
                bracket_depth -= 1
            label_end += 1
        if bracket_depth or label_end >= len(line) or line[label_end] != "(":
            index += 1
            continue
        cursor = label_end + 1
        while cursor < len(line) and line[cursor].isspace():
            cursor += 1
        if cursor < len(line) and line[cursor] == "<":
            destination_start = cursor + 1
            cursor += 1
            while cursor < len(line):
                if line[cursor] == "\\":
                    cursor += 2
                elif line[cursor] == ">":
                    break
                else:
                    cursor += 1
            destination = line[destination_start:cursor]
        else:
            destination_start = cursor
            paren_depth = 0
            while cursor < len(line):
                char = line[cursor]
                if char == "\\":
                    cursor += 2
                    continue
                if char == "(":
                    paren_depth += 1
                elif char == ")":
                    if paren_depth == 0:
                        break
                    paren_depth -= 1
                elif char.isspace() and paren_depth == 0:
                    break
                cursor += 1
            destination = line[destination_start:cursor]
        if destination:
            destination = destination.replace(r"\(", "(").replace(r"\)", ")")
            links.append((index, cursor, image, destination))
        index += 1
    return links


def _explicit_ids(lines: Sequence[str]) -> List[str]:
    fenced = _fence_mask(lines)
    values: List[str] = []
    for index, line in enumerate(lines):
        if fenced[index]:
            continue
        for match in _HTML_ID.finditer(line):
            values.append(next(value for value in match.groups() if value is not None))
    return values


def _link_target(root: Path, source: Path, destination: str) -> Tuple[Optional[Path], str]:
    parsed = urlsplit(html.unescape(destination.strip()))
    if parsed.scheme or parsed.netloc:
        return None, ""
    raw_path = unquote(parsed.path)
    target = source if not raw_path else (source.parent / raw_path).resolve()
    return target, unquote(parsed.fragment)


def _canonical_image(root: Path, source: Path, destination: str) -> str:
    target, fragment = _link_target(root, source, destination)
    if target is None:
        return destination.split("#", 1)[0]
    try:
        return target.relative_to(root).as_posix()
    except ValueError:
        return str(target)


def _translation_sources(root: Path) -> List[Path]:
    docs = root / "docs"
    paths: Set[Path] = set(docs.glob("*.md"))
    guides = docs / "guides"
    if guides.is_dir():
        paths.update(guides.rglob("*.md"))
    return sorted(path.resolve() for path in paths if path.is_file())


def _translation_pages(root):
    ja = root / "docs/ja"
    return sorted(
        path for path in ja.rglob("*.md")
        if path.is_file() and path.relative_to(ja).parts[0] != "api"
    )


def _translation_counterpart(root: Path, english: Path) -> Path:
    relative = english.relative_to(root / "docs")
    return (root / "docs" / "ja" / relative).resolve()


def _record_problems_for_markdown(root: Path, files: Sequence[Path],
                                  problems: List[str]) -> Dict[Path, Dict[str, object]]:
    records: Dict[Path, Dict[str, object]] = {}
    root_resolved = root.resolve()
    for path in files:
        try:
            content = path.read_bytes().decode("utf-8")
        except (OSError, UnicodeError) as error:
            problems.append(f"{path.relative_to(root)}: cannot read Markdown: {error}")
            continue
        lines = content.splitlines()
        headings = _headings(lines)
        heading_ids = _heading_ids(headings)
        ids = list(heading_ids)
        ids.extend(_explicit_ids(lines))
        duplicates = sorted(name for name, count in Counter(ids).items() if count > 1)
        for name in duplicates:
            problems.append(f"{path.relative_to(root)}: duplicate GitHub heading or HTML id #{name}")
        snippets = [name for _, name in _snippet_markers(lines)]
        links = _markdown_links(lines)
        image_sequence: List[str] = []
        records[path] = {
            "headings": headings,
            "heading_ids": set(ids),
            "snippets": snippets,
            "images": image_sequence,
            "links": links,
        }

    image_root = (root_resolved / "docs" / "images").resolve()
    used_images: Set[Path] = set()
    for source, record in records.items():
        for is_image, destination in record["links"]:  # type: ignore[union-attr]
            if is_image:
                record["images"].append(_canonical_image(root_resolved, source, destination))  # type: ignore[union-attr]
            target, fragment = _link_target(root_resolved, source, destination)
            if target is None:
                continue
            if _is_docs_unapproved(root_resolved, target):
                continue
            if target.is_dir():
                if not fragment and not is_image:
                    continue
                choices = [target / "README.md", target / "index.md"]
                destination_file = next((choice.resolve() for choice in choices
                                         if choice.is_file() and _is_scoped_markdown(root_resolved, choice.resolve())), None)
                if destination_file is None:
                    problems.append(
                        f"{source.relative_to(root_resolved)}: broken {'image' if is_image else 'link'} {destination}"
                    )
                    continue
                target = destination_file
            if not target.exists():
                problems.append(
                    f"{source.relative_to(root_resolved)}: broken {'image' if is_image else 'link'} {destination}"
                )
                continue
            try:
                resolved = target.resolve()
                resolved.relative_to(image_root)
                if resolved.is_file():
                    used_images.add(resolved)
            except ValueError:
                pass
            if fragment and _is_scoped_markdown(root_resolved, target):
                target_record = records.get(target.resolve())
                if target_record is not None and fragment not in target_record["heading_ids"]:
                    problems.append(
                        f"{source.relative_to(root_resolved)}: broken anchor {destination}"
                    )

    image_files: List[Path] = []
    if image_root.is_dir():
        image_files = sorted(path.resolve() for path in image_root.rglob("*") if path.is_file())
        for path in image_files:
            if path not in used_images:
                problems.append(f"unused documentation image {path.relative_to(root_resolved)}")
    return records


def check_markdown(root: Path, config: Dict[str, object], problems: List[str]) -> None:
    """Check scoped Markdown links, image budgets, IDs, and translation parity."""
    root = Path(root).resolve()
    files = _check_markdown_files(root)
    records = _record_problems_for_markdown(root, files, problems)

    for english in _translation_sources(root):
        japanese = _translation_counterpart(root, english)
        if japanese not in records:
            problems.append(
                f"{english.relative_to(root)}: missing Japanese counterpart "
                f"{japanese.relative_to(root)}"
            )
            continue
        left = records.get(english)
        right = records.get(japanese)
        if left is None or right is None:
            continue
        left_levels = Counter(level for level, _ in left["headings"])  # type: ignore[union-attr]
        right_levels = Counter(level for level, _ in right["headings"])  # type: ignore[union-attr]
        if left_levels != right_levels:
            problems.append(
                f"{english.relative_to(root)} and {japanese.relative_to(root)}: "
                "heading counts by level differ"
            )
        if left["snippets"] != right["snippets"]:
            problems.append(
                f"{english.relative_to(root)} and {japanese.relative_to(root)}: "
                "snippet marker sequences differ"
            )
        if left["images"] != right["images"]:
            problems.append(
                f"{english.relative_to(root)} and {japanese.relative_to(root)}: "
                "image sequences differ"
            )

    for japanese in _translation_pages(root):
        english = (root / "docs" / japanese.relative_to(root / "docs" / "ja")).resolve()
        if english not in records:
            problems.append(
                f"{japanese.relative_to(root)}: missing English counterpart "
                f"{english.relative_to(root)}"
            )

    image_root = root / "docs" / "images"
    image_files = sorted(path for path in image_root.rglob("*") if path.is_file()) if image_root.is_dir() else []
    limits = config.get("image_limits", {})
    if isinstance(limits, dict):
        file_limit = limits.get("file_bytes")
        total_limit = limits.get("total_bytes")
        total = 0
        for path in image_files:
            try:
                size = path.stat().st_size
            except OSError as error:
                problems.append(f"{path.relative_to(root)}: cannot stat image: {error}")
                continue
            total += size
            if isinstance(file_limit, int) and size > file_limit:
                problems.append(
                    f"{path.relative_to(root)}: image is {size} bytes, limit is {file_limit}"
                )
        if isinstance(total_limit, int) and total > total_limit:
            problems.append(f"docs/images total is {total} bytes, limit is {total_limit}")


_API_HEADER = "<!-- Generated by python3 scripts/docs/docs.py api. -->"


def _symbol_title(symbol: dict) -> str:
    return symbol.get("names", {}).get("title") or (symbol.get("pathComponents") or [""])[-1]


def _symbol_path(symbol: dict) -> str:
    return ".".join(symbol.get("pathComponents", []))


def _symbol_kind(symbol: dict) -> str:
    return symbol.get("kind", {}).get("identifier", "")


def _source_path(symbol: dict, root: Path | None = None) -> Path | None:
    uri = symbol.get("location", {}).get("uri")
    if not uri:
        return None
    parsed = urlparse(uri)
    if parsed.scheme and parsed.scheme != "file":
        return None
    source = Path(unquote(parsed.path if parsed.scheme else uri))
    if root is not None and not source.is_absolute():
        return root / source
    return source


def _source_line(symbol: dict) -> int | None:
    line = symbol.get("location", {}).get("position", {}).get("line")
    # Symbol graph positions are zero-based; Markdown anchors and diagnostics are not.
    return line + 1 if isinstance(line, int) else None


def _doc_lines(symbol: dict) -> list[str]:
    comment = symbol.get("docComment") or {}
    return [line.get("text", "") for line in comment.get("lines", [])]


def _first_sentence(lines: list[str]) -> str:
    text = " ".join(part.strip() for part in lines if part.strip())
    text = re.sub(r"\s+", " ", text)
    match = re.search(r"[.!?](?=\s|$)", text)
    return text[: match.end()] if match else text


def _markdown_link(target: Path, output_path: Path, label: str, anchor: str | None = None) -> str:
    relative = "" if target == output_path else Path(os.path.relpath(target, output_path.parent)).as_posix()
    if anchor:
        relative += "#" + anchor
    return f"[{label}]({relative})"


def _graph_symbol_order(symbol: dict) -> tuple:
    location = symbol.get("location", {})
    position = location.get("position", {})
    return (
        location.get("uri", ""),
        position.get("line", 10**9),
        position.get("character", 10**9),
        _symbol_path(symbol),
        symbol.get("identifier", {}).get("precise", ""),
    )


def load_symbol_graphs(module: str, graph_dir: Path, problems: list[str]) -> tuple[list[dict], list[dict]]:
    """Load the required primary graph and sorted extension graphs for one module."""
    if not graph_dir.is_dir():
        problems.append(f"symbol graph directory does not exist: {graph_dir}")
        return [], []
    primary = graph_dir / f"{module}.symbols.json"
    if not primary.is_file():
        problems.append(f"primary symbol graph is missing for module {module}: {primary}")
        return [], []
    graph_paths = [primary, *sorted(graph_dir.glob(f"{module}@*.symbols.json"))]

    symbols_by_precise: dict[str, dict] = {}
    relationships_by_key: dict[str, dict] = {}
    for graph_path in graph_paths:
        try:
            graph = json.loads(graph_path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            problems.append(f"could not read symbol graph {graph_path}: {exc}")
            continue
        if graph.get("module", {}).get("name") != module:
            problems.append(f"symbol graph module mismatch in {graph_path}")
            continue
        for symbol in graph.get("symbols", []):
            if symbol.get("accessLevel") not in {"public", "open"}:
                continue
            precise = symbol.get("identifier", {}).get("precise")
            if precise:
                symbols_by_precise.setdefault(precise, symbol)
        for relationship in graph.get("relationships", []):
            key = json.dumps(relationship, sort_keys=True, ensure_ascii=False)
            relationships_by_key.setdefault(key, relationship)
    symbols = sorted(symbols_by_precise.values(), key=_graph_symbol_order)
    relationships = sorted(
        relationships_by_key.values(),
        key=lambda relationship: (
            relationship.get("kind", ""),
            relationship.get("source", ""),
            relationship.get("target", ""),
            tuple(relationship.get("targetFallback", [])),
        ),
    )
    return symbols, relationships


def _matches_name(symbol: dict, configured: set[str]) -> bool:
    return _symbol_title(symbol) in configured or _symbol_path(symbol) in configured




_DOC_FIELD = re.compile(r"^ {0,3}[-*]\s+(Parameter\s+|(?:Parameters|Returns|Throws):\s*)(.*)$")
_DECL_TOKEN = re.compile(r'"(?:\\.|[^"\\])*"|->|[()\[\]{}<>,]')


def _normalise_doc_lines(lines):
    """Turn Swift documentation fields into Markdown list items."""
    output = []
    in_parameters = False
    for line, fenced in zip(lines, _fence_mask(lines)):
        field = None if fenced else _DOC_FIELD.match(line)
        if field:
            kind, value = field[1].rstrip(": \t"), field[2]
            in_parameters = kind == "Parameters"
            if in_parameters:
                if value:
                    output.append(f"- **Parameters:** {value}")
                continue
            if kind == "Parameter" and ":" in value:
                name, description = value.split(":", 1)
                output.append(f"- `{name.strip()}`: {description.lstrip()}")
            else:
                output.append(f"- **{kind}:** {value}".rstrip())
            continue
        parameter = re.match(r"^\s+[-*]\s+([^:]+):\s*(.*)$", line)
        if in_parameters and not fenced and parameter:
            output.append(f"- `{parameter[1].strip()}`: {parameter[2]}")
        else:
            if line.strip() and not line.startswith(" "):
                in_parameters = False
            output.append(line)
    return "\n".join(output).strip("\n")


def _declaration(symbol):
    declaration = "".join(fragment["spelling"] for fragment in symbol.get("declarationFragments", ())).strip()
    if len(declaration) <= 100:
        return declaration
    signature = re.search(r"\b(?:func|init|subscript)\b", declaration)
    if not signature:
        return declaration
    start = declaration.find("(", signature.end())
    if start < 0:
        return declaration

    parts = []
    closers = {"(": ")", "[": "]", "{": "}", "<": ">"}
    stack = []
    offset = start + 1
    for token in _DECL_TOKEN.finditer(declaration, offset):
        value = token[0]
        if value == ")" and not stack:
            parts.append(declaration[offset:token.start()].strip())
            if any(parts):
                body = ",\n".join("    " + part for part in parts if part)
                return declaration[:start + 1] + "\n" + body + "\n" + declaration[token.start():]
            break
        if value == "," and not stack:
            parts.append(declaration[offset:token.start()].strip())
            offset = token.end()
        elif value in closers:
            stack.append(closers[value])
        elif stack and value == stack[-1]:
            stack.pop()
    return declaration


def _render_doc(lines, symbol_links, output_path):
    def replace_docc(match):
        title = match[1]
        target = symbol_links.get(title)
        if target:
            page, anchor = target
            return _markdown_link(page, output_path, title, anchor)
        return f"`{title}`"

    lines = _normalise_doc_lines(lines).split("\n")
    rendered = (
        line if fenced else re.sub(r"(?<!`)``([^`]+)``(?!`)", replace_docc, line)
        for line, fenced in zip(lines, _fence_mask(lines))
    )
    return "\n".join(rendered).strip("\n")


_MEMBER_GROUPS = {
    "swift.init": "Initializers",
    "swift.enum.case": "Cases",
    "swift.property": "Properties",
    "swift.type.property": "Properties",
    "swift.method": "Functions",
    "swift.type.method": "Functions",
    "swift.func": "Functions",
    "swift.func.op": "Functions",
    "swift.subscript": "Functions",
    "swift.type.subscript": "Functions",
}


def _api_layout(symbols, extension_sections):
    """Yield (level, title, symbol, indexed) in page order."""
    roots = []
    extensions = {}
    members = {}
    for symbol in symbols:
        path = tuple(symbol["pathComponents"])
        if len(path) == 1:
            roots.append(symbol)
        else:
            members.setdefault(path[:-1], []).append(symbol)

    def emit_members(parent, level):
        children = members.pop(parent, [])
        for group in ("Initializers", "Cases", "Properties", "Functions", "Types"):
            selected = [s for s in children if _MEMBER_GROUPS.get(_symbol_kind(s), "Types") == group]
            if selected:
                yield level, group, None, False
                for symbol in selected:
                    yield level + 1, _symbol_title(symbol), symbol, False
                    yield from emit_members(tuple(symbol["pathComponents"]), level + 2)

    for symbol in roots:
        yield 2, _symbol_title(symbol), symbol, True
        yield from emit_members(tuple(symbol["pathComponents"]), 3)

    for parent, children in members.items():
        heading = extension_sections.get(".".join(parent), "Extensions to " + ".".join(parent))
        extensions.setdefault(heading, []).extend(children)
    order = {symbol["identifier"]["precise"]: position for position, symbol in enumerate(symbols)}
    for heading, children in extensions.items():
        yield 2, heading, None, False
        for symbol in sorted(children, key=lambda s: order[s["identifier"]["precise"]]):
            yield 3, _symbol_title(symbol), symbol, True


def _api_source_link(root, source):
    if not source.is_absolute():
        source = root / source
    try:
        relative = source.relative_to(root)
    except ValueError:
        # Graphs copied from another checkout keep their original file URIs.
        if "Sources" not in source.parts:
            return f"`{source.name}`"
        start = source.parts.index("Sources")
        relative = Path(*source.parts[start:])
    return f"[{source.name}](../../{quote(relative.as_posix())})"


def _api_doc_lines(symbol, boilerplate):
    if _matches_name(symbol, boilerplate):
        return []
    return _doc_lines(symbol)


def api_outputs(root, config, graph_dir, problems, missing_comments=None):
    """Build the reference pages and their index."""
    graph_dir = root / graph_dir
    module = config["module"]
    api_dir = root / "docs/api"
    indexed_pages = {api_dir / (spec["page"] + ".md"): spec for spec in config["pages"]}
    files = {
        filename: (page, order)
        for page, spec in indexed_pages.items()
        for order, filename in enumerate(spec["files"])
    }
    excluded = set(config.get("exclude", ()))
    boilerplate = set(config.get("boilerplate", ()))
    sections = config.get("extension_sections", {})
    missing_comments = problems if missing_comments is None else missing_comments

    symbols, relationships = load_symbol_graphs(module, graph_dir, problems)
    view_types = {
        item["source"] for item in relationships
        if item["kind"] == "conformsTo"
        and item.get("targetFallback", "").rsplit(".", 1)[-1] == "View"
    }
    parents = {
        item["source"]: item["target"]
        for item in relationships if item["kind"] == "memberOf"
    }
    assigned = {page: [] for page in indexed_pages}
    for symbol in sorted(symbols, key=_symbol_path):
        path = symbol["pathComponents"]
        if _matches_name(symbol, excluded) or any(
            ".".join(path[:index]) in excluded for index in range(1, len(path))
        ):
            continue
        if _symbol_kind(symbol) == "swift.extension" or "::SYNTHESIZED::" in symbol["identifier"]["precise"]:
            continue
        source = _source_path(symbol)
        if source is None:
            if _symbol_title(symbol) != "init(rawValue:)":
                problems.append(f"{_symbol_path(symbol)} has no source location")
            continue
        if path[-1] == "body" and _symbol_kind(symbol) == "swift.property":
            declaration = _declaration(symbol)
            if (parents.get(symbol["identifier"]["precise"]) in view_types
                    or re.search(r":\s*(?:some|any)\s+(?:SwiftUI\.)?View\b", declaration)):
                continue
        if source.name not in files:
            problems.append(f"{source.name}: {_symbol_path(symbol)} has no API page")
            continue
        page, _ = files[source.name]
        assigned[page].append(symbol)

    def source_order(symbol):
        position = symbol.get("location", {}).get("position", {})
        return (files[_source_path(symbol).name][1], position.get("line", 0),
                position.get("character", 0), _symbol_path(symbol), symbol["identifier"]["precise"])

    layouts = {}
    candidates = {}
    for page, spec in indexed_pages.items():
        layout = [(1, spec["title"], None, False)]
        layout.extend(_api_layout(sorted(assigned[page], key=source_order), sections))
        anchors = _heading_ids([(level, _heading_text(title)) for level, title, _, _ in layout])
        layouts[page] = list(zip(layout, anchors))
        for (_, title, symbol, _), anchor in layouts[page]:
            if symbol:
                path = _symbol_path(symbol)
                for alias in {title, path, path.replace(".", "/"), module + "/" + path.replace(".", "/")}:
                    candidates.setdefault(alias, set()).add((page, anchor))

    links = {alias: next(iter(targets)) for alias, targets in candidates.items() if len(targets) == 1}
    outputs = {}
    index = [_API_HEADER, "", "# API reference"]
    for page, spec in indexed_pages.items():
        chunks = [_API_HEADER]
        index.extend(("", f"## {spec['title']}", "", "| API | Summary |", "| --- | --- |"))
        for (level, title, symbol, indexed), anchor in layouts[page]:
            chunks.append(f"{'#' * min(6, level)} {title}")
            if symbol is None:
                continue
            chunks.append(f"```swift\n{_declaration(symbol)}\n```")
            lines = _api_doc_lines(symbol, boilerplate)
            doc = _render_doc(lines, links, page)
            if doc.strip():
                chunks.append(doc)
            elif not _matches_name(symbol, boilerplate):
                source_line = _source_line(symbol)
                line = source_line if source_line is not None else "?"
                missing_comments.append(
                    f"{_source_path(symbol).name}:{line}: {title} has no documentation comment"
                )
            if indexed and not _matches_name(symbol, boilerplate):
                chunks.append("Source: " + _api_source_link(root, _source_path(symbol)))
            if indexed:
                summary = _render_doc([_first_sentence(lines)], links, api_dir / "README.md")
                summary = summary.replace("|", r"\|")
                index.append(f"| [{title}]({page.name}#{anchor}) | {summary} |")
        outputs[page] = "\n\n".join(chunks).rstrip() + "\n"
    outputs[api_dir / "README.md"] = "\n".join(index).rstrip() + "\n"
    return outputs


ROOT = Path(__file__).resolve().parents[2]


def load_config(root):
    config = json.loads((root / "scripts/docs/config.json").read_text(encoding="utf-8"))
    page_names = {"readme"}
    files = set()
    for page in config["pages"]:
        name = page["page"]
        if not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9_-]*", name):
            raise ValueError(f"Invalid API page name: {name}")
        if name.lower() in page_names:
            raise ValueError(f"Duplicate API page: {name}")
        page_names.add(name.lower())
        for filename in page["files"]:
            if filename in files:
                raise ValueError(f"Source file appears on multiple API pages: {filename}")
            files.add(filename)
    return config


def swift_symbol_graphs(root, module):
    """Writes the symbol graphs of the package and returns their folder.

    The command also asks for the graphs of the test bundle, and fails when the
    tests have not been built. That is fine as long as `module` has been written.
    """
    # Swift leaves a graph that has not changed as it is, so its date says nothing.
    for old in (root / ".build").glob(f"*/symbolgraph/{module}*.symbols.json"):
        old.unlink()
    command = [
        "swift", "package", "dump-symbol-graph",
        "--minimum-access-level", "public", "--skip-synthesized-members",
    ]
    result = subprocess.run(command, cwd=root, stdout=subprocess.PIPE, text=True)
    prefix = "Files written to "
    written = [line[len(prefix):] for line in result.stdout.splitlines() if line.startswith(prefix)]
    if written:
        graph = root / written[-1] / f"{module}.symbols.json"
        if graph.is_file():
            return graph.parent
    if result.stdout:
        print(result.stdout.rstrip(), file=sys.stderr)
    raise ValueError(f"Swift wrote no symbol graph for {module} (exit {result.returncode})")


def check_outputs(root, outputs, problems):
    for path, content in sorted(outputs.items()):
        if not path.is_file() or path.read_bytes() != content.encode("utf-8"):
            problems.append(f"{path.relative_to(root)} is out of date")


def write_outputs(outputs):
    for path, content in sorted(outputs.items()):
        data = content.encode("utf-8")
        if not path.is_file() or path.read_bytes() != data:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)


def main(argv=None, root=ROOT):
    parser = argparse.ArgumentParser(description="Generate and check package documentation.")
    parser.add_argument("command", choices=("api", "snippets", "check", "all"))
    parser.add_argument("--symbol-graphs", type=Path, help="Use existing Swift symbol graphs.")
    args = parser.parse_args(argv)
    root = Path(root).resolve()
    problems = []
    missing_comments = []
    try:
        config = load_config(root)
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f"Cannot load docs config: {error}", file=sys.stderr)
        return 1

    operations = []
    if args.command in {"api", "check", "all"}:
        def generate_api():
            graph_dir = args.symbol_graphs or swift_symbol_graphs(root, config["module"])
            return api_outputs(root, config, graph_dir, problems, missing_comments)

        operations.append(("api", generate_api))
    if args.command in {"snippets", "check", "all"}:
        operations.append(("snippets", lambda: snippet_outputs(root, problems)))

    for name, generate in operations:
        previous = len(problems)
        try:
            outputs = generate()
            if args.command == "check":
                check_outputs(root, outputs, problems)
                if name == "api" and outputs:
                    for path in sorted((root / "docs/api").rglob("*.md")):
                        if path.is_file() and path not in outputs:
                            problems.append(f"{path.relative_to(root)} is stale")
            elif previous == len(problems):
                write_outputs(outputs)
        except (OSError, ValueError, KeyError, TypeError) as error:
            problems.append(f"{name}: {error}")

    if args.command == "check":
        try:
            check_markdown(root, config, problems)
        except (OSError, ValueError, KeyError, TypeError) as error:
            problems.append(f"Markdown: {error}")
    for problem in problems + missing_comments:
        print(problem, file=sys.stderr)
    return int(bool(problems or (args.command == "check" and missing_comments)))


if __name__ == "__main__":
    sys.exit(main())
