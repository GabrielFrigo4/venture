#!/usr/bin/env python3
# ----------------------------------------------------------------
# Test: Venture Template Scaffold Smoke Suite
# ----------------------------------------------------------------
"""Smoke tests verifying Venture/Template invariants and domain files."""

from __future__ import annotations

import os
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class VentureTemplateSmokeTests(unittest.TestCase):
    """Validate required Venture scaffold files, CI guards, and markers."""

    def test_ci_workflow_installs_pyyaml(self) -> None:
        """Verify GitHub Actions workflow ensures python3-yaml before audit."""
        ci_yml = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
        self.assertIn("python3-yaml", ci_yml)

    def test_audit_ci_fails_closed_in_ci_without_pyyaml(self) -> None:
        """Verify audit/ci.py exits non-zero when PyYAML is missing in CI."""
        script = (
            "import builtins, os, runpy, sys\n"
            "real_import = builtins.__import__\n"
            "def block_yaml(name, *args, **kwargs):\n"
            "    if name == 'yaml':\n"
            "        raise ImportError('blocked for test')\n"
            "    return real_import(name, *args, **kwargs)\n"
            "builtins.__import__ = block_yaml\n"
            "sys.argv = ['ci.py', '--root', r'" + str(ROOT) + "']\n"
            "runpy.run_path(r'" + str(ROOT / ".scripts" / "audit" / "ci.py") + "', run_name='__main__')\n"
        )
        env = dict(os.environ)
        env["CI"] = "true"
        env["GITHUB_ACTIONS"] = "true"
        res = subprocess.run(
            [sys.executable, "-B", "-c", script],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            env=env,
        )
        self.assertEqual(res.returncode, 1, msg=res.stdout + res.stderr)
        self.assertIn("PyYAML", res.stderr)

    def test_template_placeholders_present(self) -> None:
        """Verify README.md and TODO.md preserve {{PROJECT_NAME}} marker."""
        readme = (ROOT / "README.md").read_text(encoding="utf-8")
        todo = (ROOT / "TODO.md").read_text(encoding="utf-8")
        self.assertIn("{{PROJECT_NAME}}", readme)
        self.assertIn("{{PROJECT_DESCRIPTION}}", readme)
        self.assertIn("{{PROJECT_NAME}}", todo)
        self.assertEqual(len(todo.splitlines()), 3)

    def test_init_sh_avoids_sed_in_place(self) -> None:
        """Verify init.sh does not rely on non-portable sed -i."""
        init_sh = (ROOT / "init.sh").read_text(encoding="utf-8")
        self.assertNotIn("sed -i", init_sh)

    def test_domain_artifacts_exist(self) -> None:
        """Verify Venture domain rule, ADR template, and proprietary license example."""
        domain_rule = ROOT / ".agents" / "rules" / "venture-domain.md"
        adr_tpl = ROOT / "docs" / "adr" / "0000-template.md"
        lic_example = ROOT / "LICENSE.proprietary.example"

        self.assertTrue(domain_rule.is_file())
        self.assertTrue(adr_tpl.is_file())
        self.assertTrue(lic_example.is_file())

        rule_lines = domain_rule.read_text(encoding="utf-8").splitlines()
        self.assertGreaterEqual(len(rule_lines), 30)
        self.assertLessEqual(len(rule_lines), 60)
        self.assertIn("All rights reserved", lic_example.read_text(encoding="utf-8"))
        self.assertIn("{{PROJECT_NAME}}", lic_example.read_text(encoding="utf-8"))
        for heading in ("## Contexto", "## Decisão", "## Alternativas", "## Consequências"):
            self.assertIn(heading, adr_tpl.read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
