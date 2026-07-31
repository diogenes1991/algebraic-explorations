"""
form_io.py — reusable library for running FORM and parsing its output.

Pattern: Python harness, FORM heavy lifter. This module handles the IO
bridge so each project just calls run_form() and inspects the result.
Parsing of a specific driver's #message vocabulary (e.g. which fields a
particular .frm prints) is that driver's concern, not this library's —
see parse_messages() for the one generic hook into #message output.
"""
from __future__ import annotations

import re
import subprocess
from dataclasses import dataclass
from pathlib import Path
from typing import Optional


@dataclass
class FormResult:
    returncode: int
    output: str


def run_form(
    frm_file: str,
    defines: Optional[dict] = None,
    cwd: Optional[str] = None,
) -> FormResult:
    cmd = ["form"]
    for k, v in (defines or {}).items():
        cmd += ["-d", f"{k}={v}"]
    cmd.append(frm_file)
    proc = subprocess.run(
        cmd, capture_output=True, text=True, cwd=cwd, timeout=30
    )
    output = proc.stdout + proc.stderr
    return FormResult(returncode=proc.returncode, output=output)


def parse_messages(output: str) -> list[str]:
    """FORM prefixes each #message line with '~~~' in the transcript; strip
    it and return the message bodies, one per line, in order."""
    return re.findall(r"^~~~(.*)$", output, re.MULTILINE)


def parse_form_poly(s: str) -> dict[int, int]:
    """Parse a FORM polynomial string like '1-q+q^3' into {power: coeff}."""
    result = {}
    s = s.strip()
    if not s or s == "0":
        return result
    # split into signed terms: insert '+' before '-' for splitting
    # but preserve leading minus
    tokens = re.findall(r"[+-]?[^+-]+", s)
    for tok in tokens:
        tok = tok.strip()
        if not tok:
            continue
        m = re.match(r"^([+-]?\d*)\*?q\^(\d+)$", tok)
        if m:
            c = m.group(1)
            coeff = 1 if c in ("", "+") else (-1 if c == "-" else int(c))
            result[int(m.group(2))] = coeff
            continue
        m = re.match(r"^([+-]?\d*)\*?q$", tok)
        if m:
            c = m.group(1)
            coeff = 1 if c in ("", "+") else (-1 if c == "-" else int(c))
            result[1] = coeff
            continue
        # constant term
        result[0] = int(tok)
    return result
