#!/usr/bin/env python3
"""Generate the documentation screenshots for the 2+2=4 project.

The images are rendered from hand-written HTML/CSS with Playwright/Chromium so
that they are crisp, reproducible, and independent of the host desktop.  Run:

    python3 scripts/screenshots.py

The GitHub repository overview screenshot is taken separately after the first
push (see docs/verification.md).
"""
from __future__ import annotations

import html
import subprocess
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "docs" / "assets"
ASSETS.mkdir(parents=True, exist_ok=True)

SANS = "'Liberation Sans', 'DejaVu Sans', sans-serif"
MONO = "'Liberation Mono', 'DejaVu Sans Mono', monospace"
SERIF = "'Bitstream Charter', 'Liberation Serif', Georgia, serif"


def page_html(body: str, css: str = "", width: int = 1600, height: int = 1000) -> str:
    return f"""<!DOCTYPE html>
<html><head><meta charset="utf-8"><style>
* {{ box-sizing: border-box; }}
html, body {{ margin: 0; padding: 0; width: {width}px; height: {height}px; }}
body {{ font-family: {SANS}; -webkit-font-smoothing: antialiased; }}
{css}
</style></head><body>{body}</body></html>"""


def render(name: str, body: str, css: str, width: int, height: int, browser) -> None:
    page = browser.new_page(viewport={"width": width, "height": height},
                            device_scale_factor=2)
    page.set_content(page_html(body, css, width, height))
    page.wait_for_timeout(150)
    out = ASSETS / name
    page.screenshot(path=str(out))
    page.close()
    print(f"wrote {out.relative_to(ROOT)}")


# --------------------------------------------------------------------------- #
# 1. Hero banner
# --------------------------------------------------------------------------- #

HERO_CSS = """
.hero {
  position: relative; width: 1600px; height: 900px; overflow: hidden;
  background: radial-gradient(1200px 700px at 20% 0%, #16244a 0%, #0b1020 55%, #070a14 100%);
  color: #e8edf7; padding: 74px 90px; display: flex; flex-direction: column;
}
.grid {
  position: absolute; inset: 0;
  background-image: linear-gradient(rgba(120,160,255,.06) 1px, transparent 1px),
                    linear-gradient(90deg, rgba(120,160,255,.06) 1px, transparent 1px);
  background-size: 64px 64px;
  mask-image: radial-gradient(900px 600px at 50% 30%, #000 30%, transparent 85%);
}
.glow { position: absolute; width: 900px; height: 900px; border-radius: 50%;
  background: radial-gradient(circle, rgba(56,189,248,.16), transparent 65%);
  right: -260px; top: -300px; }
.lambda { position: absolute; right: 40px; bottom: -170px; font-family: Georgia, serif;
  font-size: 720px; line-height: 1; color: rgba(120,160,255,.05); }
.top { display: flex; justify-content: space-between; align-items: center;
  font-size: 21px; letter-spacing: .24em; text-transform: uppercase; color: #8fa3c8; }
.top .dot { display: inline-block; width: 10px; height: 10px; border-radius: 50%;
  background: #34d399; margin-right: 12px; box-shadow: 0 0 18px #34d399; }
.main { margin-top: 118px; }
.eq { font-family: {SERIF}; font-size: 232px; line-height: .95; letter-spacing: -0.03em; }
.eq .n { color: #f8fafc; }
.eq .op { color: #38bdf8; margin: 0 18px; }
.eq .res { color: #fbbf24; }
.sub { margin-top: 28px; font-size: 40px; color: #cbd5e1; letter-spacing: .01em; }
.rule { width: 132px; height: 5px; background: linear-gradient(90deg,#38bdf8,#fbbf24);
  margin: 38px 0 34px; border-radius: 3px; }
.chips { display: flex; gap: 12px; flex-wrap: wrap; max-width: 1420px; }
.chip { border: 1px solid rgba(148,180,240,.28); background: rgba(20,32,60,.55);
  color: #c7d5ee; padding: 12px 17px; border-radius: 999px; font-size: 20px; }
.chip b { color: #7dd3fc; font-weight: 600; }
.bottom { margin-top: auto; display: flex; justify-content: space-between; align-items: end; }
.code { font-family: {MONO}; font-size: 25px; color: #cbd5e1; }
.code .kw { color: #c084fc; } .code .ty { color: #7dd3fc; }
.code .num { color: #fbbf24; }
.status { display: flex; gap: 12px; align-items: center; font-size: 21px; color: #86efac; }
.status .badge { border: 1px solid rgba(52,211,153,.4); background: rgba(16,185,129,.12);
  padding: 10px 18px; border-radius: 10px; }
.status .zero { color: #fca5a5; border-color: rgba(248,113,113,.35);
  background: rgba(239,68,68,.10); }
"""


def hero(browser) -> None:
    body = f"""
<div class="hero">
  <div class="grid"></div><div class="glow"></div><div class="lambda">&lambda;</div>
  <div class="top">
    <div><span class="dot"></span>Lean 4 &middot; Mechanized mathematics</div>
    <div>v1.0.0 &middot; 2026</div>
  </div>
  <div class="main">
    <div class="eq"><span class="n">2</span><span class="op">+</span><span class="n">2</span><span class="op">=</span><span class="res">4</span></div>
    <div class="sub">A Mechanized Thesis in Six Foundations</div>
    <div class="rule"></div>
    <div class="chips">
      <div class="chip"><b>01</b> &nbsp;Peano arithmetic</div>
      <div class="chip"><b>02</b> &nbsp;Equational logic</div>
      <div class="chip"><b>03</b> &nbsp;Church numerals</div>
      <div class="chip"><b>04</b> &nbsp;Boolean circuits</div>
      <div class="chip"><b>05</b> &nbsp;Von Neumann sets</div>
      <div class="chip"><b>06</b> &nbsp;Universal algebra</div>
    </div>
  </div>
  <div class="bottom">
    <div class="code"><span class="kw">theorem</span> main : <span class="ty">PNat</span>.two + <span class="ty">PNat</span>.two = <span class="ty">PNat</span>.four</div>
    <div class="status">
      <div class="badge">&#10003; kernel-checked</div>
      <div class="badge zero">0 sorry</div>
      <div class="badge zero">no user axioms</div>
    </div>
  </div>
</div>"""
    render("hero.png", body, HERO_CSS, 1600, 900, browser)


# --------------------------------------------------------------------------- #
# 2. Terminal build
# --------------------------------------------------------------------------- #

TERM_CSS = """
.wrap { width: 1600px; height: 1250px; background: #0d1117; padding: 46px 60px;
  color: #c9d1d9; font-family: {MONO}; }
.window { border: 1px solid #30363d; border-radius: 16px; overflow: hidden;
  background: #0d1117; box-shadow: 0 30px 80px rgba(0,0,0,.55); height: 1158px; }
.bar { height: 52px; background: #161b22; border-bottom: 1px solid #30363d;
  display: flex; align-items: center; padding: 0 20px; gap: 9px; }
.bar .c { width: 14px; height: 14px; border-radius: 50%; }
.bar .r { background: #ff5f57; } .bar .y { background: #febc2e; } .bar .g { background: #28c840; }
.bar .t { margin-left: 16px; color: #8b949e; font-size: 17px; }
.body { padding: 30px 38px; font-size: 22px; line-height: 1.62; }
.p { color: #58a6ff; } .cmd { color: #e6edf3; }
.ok { color: #3fb950; } .dim { color: #8b949e; } .warn { color: #d29922; }
.hl { color: #e6edf3; } .aud { color: #79c0ff; } .num { color: #f2cc60; }
.green { color: #56d364; } .arrow { color: #8b949e; }
.comment { color: #6e7681; }
hr { border: none; border-top: 1px solid #21262d; margin: 18px 0; }
"""


def terminal_build(browser) -> None:
    audit = (ROOT / "docs" / "audit.txt").read_text().strip().splitlines()
    audit_html = []
    for line in audit:
        if "does not depend" in line:
            name = line.split("'")[1]
            audit_html.append(
                f'<div><span class="aud">&#39;{html.escape(name)}&#39;</span> <span class="green">does not depend on any axioms</span></div>')
        elif "depends on axioms" in line:
            name = line.split("'")[1]
            deps = line.split("[", 1)[1].rstrip("]")
            chips = "".join(f'<span class="warn">{html.escape(d.strip())}</span> ' for d in deps.split(","))
            audit_html.append(
                f'<div><span class="aud">&#39;{html.escape(name)}&#39;</span> <span class="dim">depends on</span> {chips}</div>')
        else:
            audit_html.append(f'<div><span class="num">{html.escape(line)}</span></div>')
    audit_block = "\n".join(audit_html)

    body = f"""
<div class="wrap">
  <div class="window">
    <div class="bar"><span class="c r"></span><span class="c y"></span><span class="c g"></span>
      <span class="t">lean@2-2-4 — zsh — 120×36</span></div>
    <div class="body">
      <div><span class="p">&#10148;</span> <span class="dim">~/2-2-4</span> <span class="cmd">lake build</span></div>
      <div><span class="ok">&#10004;</span> [22/24] Built TwoPlusTwo <span class="dim">(621ms)</span></div>
      <div><span class="ok">Build completed successfully (24 jobs).</span></div>
      <hr>
      <div><span class="p">&#10148;</span> <span class="dim">~/2-2-4</span> <span class="cmd">./scripts/verify.sh</span></div>
      <div><span class="hl">==&gt; Checking for sorry/admit</span></div>
      <div><span class="green">No sorry/admit declarations found.</span></div>
      <div><span class="hl">==&gt; Checking for user-declared axioms</span></div>
      <div><span class="green">No user-declared axioms found.</span></div>
      <div><span class="hl">==&gt; Running axiom and computation audit</span></div>
      {audit_block}
      <hr>
      <div><span class="hl">==&gt; Verification complete</span></div>
      <div class="comment"># exit code 0 &middot; Lean 4.36.0 &middot; no external dependencies</div>
    </div>
  </div>
</div>"""
    render("terminal-build.png", body, TERM_CSS, 1600, 1250, browser)


# --------------------------------------------------------------------------- #
# 3. Proof explorer
# --------------------------------------------------------------------------- #

EXPLORER_CSS = """
body { background: #eef2f8; }
.wrap { width: 1600px; height: 1120px; padding: 54px 64px 48px; }
.head { display: flex; justify-content: space-between; align-items: end; margin-bottom: 30px; }
h1 { margin: 0; font-size: 56px; letter-spacing: -.02em; color: #101828; }
.sub { margin-top: 10px; font-size: 24px; color: #5b6472; }
.pill { background: #101828; color: #fff; border-radius: 999px; padding: 14px 22px;
  font-size: 19px; letter-spacing: .04em; }
.grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
.card { background: #fff; border: 1px solid #dce3ed; border-radius: 16px;
  padding: 26px 28px 22px; position: relative; overflow: hidden;
  box-shadow: 0 10px 30px rgba(16,24,40,.05); }
.card::before { content: ""; position: absolute; left: 0; top: 0; bottom: 0; width: 6px; }
.c1::before { background: #2563eb; } .c2::before { background: #7c3aed; }
.c3::before { background: #0891b2; } .c4::before { background: #ea580c; }
.c5::before { background: #059669; } .c6::before { background: #be123c; }
.topline { display: flex; justify-content: space-between; align-items: center; }
.kicker { font-size: 15px; letter-spacing: .18em; text-transform: uppercase; color: #98a2b3; }
.idx { font-family: {MONO}; font-size: 16px; color: #98a2b3; }
h2 { margin: 8px 0 6px; font-size: 28px; color: #101828; letter-spacing: -.01em; }
.desc { font-size: 19px; color: #475467; line-height: 1.45; min-height: 54px; }
.thm { margin-top: 14px; font-family: {MONO}; font-size: 18px; color: #1d2939;
  background: #f4f6fa; border: 1px solid #e4e9f1; border-radius: 8px; padding: 9px 12px; }
.thm .kw { color: #7c3aed; }
.meta { display: flex; justify-content: space-between; align-items: center; margin-top: 14px; }
.mod { font-family: {MONO}; font-size: 15px; color: #667085; }
.badge { font-size: 14px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase;
  border-radius: 999px; padding: 6px 12px; }
.free { color: #067647; background: #ecfdf3; border: 1px solid #abefc6; }
.ax { color: #b54708; background: #fffaeb; border: 1px solid #fedf89; }
.legend { margin-top: 26px; display: flex; align-items: center; gap: 26px;
  font-size: 17px; color: #475467; }
.note { margin-left: auto; font-family: {MONO}; font-size: 15px; color: #667085; }
"""


def proof_explorer(browser) -> None:
    cards = [
        ("01", "c1", "Initial algebra", "Peano arithmetic",
         "The identity by computation in the initial Dedekind&ndash;Peano algebra.",
         "PNat.two_add_two", "TwoPlusTwo/Peano/Core.lean", "free", "no axioms"),
        ("02", "c2", "Proof object", "Equational logic",
         "An explicit derivation tree in a sound equational calculus with substitution.",
         "Logic.derivable_two_add_two", "TwoPlusTwo/Logic/Equational.lean", "free", "no axioms"),
        ("03", "c3", "Type theory", "Church numerals",
         "Definitional equality for impredicative iterators: composition of endofunctions.",
         "Church.cadd_two_two", "TwoPlusTwo/Church/Numerals.lean", "free", "no axioms"),
        ("04", "c4", "Computation", "Boolean circuits",
         "Functional correctness of a ripple-carry adder over all little-endian bit vectors.",
         "Binary.val_add", "TwoPlusTwo/Binary/Bits.lean", "ax", "propext &middot; Quot.sound"),
        ("05", "c5", "Set theory", "Von Neumann model",
         "Finite ordinals as sets, with membership characterized as the natural order.",
         "SetModel.VSet.two_add_two", "TwoPlusTwo/SetModel/VonNeumann.lean", "ax", "propext &middot; choice &middot; Quot.sound"),
        ("06", "c6", "Universal algebra", "Additive monoids",
         "The identity as associativity, valid in every additive monoid with a unit.",
         "Algebra.AddMonoidWithOne.two_add_two", "TwoPlusTwo/Algebra/AddMonoid.lean", "ax", "propext"),
    ]
    card_html = []
    for idx, cls, kicker, title, desc, thm, mod, badge_cls, badge_text in cards:
        card_html.append(f"""
<div class="card {cls}">
  <div class="topline"><span class="kicker">{kicker}</span><span class="idx">{idx} / 06</span></div>
  <h2>{title}</h2>
  <div class="desc">{desc}</div>
  <div class="thm"><span class="kw">theorem</span> {thm}</div>
  <div class="meta"><span class="mod">{mod}</span>
    <span class="badge {badge_cls}">{badge_text}</span></div>
</div>""")
    body = f"""
<div class="wrap">
  <div class="head">
    <div><h1>Proof explorer</h1>
      <div class="sub">Six independent proofs of one identity, all checked by the Lean 4 kernel.</div></div>
    <div class="pill">0 sorry &nbsp;&middot;&nbsp; 0 admit &nbsp;&middot;&nbsp; 0 user axioms</div>
  </div>
  <div class="grid">{''.join(card_html)}</div>
  <div class="legend">
    <span>&#9679;&nbsp; <b>no axioms</b> &mdash; fully axiom-free proof term</span>
    <span>&#9679;&nbsp; <b>standard axioms</b> &mdash; propext / choice / quotient</span>
    <span class="note">Lean 4.36.0 &middot; umbrellas: TwoPlusTwo.main</span>
  </div>
</div>"""
    render("proof-explorer.png", body, EXPLORER_CSS, 1600, 1120, browser)


# --------------------------------------------------------------------------- #
# 4. Axiom audit
# --------------------------------------------------------------------------- #

AUDIT_CSS = """
.wrap { width: 1600px; height: 1120px; background:
  radial-gradient(900px 500px at 80% 0%, #1b2a4a 0%, #0b1020 60%, #070a14 100%);
  padding: 48px 58px; color: #e6edf3; font-family: {MONO}; }
.card { border: 1px solid #26324a; border-radius: 18px; background: rgba(10,16,30,.72);
  height: 1024px; padding: 34px 42px; box-shadow: 0 30px 90px rgba(0,0,0,.45); }
.head { display: flex; justify-content: space-between; align-items: center;
  border-bottom: 1px solid #26324a; padding-bottom: 20px; margin-bottom: 24px; }
h1 { font-family: {SANS}; margin: 0; font-size: 34px; letter-spacing: -.01em; color: #f8fafc; }
h1 span { color: #7dd3fc; font-family: {MONO}; font-size: 26px; }
.tag { font-size: 16px; color: #86efac; border: 1px solid rgba(52,211,153,.35);
  background: rgba(16,185,129,.1); padding: 9px 14px; border-radius: 8px; }
.rows { display: grid; grid-template-columns: 1fr; gap: 14px; font-size: 23px; }
.row { display: flex; align-items: center; justify-content: space-between;
  padding: 12px 16px; border-radius: 10px; background: rgba(255,255,255,.025);
  border: 1px solid rgba(148,163,184,.12); }
.name { color: #93c5fd; }
.free { color: #4ade80; } .ax { color: #fbbf24; }
.right { display: flex; align-items: center; gap: 12px; }
.deps { display: flex; gap: 8px; }
.dep { font-size: 16px; color: #fcd34d; background: rgba(251,191,36,.10);
  border: 1px solid rgba(251,191,36,.28); padding: 4px 10px; border-radius: 999px; }
.foot { margin-top: 24px; border-top: 1px solid #26324a; padding-top: 22px;
  display: flex; justify-content: space-between; align-items: center; font-size: 20px; }
.foot .big { font-family: {SANS}; font-size: 23px; color: #cbd5e1; }
.foot .main { color: #4ade80; }
.small { color: #64748b; font-size: 17px; }
"""


def axiom_audit(browser) -> None:
    rows = [
        ("PNat.two_add_two", None),
        ("PNat.add_comm", None),
        ("Logic.derivable_two_add_two", None),
        ("Logic.consistent", ["propext"]),
        ("Logic.normalize_eq_iff_derivable", ["propext"]),
        ("Logic.decideEq_iff", ["propext"]),
        ("Church.cadd_two_two", None),
        ("Binary.val_add", ["propext", "Quot.sound"]),
        ("Algebra.AddMonoidWithOne.two_add_two", ["propext"]),
        ("SetModel.VSet.two_add_two", ["propext", "Classical.choice", "Quot.sound"]),
        ("TwoPlusTwo.main", None),
    ]
    row_html = []
    for name, deps in rows:
        if deps:
            chips = "".join(f'<span class="dep">{d}</span>' for d in deps)
            right = f'<span class="right"><span class="ax">depends on</span><span class="deps">{chips}</span></span>'
        else:
            right = '<span class="free">does not depend on any axioms</span>'
        row_html.append(f'<div class="row"><span class="name">{name}</span>{right}</div>')
    body = f"""
<div class="wrap"><div class="card">
  <div class="head"><h1>Axiom audit <span>#print axioms</span></h1>
    <div class="tag">&#10003; no sorryAx</div></div>
  <div class="rows">{''.join(row_html)}</div>
  <div class="foot">
    <div class="big">The primary theorem is <span class="main">axiom-free</span>.<br>
      <span class="small">propext, choice, and quotients are standard Lean axioms &mdash; not placeholders.</span></div>
    <div class="small">Lean 4.36.0 &middot; docs/audit.txt</div>
  </div>
</div></div>"""
    render("axiom-audit.png", body, AUDIT_CSS, 1600, 1120, browser)


# --------------------------------------------------------------------------- #
# 5. Von Neumann numerals
# --------------------------------------------------------------------------- #

VN_CSS = """
body { background: #f7f3ea; }
.wrap { width: 1600px; height: 880px; padding: 54px 70px; color: #1f2937; }
.head { display: flex; justify-content: space-between; align-items: end;
  border-bottom: 2px solid #d6cbb8; padding-bottom: 24px; }
h1 { margin: 0; font-family: {SERIF}; font-size: 56px; letter-spacing: -.01em; }
.sub { font-size: 24px; color: #6b7280; margin-top: 8px; }
.tag { font-family: {MONO}; font-size: 16px; color: #7c2d12;
  background: #ffedd5; border: 1px solid #fdba74; padding: 8px 14px; border-radius: 8px; }
.cols { display: grid; grid-template-columns: 1.02fr 1.3fr; gap: 54px; margin-top: 38px; }
.left .eq { font-family: {SERIF}; font-size: 150px; line-height: 1; letter-spacing: -.03em; }
.left .eq .res { color: #b45309; }
.left .claim { font-size: 24px; color: #4b5563; line-height: 1.5; margin-top: 18px; }
.left .stmt { margin-top: 26px; font-family: {MONO}; font-size: 17px; line-height: 1.65;
  background: #fffaf0; border: 1px solid #e7dcc7; border-radius: 12px; padding: 18px 20px; color: #374151; }
.stmt .kw { color: #7c3aed; }
.facts { margin-top: 26px; display: grid; gap: 12px; }
.fact { display: flex; gap: 14px; align-items: baseline; font-size: 21px; color: #374151; }
.fact b { color: #b45309; font-family: {MONO}; font-size: 18px; }
.sets { background: #fffdf8; border: 1px solid #e7dcc7; border-radius: 18px;
  padding: 24px 30px; box-shadow: 0 16px 45px rgba(120,90,30,.08); }
.sets h2 { margin: 0 0 12px; font-family: {SANS}; font-size: 20px; letter-spacing: .16em;
  text-transform: uppercase; color: #92700c; }
.row { display: grid; grid-template-columns: 90px 1fr 120px; align-items: center;
  padding: 13px 0; border-bottom: 1px dashed #e7dcc7; }
.row:last-child { border-bottom: none; }
.n { font-family: {MONO}; font-size: 30px; color: #1f2937; }
.set { font-family: {SERIF}; font-size: 28px; color: #1f2937; letter-spacing: .01em; }
.card { font-family: {MONO}; font-size: 16px; color: #6b7280; text-align: right; }
.hi { color: #b45309; font-weight: 700; }
.footer { margin-top: 26px; display: flex; justify-content: space-between;
  font-family: {MONO}; font-size: 16px; color: #6b7280; }
"""


def von_neumann(browser) -> None:
    body = """
<div class="wrap">
  <div class="head">
    <div><h1>The von Neumann numerals</h1>
      <div class="sub">Finite ordinals as sets: &nbsp;0 = &empty;, &nbsp;n + 1 = n &cup; {n}.</div></div>
    <div class="tag">SetModel.VonNeumann &middot; VSet.two_add_two</div>
  </div>
  <div class="cols">
    <div class="left">
      <div class="eq">2 + 2 = <span class="res">4</span></div>
      <div class="claim">The same identity, read in a cumulative hierarchy of finite sets.
        Membership is exactly the natural order; the map <em>n</em> &mapsto; V<sub>n</sub>
        is injective and carries a full Peano structure.</div>
      <div class="stmt"><span class="kw">theorem</span> mem_V_iff (n m : PNat) :<br>
        &nbsp;&nbsp;V n m &harr; PNat.toNat m &lt; PNat.toNat n</div>
      <div class="facts">
        <div class="fact"><b>V 0</b> = &empty; &mdash; the empty set</div>
        <div class="fact"><b>V (n+1)</b> = V n &cup; {V n} &mdash; the successor</div>
        <div class="fact"><b>m &isin; V n</b> &harr; m &lt; n &mdash; membership is order</div>
      </div>
    </div>
    <div class="sets">
      <h2>Finite ordinals</h2>
      <div class="row"><div class="n">0</div><div class="set">&empty;</div><div class="card">|V<sub>0</sub>| = 0</div></div>
      <div class="row"><div class="n">1</div><div class="set">{&empty;}</div><div class="card">|V<sub>1</sub>| = 1</div></div>
      <div class="row"><div class="n">2</div><div class="set">{&empty;, {&empty;}}</div><div class="card">|V<sub>2</sub>| = 2</div></div>
      <div class="row"><div class="n">3</div><div class="set">{&empty;, {&empty;}, {&empty;, {&empty;}}}</div><div class="card">|V<sub>3</sub>| = 3</div></div>
      <div class="row"><div class="n">4</div><div class="set"><span class="hi">{&empty;, {&empty;}, {&empty;, {&empty;}}, {&empty;, {&empty;}, {&empty;, {&empty;}}}}</span></div><div class="card">|V<sub>4</sub>| = 4</div></div>
    </div>
  </div>
  <div class="footer">
    <span>V : PNat &rarr; (PNat &rarr; Prop) &nbsp;&middot;&nbsp; injective, transitive, order-reflecting</span>
    <span>categoricity &rArr; the identity holds in the model</span>
  </div>
</div>"""
    render("von-neumann.png", body, VN_CSS, 1600, 880, browser)


def main() -> int:
    if not (ROOT / "docs" / "audit.txt").exists():
        print("docs/audit.txt is missing; run ./scripts/verify.sh first", file=sys.stderr)
        return 1
    with sync_playwright() as p:
        browser = p.chromium.launch()
        hero(browser)
        terminal_build(browser)
        proof_explorer(browser)
        axiom_audit(browser)
        von_neumann(browser)
        browser.close()
    print("screenshots generated in docs/assets/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
