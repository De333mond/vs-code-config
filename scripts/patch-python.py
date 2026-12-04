from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXTENSIONS = ROOT / ".extensions"

PATCHES = {
    "unittestadapter/pvsc_utils.py": [
        (
            "from typing import Dict, List, Literal, Optional, Tuple, TypedDict, Union",
            "from typing import Dict, List, Optional, Tuple, Union",
        ),
        (
            "from typing_extensions import NotRequired",
            "from typing_extensions import Literal, NotRequired, TypedDict",
        ),
    ],
    "vscode_pytest/__init__.py": [
        (
            "    Literal,\n    Protocol,\n    TypedDict,\n",
            "",
        ),
        (
            "\nimport pytest\n",
            "\nfrom typing_extensions import Literal, Protocol, TypedDict\n"
            "\nimport pytest\n",
        ),
    ],
}


def patch_file(path: Path, replacements: list[tuple[str, str]]) -> None:
    if not path.exists():
        print(f"[MISSING] {path}")
        return

    original = content = path.read_text()

    for old, new in replacements:
        if new and new in content:
            continue

        if old not in content:
            if new:
                print(f"[WARNING] Pattern not found: {path.name}: {old!r}")
            continue

        content = content.replace(old, new, 1)

    if content == original:
        print(f"[UNCHANGED] {path.name}")
        return

    path.write_text(content)
    print(f"[PATCHED] {path.name}")


def main() -> None:
    extensions = sorted(EXTENSIONS.glob("ms-python.python-*"))

    if not extensions:
        raise SystemExit("Python extension not found")

    for extension in extensions:
        print(f"\n{extension.name}")

        for filename, replacements in PATCHES.items():
            patch_file(
                extension / "python_files" / filename,
                replacements,
            )


if __name__ == "__main__":
    main()
