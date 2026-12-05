"""Testes unitários de versionamento SemVer (VERSION)."""

import re
import subprocess
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
VERSION_FILE = REPO_ROOT / "VERSION"
SEMVER_RE = re.compile(r"^\d+\.\d+\.\d+$")


class TestVersioning(unittest.TestCase):
    """Valida a existência, o formato SemVer e a atualização do arquivo VERSION."""

    def test_01_version_file_exists_and_is_semver(self) -> None:
        """Verifica se VERSION existe na raiz e segue o formato X.Y.Z."""
        self.assertTrue(VERSION_FILE.is_file(), "Arquivo VERSION não encontrado na raiz do projeto.")
        content = VERSION_FILE.read_text(encoding="utf-8").strip()
        self.assertRegex(
            content,
            SEMVER_RE,
            f"VERSION deve seguir o formato SemVer X.Y.Z (encontrado: {content!r}).",
        )

    def test_02_functional_changes_require_version_bump(self) -> None:
        """Exige atualização de VERSION quando há alterações funcionais no working tree."""
        result = subprocess.run(
            ["git", "status", "--porcelain"],
            cwd=REPO_ROOT,
            capture_output=True,
            text=True,
            check=False,
        )
        if result.returncode != 0:
            self.skipTest("git status indisponível neste ambiente.")

        changed_files = []
        version_changed = False
        for line in result.stdout.splitlines():
            if not line.strip():
                continue
            path = line[3:].strip().split(" -> ")[-1]
            if path == "VERSION":
                version_changed = True
            elif not (
                path in {"LICENSE", "AGENTS.md", "README.md", ".gitignore"}
                or path.startswith(("Docs/", "tests/"))
            ):
                changed_files.append(path)

        if changed_files:
            self.assertTrue(
                version_changed,
                f"Alterações funcionais detectadas ({', '.join(changed_files)}) sem atualização em VERSION.",
            )


if __name__ == "__main__":
    unittest.main()
