"""Black-box tests for the documentation generator CLI."""

from __future__ import annotations

import contextlib
import importlib.util
import io
import json
import os
import subprocess
import tempfile
import time
import unittest
from pathlib import Path
from typing import Any, Dict, Optional, Tuple
from unittest import mock


SCRIPT_DIR = Path(__file__).resolve().parent
DOCS_SCRIPT = SCRIPT_DIR / "docs.py"
_spec = importlib.util.spec_from_file_location("glasskit_docs", DOCS_SCRIPT)
if _spec is None or _spec.loader is None:
    raise ImportError("could not load scripts/docs/docs.py")
docs = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(docs)


def make_symbol(
    precise: str,
    title: str,
    kind: str,
    source: str,
    comment: Optional[str],
    declaration: Optional[str] = None,
) -> Dict[str, Any]:
    symbol: Dict[str, Any] = {
        "identifier": {"precise": precise},
        "kind": {"identifier": "swift." + kind},
        "pathComponents": title.split("."),
        "names": {"title": title.rsplit(".", 1)[-1]},
        "accessLevel": "public",
        "location": {"uri": source, "position": {"line": 1, "character": 1}},
        "declarationFragments": [
            {"kind": "text", "spelling": declaration or title}
        ],
    }
    if comment is not None:
        symbol["docComment"] = {
            "lines": [{"text": line} for line in comment.splitlines()]
        }
    return symbol


def graph_with_widget(
    *,
    widget_comment: Optional[str] = "A public widget used by the examples.",
    declaration: str = "public struct Widget",
    include_external: bool = False,
) -> Dict[str, Any]:
    widget = make_symbol(
        "s:Widget", "Widget", "struct", "Sources/FixtureKit/Widget.swift", widget_comment, declaration
    )
    caption = make_symbol(
        "s:Widget.caption",
        "Widget.caption",
        "property",
        "Sources/FixtureKit/Widget.swift",
        "The visible caption.",
        "public var caption: String",
    )
    glow = make_symbol(
        "s:Widget.glow",
        "Widget.glow",
        "method",
        "Sources/FixtureKit/Widget+View.swift",
        "Adds a glowing appearance.",
        "public func glow(color: Color, radius: CGFloat) -> some View",
    )
    glow["pathComponents"] = ["View", "glow"]
    symbols = [widget, caption, glow]
    relationships = [
        {"source": "s:Widget.caption", "target": "s:Widget", "kind": "memberOf"},
        {
            "source": "s:Widget.glow",
            "target": "s:SwiftUI.View",
            "targetFallback": "SwiftUICore.View",
            "kind": "memberOf",
        },
    ]
    if include_external:
        symbols.append(
            make_symbol(
                "s:Outside",
                "Outside",
                "struct",
                "Sources/FixtureKit/Outside.swift",
                "This declaration is outside the configured page sources.",
                "public struct Outside",
            )
        )
    return {
        "metadata": {"formatVersion": {"major": 0, "minor": 6, "patch": 0}},
        "module": {"name": "FixtureKit"},
        "symbols": symbols,
        "relationships": relationships,
    }


class DocsCLITestCase(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.graph_dir = self.root / ".build" / "symbol-graphs"
        self.graph_dir.mkdir(parents=True)
        self.source = self.root / "Sources" / "FixtureKit" / "Widget.swift"
        self.source.parent.mkdir(parents=True)
        self.source.write_text(
            "public struct Widget {}\n", encoding="utf-8"
        )
        self.extension_source = self.root / "Sources" / "FixtureKit" / "Widget+View.swift"
        self.extension_source.write_text("extension Widget: View {}\n", encoding="utf-8")
        self.example_source = self.root / "Examples" / "Sources" / "Example.swift"
        self.example_source.parent.mkdir(parents=True)
        self.example_source.write_text(
            """struct FixtureExample {
    // docs:begin basics
    func example() -> String {
        return "from source marker"
    }
    // docs:end basics
}
""",
            encoding="utf-8",
        )
        self.config_path = self.root / "scripts" / "docs" / "config.json"
        self.config_path.parent.mkdir(parents=True)
        self.config: Dict[str, Any] = {
            "module": "FixtureKit",
            "pages": [
                {
                    "page": "Controls",
                    "title": "Controls",
                    "files": ["Widget.swift", "Widget+View.swift"],
                }
            ],
            "exclude": [],
            "boilerplate": [],
            "extension_sections": {"View": "View modifiers"},
            "image_limits": {"file_bytes": 1024 * 1024, "total_bytes": 4 * 1024 * 1024},
        }
        self.write_config()
        self.write_graph(graph_with_widget())
        self.guide_path = self.root / "docs" / "guides" / "Guide.md"
        self.guide_path.parent.mkdir(parents=True)
        self.guide_path.write_text(
            "# Guide\n\n## Example\n\n<!-- snippet: basics -->\n", encoding="utf-8"
        )
        self.japanese_guide = self.root / "docs" / "ja" / "guides" / "Guide.md"
        self.japanese_guide.parent.mkdir(parents=True)
        self.japanese_guide.write_text(
            "# ガイド\n\n## 例\n\n<!-- snippet: basics -->\n", encoding="utf-8"
        )

    def tearDown(self) -> None:
        self.temp.cleanup()

    def write_config(self) -> None:
        self.config_path.write_text(
            json.dumps(self.config, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )

    def write_graph(self, graph: Dict[str, Any]) -> None:
        module = self.graph_dir / "FixtureKit.symbols.json"
        external = self.graph_dir / "FixtureKit@SwiftUICore.symbols.json"
        foreign_ids = {
            symbol["identifier"]["precise"]
            for symbol in graph["symbols"] if symbol["pathComponents"][0] == "View"
        }
        for path, is_external in ((module, False), (external, True)):
            data = dict(graph)
            data["symbols"] = [
                symbol for symbol in graph["symbols"]
                if (symbol["identifier"]["precise"] in foreign_ids) == is_external
            ]
            data["relationships"] = [
                relationship for relationship in graph["relationships"]
                if (relationship["source"] in foreign_ids) == is_external
            ]
            path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    def run_cli(self, *argv: str) -> Tuple[int, str, str]:
        stdout = io.StringIO()
        stderr = io.StringIO()
        with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
            result = docs.main(list(argv), root=self.root)
        return result, stdout.getvalue(), stderr.getvalue()

    def generate_all(self) -> None:
        result, stdout, stderr = self.run_cli(
            "all", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)

    def check(self) -> Tuple[int, str]:
        result, stdout, stderr = self.run_cli(
            "check", "--symbol-graphs", str(self.graph_dir)
        )
        return result, stdout + stderr


class APIGenerationTests(DocsCLITestCase):
    def test_renders_parent_members_extension_and_docc_comments(self) -> None:
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        self.assertIn("Widget", output)
        self.assertIn("A public widget used by the examples.", output)
        self.assertIn("caption", output)
        self.assertIn("The visible caption.", output)
        self.assertIn("glow", output)
        self.assertIn("Adds a glowing appearance.", output)
        self.assertIn("View modifiers", output)
        self.assertLess(output.index("Widget"), output.index("caption"))

    def test_sections_are_grouped_and_long_declarations_are_split(self) -> None:
        graph = graph_with_widget()
        long_declaration = "public func configure(" + ", ".join(
            "argument{}: String".format(i) for i in range(8)
        ) + ") -> Widget"
        graph["symbols"].append(
            make_symbol(
                "s:Widget.configure",
                "Widget.configure",
                "method",
                "Sources/FixtureKit/Widget.swift",
                "Configures the widget.",
                long_declaration,
            )
        )
        graph["relationships"].append(
            {"source": "s:Widget.configure", "target": "s:Widget", "kind": "memberOf"}
        )
        self.write_graph(graph)
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        self.assertIn("### Properties", output)
        self.assertIn("### Functions", output)
        self.assertIn("#### caption", output)
        self.assertIn("#### configure", output)
        declaration_lines = [line for line in output.splitlines() if "argument" in line]
        self.assertTrue(declaration_lines)
        self.assertTrue(all(len(line) <= 100 for line in declaration_lines), declaration_lines)

    def test_api_generation_is_deterministic(self) -> None:
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output_path = self.root / "docs" / "api" / "Controls.md"
        first = output_path.read_bytes()
        graph = graph_with_widget()
        graph["symbols"].reverse()
        graph["relationships"].reverse()
        self.write_graph(graph)
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        self.assertEqual(output_path.read_bytes(), first)

    def test_symbols_are_placed_by_configured_source_file(self) -> None:
        self.write_graph(graph_with_widget(include_external=True))
        self.config["pages"].append(
            {"page": "Extras", "title": "Extras", "files": ["Outside.swift"]}
        )
        self.write_config()
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        self.assertNotIn("Outside", output)
        extras = (self.root / "docs" / "api" / "Extras.md").read_text(encoding="utf-8")
        self.assertIn("Outside", extras)

    def test_missing_public_comment_is_an_error(self) -> None:
        self.write_graph(graph_with_widget(widget_comment=None))
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        self.assertTrue("Widget" in stdout + stderr)
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertTrue("Widget" in output)

    def test_missing_configured_source_page_is_an_api_error(self) -> None:
        self.write_graph(graph_with_widget(include_external=True))
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertNotEqual(result, 0)
        self.assertIn("Outside.swift", stdout + stderr)

    def test_boilerplate_symbols_are_removed_and_comment_body_is_preserved(self) -> None:
        self.config["boilerplate"] = ["Widget.caption"]
        self.write_config()
        self.write_graph(
            graph_with_widget(
                widget_comment=(
                    "A public widget.\n\nGenerated API reference boilerplate.\n\n"
                    "The body describes how this widget is used."
                )
            )
        )
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        self.assertIn("#### caption", output)
        self.assertNotIn("The visible caption.", output)
        self.assertIn("The body describes how this widget is used.", output)

    def test_configured_symbols_are_excluded_and_implementation_bodies_do_not_leak(self) -> None:
        self.config["exclude"] = ["caption"]
        self.write_config()
        self.source.write_text(
            self.source.read_text(encoding="utf-8")
            + '\nprivate func internalBody() { print("implementation body sentinel") }\n',
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        self.assertNotIn("caption", output)
        self.assertNotIn("implementation body sentinel", output)

    def test_docc_links_resolve_and_unknown_references_fall_back_to_code(self) -> None:
        graph = graph_with_widget()
        caption = next(symbol for symbol in graph["symbols"] if symbol["identifier"]["precise"] == "s:Widget.caption")
        caption["docComment"] = {
            "lines": [{"text": "See ``Widget``. Unknown target: ``Unknown.Symbol``."}]
        }
        self.write_graph(graph)
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        self.assertTrue(
            "[Widget](#widget)" in output or "[Widget](Controls.md#widget)" in output
        )
        self.assertIn("`Unknown.Symbol`", output)

    def test_parameter_returns_and_throws_fields_render_as_markdown(self) -> None:
        graph = graph_with_widget()
        glow = next(symbol for symbol in graph["symbols"] if symbol["identifier"]["precise"] == "s:Widget.glow")
        glow["docComment"] = {
            "lines": [
                {"text": "- Parameter color: The tint to apply."},
                {"text": "- Parameter radius: The blur radius."},
                {"text": "- Returns: A view with the glow applied."},
                {"text": "- Throws: An error if the radius is invalid."},
            ]
        }
        self.write_graph(graph)
        result, stdout, stderr = self.run_cli(
            "api", "--symbol-graphs", str(self.graph_dir)
        )
        self.assertEqual(result, 0, stdout + stderr)
        output = (self.root / "docs" / "api" / "Controls.md").read_text(encoding="utf-8")
        for expected in (
            "`color`: The tint to apply.",
            "`radius`: The blur radius.",
            "**Returns:** A view with the glow applied.",
            "**Throws:** An error if the radius is invalid.",
        ):
            self.assertIn(expected, output)


class SnippetTests(DocsCLITestCase):
    def test_marked_source_is_inserted_as_a_swift_fence(self) -> None:
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        output = self.guide_path.read_text(encoding="utf-8")
        self.assertIn("```swift", output)
        self.assertIn('return "from source marker"', output)
        self.assertIn("```", output)
        self.assertIn("<!-- snippet: basics -->", output)
        japanese_output = self.japanese_guide.read_text(encoding="utf-8")
        self.assertIn('return "from source marker"', japanese_output)

    def test_nested_snippet_markers_are_extracted(self) -> None:
        self.example_source.write_text(
            "// docs:begin outer\n"
            "let outer = 1\n"
            "// docs:begin inner\n"
            "let inner = 2\n"
            "// docs:end inner\n"
            "let after = 3\n"
            "// docs:end outer\n",
            encoding="utf-8",
        )
        self.guide_path.write_text(
            "# Guide\n\n<!-- snippet: outer -->\n\n<!-- snippet: inner -->\n",
            encoding="utf-8",
        )
        self.japanese_guide.write_text(
            "# ガイド\n\n<!-- snippet: outer -->\n\n<!-- snippet: inner -->\n",
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        output = self.guide_path.read_text(encoding="utf-8")
        self.assertIn("let outer = 1", output)
        self.assertIn("let inner = 2", output)
        self.assertIn("let after = 3", output)

    def test_overlapping_snippet_markers_are_extracted(self) -> None:
        self.example_source.write_text(
            "// docs:begin first\n"
            "let first = 1\n"
            "// docs:begin second\n"
            "let second = 2\n"
            "// docs:end first\n"
            "let between = 3\n"
            "// docs:end second\n",
            encoding="utf-8",
        )
        self.guide_path.write_text(
            "<!-- snippet: second -->\n\n<!-- snippet: first -->\n", encoding="utf-8"
        )
        self.japanese_guide.write_text(
            "<!-- snippet: second -->\n\n<!-- snippet: first -->\n", encoding="utf-8"
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        output = self.guide_path.read_text(encoding="utf-8")
        self.assertIn("let first = 1", output)
        self.assertIn("let second = 2", output)
        self.assertIn("let between = 3", output)
        self.assertLess(output.index("let second = 2"), output.index("let first = 1"))

    def test_missing_or_unclosed_snippet_markers_are_errors(self) -> None:
        self.example_source.write_text("// docs:begin basics\nlet x = 1\n", encoding="utf-8")
        result, stdout, stderr = self.run_cli("snippets")
        self.assertNotEqual(result, 0)
        self.assertTrue(stdout + stderr)

    def test_unknown_snippet_placeholder_is_an_error(self) -> None:
        self.guide_path.write_text("# Guide\n\n<!-- snippet: unknown -->\n", encoding="utf-8")
        result, stdout, stderr = self.run_cli("snippets")
        self.assertNotEqual(result, 0)
        self.assertIn("unknown", stdout + stderr)

    def test_duplicate_and_unused_source_snippets_are_errors(self) -> None:
        self.example_source.write_text(
            "// docs:begin basics\nlet first = 1\n// docs:end basics\n"
            "// docs:begin basics\nlet second = 2\n// docs:end basics\n"
            "// docs:begin unused\nlet unused = 3\n// docs:end unused\n",
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertNotEqual(result, 0)
        self.assertTrue("basics" in stdout + stderr or "unused" in stdout + stderr)

    def test_snippets_follow_placeholder_order_when_reversed(self) -> None:
        self.example_source.write_text(
            "// docs:begin alpha\nlet alpha = 1\n// docs:end alpha\n"
            "// docs:begin beta\nlet beta = 2\n// docs:end beta\n",
            encoding="utf-8",
        )
        self.guide_path.write_text(
            "<!-- snippet: beta -->\n\n<!-- snippet: alpha -->\n", encoding="utf-8"
        )
        self.japanese_guide.write_text(
            "<!-- snippet: beta -->\n\n<!-- snippet: alpha -->\n", encoding="utf-8"
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        output = self.guide_path.read_text(encoding="utf-8")
        self.assertLess(output.index("let beta = 2"), output.index("let alpha = 1"))


class CheckTests(DocsCLITestCase):
    def test_stale_api_file_fails_check(self) -> None:
        self.generate_all()
        stale = self.root / "docs" / "api" / "Stale.md"
        stale.write_text("# Stale generated page\n", encoding="utf-8")
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("Stale.md", output)

    def test_source_only_snippet_change_fails_check(self) -> None:
        self.generate_all()
        self.example_source.write_text(
            self.example_source.read_text(encoding="utf-8").replace(
                "from source marker", "changed source without docs refresh"
            ),
            encoding="utf-8",
        )
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("Guide.md", output)

    def test_symbol_graph_only_change_fails_check(self) -> None:
        self.generate_all()
        self.write_graph(
            graph_with_widget(declaration="public struct Widget: Sendable")
        )
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("Controls.md", output)

    def test_markdown_only_change_fails_check(self) -> None:
        self.generate_all()
        api_path = self.root / "docs" / "api" / "Controls.md"
        api_path.write_text(
            api_path.read_text(encoding="utf-8") + "\nManual edit without source change.\n",
            encoding="utf-8",
        )
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("Controls.md", output)

    def test_japanese_anchor_links_and_fenced_links_are_checked_correctly(self) -> None:
        self.generate_all()
        page = self.guide_path
        page.write_text(
            "# Guide\n\n## 日本語\n\n## 日本語\n\n"
            "[first](#日本語) [second](#日本語-1)\n\n"
            "```md\n[ignored](missing-page.md#missing)\n```\n\n"
            "<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        self.japanese_guide.write_text(
            "# ガイド\n\n## 日本語\n\n## 日本語\n\n<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        # The placeholder is expanded again so the only hand-written changes are valid links.
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        result, output = self.check()
        self.assertEqual(result, 0, output)

    def test_broken_local_links_and_missing_anchors_fail_check(self) -> None:
        self.generate_all()
        self.guide_path.write_text(
            "# Guide\n\n## 日本語\n\n[missing](./absent.md) [anchor](#なし)\n",
            encoding="utf-8",
        )
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertTrue("absent.md" in output or "なし" in output)

    def test_image_file_limit_and_total_limit_are_enforced(self) -> None:
        self.generate_all()
        image_dir = self.root / "docs" / "images"
        image_dir.mkdir(parents=True)
        (image_dir / "one.png").write_bytes(b"123456")
        (image_dir / "two.png").write_bytes(b"abcdef")
        self.guide_path.write_text(
            "# Guide\n\n![one](../images/one.png)\n\n![two](../images/two.png)\n\n"
            "<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        self.japanese_guide.write_text(
            "# ガイド\n\n## 例\n\n![one](../../images/one.png)\n\n"
            "![two](../../images/two.png)\n\n<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        self.config["image_limits"] = {"file_bytes": 5, "total_bytes": 10}
        self.write_config()
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("one.png", output)

    def test_unused_images_fail_check(self) -> None:
        self.generate_all()
        image_dir = self.root / "docs" / "images"
        image_dir.mkdir(parents=True)
        (image_dir / "unused.png").write_bytes(b"pixels")
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("unused.png", output)

    def test_translation_heading_parity_is_required(self) -> None:
        self.generate_all()
        self.japanese_guide.write_text("# ガイド\n", encoding="utf-8")
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("Guide.md", output)

    def test_japanese_only_page_fails_translation_parity(self) -> None:
        self.generate_all()
        japanese_only = self.root / "docs" / "ja" / "guides" / "OnlyJapanese.md"
        japanese_only.write_text("# 日本語だけ\n", encoding="utf-8")
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("OnlyJapanese.md", output)

    def test_translation_snippet_order_must_match(self) -> None:
        self.generate_all()
        self.example_source.write_text(
            self.example_source.read_text(encoding="utf-8")
            + "\n// docs:begin extra\nlet extra = 2\n// docs:end extra\n",
            encoding="utf-8",
        )
        self.guide_path.write_text(
            "# Guide\n\n## Example\n\n<!-- snippet: basics -->\n\n"
            "<!-- snippet: extra -->\n",
            encoding="utf-8",
        )
        self.japanese_guide.write_text(
            "# ガイド\n\n## 例\n\n<!-- snippet: extra -->\n\n"
            "<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("snippet marker sequences differ", output)

    def test_translation_image_order_must_match(self) -> None:
        self.generate_all()
        image_dir = self.root / "docs" / "images"
        image_dir.mkdir(parents=True)
        (image_dir / "one.png").write_bytes(b"one")
        (image_dir / "two.png").write_bytes(b"two")
        self.guide_path.write_text(
            "# Guide\n\n## Example\n\n<!-- snippet: basics -->\n\n"
            "![one](../images/one.png)\n\n![two](../images/two.png)\n",
            encoding="utf-8",
        )
        self.japanese_guide.write_text(
            "# ガイド\n\n## 例\n\n<!-- snippet: basics -->\n\n"
            "![two](../../images/two.png)\n\n![one](../../images/one.png)\n",
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertIn("image sequences differ", output)

    def test_total_image_limit_is_independent_of_reference_order(self) -> None:
        self.generate_all()
        image_dir = self.root / "docs" / "images"
        image_dir.mkdir(parents=True)
        (image_dir / "one.png").write_bytes(b"123456")
        (image_dir / "two.png").write_bytes(b"abcdef")
        self.guide_path.write_text(
            "# Guide\n\n![two](../images/two.png)\n\n![one](../images/one.png)\n\n"
            "<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        self.japanese_guide.write_text(
            "# ガイド\n\n## 例\n\n![two](../../images/two.png)\n\n"
            "![one](../../images/one.png)\n\n<!-- snippet: basics -->\n",
            encoding="utf-8",
        )
        result, stdout, stderr = self.run_cli("snippets")
        self.assertEqual(result, 0, stdout + stderr)
        self.config["image_limits"] = {"file_bytes": 6, "total_bytes": 10}
        self.write_config()
        result, output = self.check()
        self.assertNotEqual(result, 0)
        self.assertTrue("total" in output.lower() or "10" in output)


class SymbolGraphTests(DocsCLITestCase):
    def dump(self, returncode: int, writes: bool, age: float = 0) -> Path:
        folder = self.root / ".build" / "arm64" / "symbolgraph"
        folder.mkdir(parents=True)
        graph = folder / "FixtureKit.symbols.json"

        def run(command: Any, **_: Any) -> subprocess.CompletedProcess:
            if writes:
                graph.write_text("{}", encoding="utf-8")
                os.utime(graph, (time.time() - age, time.time() - age))
            return subprocess.CompletedProcess(command, returncode, stdout=f"Files written to {folder}\n")

        with mock.patch.object(docs.subprocess, "run", run), contextlib.redirect_stderr(io.StringIO()):
            return docs.swift_symbol_graphs(self.root, "FixtureKit")

    def test_graph_of_the_module_is_enough_when_the_test_bundle_fails(self) -> None:
        self.assertEqual(self.dump(1, writes=True).name, "symbolgraph")

    def test_missing_graph_of_the_module_is_an_error(self) -> None:
        with self.assertRaisesRegex(ValueError, "FixtureKit"):
            self.dump(0, writes=False)

    def test_graph_left_by_an_earlier_run_is_an_error(self) -> None:
        with self.assertRaisesRegex(ValueError, "exit 1"):
            self.dump(1, writes=True, age=60)


if __name__ == "__main__":
    unittest.main()
