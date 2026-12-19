# -*- coding: utf-8 -*-
"""
Testes Unitários: Barreira Automática de Documentação ("Docs as Code" & Bilíngue).

Garante que a documentação do repositório permaneça 100% sincronizada com o código e nos dois idiomas (EN + PT-BR):
1. Nenhum arquivo em Docs/ (.md ou .pt-BR.md) fique órfão (indexado em Docs/README.md + README.md e Docs/README.pt-BR.md + README.pt-BR.md).
2. Todos os módulos, daemons, utilitários e arquivos de teste estejam listados na documentação principal.
3. Nenhum link Markdown relativo ou referência a imagem quebrada em README.md, README.pt-BR.md, AGENTS.md, tests/README*, config/ssl/README* ou Docs/**/*.md.
4. Todo arquivo .md e .pt-BR.md em Docs/ (e READMEs) possua um título # H1 válido.
5. Todas as variáveis de ambiente de configuração lidas no Compose e setup_umbrelos.sh estejam no config.env.example.
6. Todas as referências <!-- doc-ref: caminho/arquivo::simbolo --> apontem para arquivos e símbolos existentes.
7. Todas as flags CLI (--flag) do orquestrador principal (setup_umbrelos.sh) estejam documentadas em README.md e README.pt-BR.md.
8. Paridade bilíngue 1:1 (EN <-> PT-BR) validada via scripts/check-docs-i18n.sh.
"""

import ast
import glob
import os
import re
import subprocess
import unittest

ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
DOCS_DIR = os.path.join(ROOT_DIR, 'Docs')
README_MD = os.path.join(ROOT_DIR, 'README.md')
README_PT_MD = os.path.join(ROOT_DIR, 'README.pt-BR.md')
DOCS_README_MD = os.path.join(DOCS_DIR, 'README.md')
DOCS_README_PT_MD = os.path.join(DOCS_DIR, 'README.pt-BR.md')
AGENTS_MD = os.path.join(ROOT_DIR, 'AGENTS.md')
TEST_GUIDE_MD = os.path.join(DOCS_DIR, 'testes', 'suite_de_testes_e_integridade.md')
TESTS_README_MD = os.path.join(ROOT_DIR, 'tests', 'README.md')
TESTS_README_PT_MD = os.path.join(ROOT_DIR, 'tests', 'README.pt-BR.md')
SSL_README_MD = os.path.join(ROOT_DIR, 'config', 'ssl', 'README.md')
SSL_README_PT_MD = os.path.join(ROOT_DIR, 'config', 'ssl', 'README.pt-BR.md')
CONFIG_EXAMPLE = os.path.join(ROOT_DIR, 'config.env.example')
SETUP_SCRIPT = os.path.join(ROOT_DIR, 'setup_umbrelos.sh')
I18N_CHECK_SCRIPT = os.path.join(ROOT_DIR, 'scripts', 'check-docs-i18n.sh')


def _read_text(path):
    with open(path, 'r', encoding='utf-8') as f:
        return f.read()


def _symbol_exists_in_python(filepath, symbol):
    """Valida a existência de função, classe ou método em arquivo Python via AST."""
    tree = ast.parse(_read_text(filepath), filename=filepath)
    parts = symbol.split('.')
    if len(parts) == 1:
        target = parts[0]
        for node in ast.walk(tree):
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)) and node.name == target:
                return True
        return False
    # Class.method
    cls_name, method_name = parts[0], parts[1]
    for node in ast.walk(tree):
        if isinstance(node, ast.ClassDef) and node.name == cls_name:
            for item in node.body:
                if isinstance(item, (ast.FunctionDef, ast.AsyncFunctionDef)) and item.name == method_name:
                    return True
    return False


def _symbol_exists_in_code(filepath, symbol):
    """Valida a existência de símbolo via AST (Python) ou regex (Bash/outras linguagens)."""
    if filepath.endswith('.py'):
        return _symbol_exists_in_python(filepath, symbol)

    content = _read_text(filepath)
    escaped = re.escape(symbol)
    patterns = [
        rf'^\s*(?:function\s+)?{escaped}\s*\(\s*\)\s*\{{?',  # Bash function
        rf'^\s*(?:pub\s+)?(?:async\s+)?(?:fn|struct|enum|trait|type)\s+{escaped}\b',  # Rust
        rf'^\s*(?:export\s+)?(?:async\s+)?(?:function|class|const|let)\s+{escaped}\b',  # JS/TS
    ]
    return any(re.search(pat, content, re.M) for pat in patterns)


class TestDocsAsCodeGovernance(unittest.TestCase):
    """Barreira automática de governança Docs as Code e Documentação Bilíngue."""

    def test_01_no_orphan_docs_files(self):
        """Nenhum arquivo .md ou .pt-BR.md em Docs/ pode ficar órfão nos respectivos índices."""
        docs_readme_en = _read_text(DOCS_README_MD)
        root_readme_en = _read_text(README_MD)
        docs_readme_pt = _read_text(DOCS_README_PT_MD)
        root_readme_pt = _read_text(README_PT_MD)
        doc_files = sorted(glob.glob(os.path.join(DOCS_DIR, '**', '*.md'), recursive=True))

        orphans_docs_en = []
        orphans_root_en = []
        orphans_docs_pt = []
        orphans_root_pt = []

        for doc_path in doc_files:
            rel_repo = os.path.relpath(doc_path, ROOT_DIR)
            rel_docs = os.path.relpath(doc_path, DOCS_DIR)
            basename = os.path.basename(doc_path)

            if rel_repo in (os.path.join('Docs', 'README.md'), os.path.join('Docs', 'README.pt-BR.md')):
                continue

            if doc_path.endswith('.pt-BR.md'):
                if rel_docs not in docs_readme_pt and basename not in docs_readme_pt:
                    orphans_docs_pt.append(rel_repo)
                if rel_repo not in root_readme_pt and rel_docs not in root_readme_pt and basename not in root_readme_pt:
                    orphans_root_pt.append(rel_repo)
            else:
                if rel_docs not in docs_readme_en and basename not in docs_readme_en:
                    orphans_docs_en.append(rel_repo)
                if rel_repo not in root_readme_en and rel_docs not in root_readme_en and basename not in root_readme_en:
                    orphans_root_en.append(rel_repo)

        self.assertEqual(
            orphans_docs_en, [],
            f"Arquivos EN em Docs/ órfãos (ausentes em Docs/README.md): {orphans_docs_en}"
        )
        self.assertEqual(
            orphans_root_en, [],
            f"Arquivos EN em Docs/ órfãos (ausentes em README.md): {orphans_root_en}"
        )
        self.assertEqual(
            orphans_docs_pt, [],
            f"Arquivos PT-BR em Docs/ órfãos (ausentes em Docs/README.pt-BR.md): {orphans_docs_pt}"
        )
        self.assertEqual(
            orphans_root_pt, [],
            f"Arquivos PT-BR em Docs/ órfãos (ausentes em README.pt-BR.md): {orphans_root_pt}"
        )

    def test_02_all_modules_scripts_and_tests_documented(self):
        """Todos os módulos, daemons, utilitários e testes devem estar listados na documentação principal."""
        root_readme = _read_text(README_MD)
        agents_md = _read_text(AGENTS_MD)
        test_guide = _read_text(TEST_GUIDE_MD)
        tests_readme = _read_text(TESTS_README_MD)

        main_docs = root_readme + "\n" + agents_md

        code_files = (
            [SETUP_SCRIPT]
            + sorted(glob.glob(os.path.join(ROOT_DIR, 'lib', '*.sh')))
            + sorted(glob.glob(os.path.join(ROOT_DIR, 'scripts', '**', '*.sh'), recursive=True))
        )
        missing_code = [
            os.path.relpath(p, ROOT_DIR)
            for p in code_files
            if os.path.basename(p) not in main_docs
        ]
        self.assertEqual(
            missing_code, [],
            f"Scripts/módulos não listados em README.md ou AGENTS.md: {missing_code}"
        )

        test_files = sorted(
            glob.glob(os.path.join(ROOT_DIR, 'tests', 'unit', 'test_*'))
            + glob.glob(os.path.join(ROOT_DIR, 'tests', 'integration', 'test_*'))
        )
        missing_tests = [
            os.path.relpath(p, ROOT_DIR)
            for p in test_files
            if os.path.basename(p) not in test_guide or os.path.basename(p) not in tests_readme
        ]
        self.assertEqual(
            missing_tests, [],
            f"Arquivos de teste ausentes em Docs/testes/suite_de_testes_e_integridade.md ou tests/README.md: {missing_tests}"
        )

    def test_03_no_broken_relative_markdown_links(self):
        """Não deve existir nenhum link Markdown relativo ou imagem quebrada em ambos os idiomas."""
        md_files = [
            README_MD, README_PT_MD, AGENTS_MD,
            TESTS_README_MD, TESTS_README_PT_MD,
            SSL_README_MD, SSL_README_PT_MD,
        ] + sorted(
            glob.glob(os.path.join(DOCS_DIR, '**', '*.md'), recursive=True)
        )
        link_re = re.compile(r'!?\[[^\]]*\]\(([^)]+)\)')
        broken = []

        for md_path in md_files:
            if not os.path.exists(md_path):
                continue
            rel_md = os.path.relpath(md_path, ROOT_DIR)
            in_code_block = False
            with open(md_path, 'r', encoding='utf-8') as f:
                for line_no, line in enumerate(f, 1):
                    if line.strip().startswith('```'):
                        in_code_block = not in_code_block
                        continue
                    if in_code_block:
                        continue
                    clean_line = re.sub(r'`[^`]*`', '', line)
                    for match in link_re.finditer(clean_line):
                        target = match.group(1).strip()
                        if target.startswith(('http://', 'https://', 'mailto:', '#', 'smb://', 'file://')):
                            continue
                        target_path = target.split('#')[0].split('?')[0]
                        if not target_path:
                            continue
                        resolved = os.path.normpath(os.path.join(os.path.dirname(md_path), target_path))
                        if not os.path.exists(resolved):
                            broken.append(f"{rel_md}:{line_no} -> ({target})")

        self.assertEqual(
            broken, [],
            "Links Markdown relativos ou imagens quebradas encontrados:\n  " + "\n  ".join(broken)
        )

    def test_04_all_docs_have_valid_h1_title(self):
        """Todo arquivo .md e .pt-BR.md em Docs/ (e READMEs) deve conter um título '# H1' válido."""
        doc_files = [README_MD, README_PT_MD] + sorted(
            glob.glob(os.path.join(DOCS_DIR, '**', '*.md'), recursive=True)
        )
        missing_h1 = []
        for doc_path in doc_files:
            if not re.search(r'^#\s+\S', _read_text(doc_path), re.M):
                missing_h1.append(os.path.relpath(doc_path, ROOT_DIR))

        self.assertEqual(
            missing_h1, [],
            f"Arquivos de documentação sem título '# H1' válido: {missing_h1}"
        )

    def test_05_config_env_vars_documented_in_example(self):
        """Todas as variáveis de ambiente lidas nos docker-compose.yml e setup_umbrelos.sh devem estar em config.env.example."""
        example_vars = set(re.findall(r'^([A-Z][A-Z0-9_]+)=', _read_text(CONFIG_EXAMPLE), re.M))

        required_vars = set()
        for compose_path in sorted(glob.glob(os.path.join(ROOT_DIR, 'compose', '**', 'docker-compose*.yml'), recursive=True)):
            content = _read_text(compose_path)
            for m in re.finditer(r'\$\{([A-Z][A-Z0-9_]+)(?:[:?=-][^}]*)?\}', content):
                required_vars.add(m.group(1))

        setup_content = _read_text(SETUP_SCRIPT)
        for m in re.finditer(r'\$\{?(ENABLE_[A-Z0-9_]+)\}?', setup_content):
            required_vars.add(m.group(1))

        missing = sorted(required_vars - example_vars)
        self.assertEqual(
            missing, [],
            f"Variáveis de configuração lidas no código mas ausentes em config.env.example: {missing}"
        )

    def test_06_doc_ref_markers_point_to_existing_symbols(self):
        """Todas as referências <!-- doc-ref: caminho/arquivo::simbolo --> devem apontar para arquivo e símbolo existentes."""
        md_files = [README_MD, README_PT_MD, AGENTS_MD] + sorted(
            glob.glob(os.path.join(DOCS_DIR, '**', '*.md'), recursive=True)
        )
        doc_ref_re = re.compile(r'<!--\s*doc-ref:\s*([^:\s]+)::([^\s]+)\s*-->')
        found_refs = 0
        invalid_refs = []

        for md_path in md_files:
            rel_md = os.path.relpath(md_path, ROOT_DIR)
            in_code_block = False
            with open(md_path, 'r', encoding='utf-8') as f:
                for line in f:
                    if line.strip().startswith('```'):
                        in_code_block = not in_code_block
                        continue
                    if in_code_block:
                        continue
                    clean_line = re.sub(r'`[^`]*`', '', line)
                    for match in doc_ref_re.finditer(clean_line):
                        found_refs += 1
                        ref_file, ref_symbol = match.group(1), match.group(2)
                        abs_ref = os.path.join(ROOT_DIR, ref_file)
                        if not os.path.isfile(abs_ref):
                            invalid_refs.append(f"{rel_md} -> arquivo inexistente: {ref_file}")
                        elif not _symbol_exists_in_code(abs_ref, ref_symbol):
                            invalid_refs.append(f"{rel_md} -> símbolo '{ref_symbol}' não encontrado em {ref_file}")

        self.assertGreater(found_refs, 0, "Deve existir ao menos uma referência <!-- doc-ref: ... --> nos guias de Docs/.")
        self.assertEqual(
            invalid_refs, [],
            "Referências doc-ref inválidas encontradas:\n  " + "\n  ".join(invalid_refs)
        )

    def test_07_cli_flags_documented_in_readme(self):
        """Todas as flags CLI (--flag) do orquestrador principal (setup_umbrelos.sh) devem estar documentadas em README.md e README.pt-BR.md."""
        setup_content = _read_text(SETUP_SCRIPT)
        root_readme_en = _read_text(README_MD)
        root_readme_pt = _read_text(README_PT_MD)

        flags = sorted(set(re.findall(r'==\s*"(--[a-zA-Z0-9_-]+)"', setup_content)))
        self.assertGreater(len(flags), 0, "setup_umbrelos.sh deve expor ao menos uma flag CLI (--all).")

        missing_en = [flag for flag in flags if flag not in root_readme_en]
        missing_pt = [flag for flag in flags if flag not in root_readme_pt]
        self.assertEqual(
            missing_en, [],
            f"Flags CLI de setup_umbrelos.sh não documentadas no README.md: {missing_en}"
        )
        self.assertEqual(
            missing_pt, [],
            f"Flags CLI de setup_umbrelos.sh não documentadas no README.pt-BR.md: {missing_pt}"
        )

    def test_08_bilingual_docs_i18n_parity(self):
        """Todo arquivo .md em inglês deve possuir par .pt-BR.md (e vice-versa) com seletor de idioma."""
        self.assertTrue(
            os.path.isfile(I18N_CHECK_SCRIPT),
            f"Script de validação bilíngue ausente: {I18N_CHECK_SCRIPT}"
        )
        proc = subprocess.run(
            [I18N_CHECK_SCRIPT],
            cwd=ROOT_DIR,
            capture_output=True,
            text=True,
        )
        self.assertEqual(
            proc.returncode, 0,
            f"scripts/check-docs-i18n.sh falhou:\nSTDOUT:\n{proc.stdout}\nSTDERR:\n{proc.stderr}"
        )


if __name__ == '__main__':
    unittest.main()
