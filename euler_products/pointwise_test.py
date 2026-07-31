"""
pointwise_test.py — E2E tests for pointwise_transformer.frm

Two endpoints:
  - One (simple, finite product) — "ours"
  - Pow(Phi,-1) (Mathar's 1/φ case) — known shift sequence
Plus a pole-detection test for Phi.

Run:  python3 -m pytest pointwise_test.py -v
"""
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "src" / "py"))

from form_io import run_form, parse_messages, parse_form_poly

FRM = "pointwise_transformer.frm"
CWD = str(Path(__file__).resolve().parent)


@dataclass
class PointwiseResult:
    """pointwise_transformer.frm's specific #message vocabulary, parsed on
    top of form_io's generic run_form()/parse_messages()."""

    returncode: int
    output: str
    num: str = None
    den: str = None
    shifts: list = field(default_factory=list)
    converged: bool = False
    pole: bool = False


def run_pointwise(defines: dict) -> PointwiseResult:
    r = run_form(FRM, defines=defines, cwd=CWD)
    num = den = None
    shifts = []
    converged = pole = False
    for msg in parse_messages(r.output):
        if msg.startswith("NUM = "):
            num = msg[len("NUM = ") :].strip()
        elif msg.startswith("DEN = "):
            den = msg[len("DEN = ") :].strip()
        elif (m := re.match(r"shift \d+: k=(\d+) c=([+-]?\d+)", msg)):
            shifts.append((int(m.group(1)), int(m.group(2))))
        elif "converged" in msg:
            converged = True
        elif "undefined" in msg:
            pole = True
    return PointwiseResult(r.returncode, r.output, num, den, shifts, converged, pole)


def test_one():
    r = run_pointwise({"FUNC": "One"})
    assert r.returncode == 0, r.output

    assert r.num == "1"
    assert r.den == "1-q"
    assert r.shifts == [(1, 1)]
    assert r.converged

    assert parse_form_poly(r.num) == {0: 1}
    assert parse_form_poly(r.den) == {0: 1, 1: -1}


def test_invphi():
    r = run_pointwise({"FUNC": "Pow(Phi,-1)", "ORDER": "12"})
    assert r.returncode == 0, r.output

    assert r.num == "1-q+q^3"
    assert r.den == "1-q-q^2+q^3"

    assert parse_form_poly(r.num) == {0: 1, 1: -1, 3: 1}
    assert parse_form_poly(r.den) == {0: 1, 1: -1, 2: -1, 3: 1}

    expected_shifts = [
        (2, 1), (3, 1), (4, 1), (5, 1),
        (8, -1), (9, -1), (10, -1),
        (13, 1), (14, 1),
    ]
    assert r.shifts[:9] == expected_shifts
    assert not r.converged


def test_phi_pole():
    r = run_pointwise({"FUNC": "Phi"})
    assert r.pole
    assert r.num == "0"
    assert r.den == "0"
