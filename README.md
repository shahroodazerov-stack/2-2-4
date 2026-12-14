<div align="center">

<img src="docs/assets/hero.png" alt="2 + 2 = 4 — A Mechanized Thesis in Six Foundations" width="100%">

# 2 + 2 = 4

### A Mechanized Thesis in Six Foundations

[![CI](https://github.com/shahroodazerov-stack/2-2-4/actions/workflows/ci.yml/badge.svg)](https://github.com/shahroodazerov-stack/2-2-4/actions/workflows/ci.yml)
![Lean](https://img.shields.io/badge/Lean-4.36.0-blue)
![Sorry](https://img.shields.io/badge/sorry-0-brightgreen)
![License](https://img.shields.io/badge/license-MIT-yellow.svg)

**A PhD-style, machine-checked study of the identity `2 + 2 = 4` in Lean 4.**

[Thesis](docs/thesis.md) · [PDF](docs/thesis.pdf) · [Verification](docs/verification.md) · [Audit](docs/audit.txt)

</div>

---

> “The theorem is small. The point is the company it keeps.”

This repository proves `2 + 2 = 4` in six conceptually different foundational
settings, all in Lean 4:

1. **Peano arithmetic** — direct computation in the initial algebra.
2. **Equational logic** — an explicit object-level derivation tree.
3. **Type theory** — a definitional equality for Church numerals.
4. **Boolean circuits** — functional correctness of a ripple-carry adder.
5. **Set theory** — the finite von Neumann model.
6. **Universal algebra** — associativity in any additive monoid with a unit.

There are **no `sorry`s, no `admit`s, and no user-declared axioms**. The primary
theorem has **no axiom dependencies at all**. Every claim below is checked by
Lean's kernel and reproduced by the audit and CI.

## The theorem

```lean
import TwoPlusTwo

theorem main : PNat.two + PNat.two = PNat.four := PNat.two_add_two
```

The same proposition appears in the other foundations:

```lean
-- Object-level equational derivation
theorem main_logic :
    Logic.Derivable ⟨Logic.Term.add Logic.Term.two Logic.Term.two,
      Logic.Term.four⟩ :=
  Logic.derivable_two_add_two

-- Church numerals: definitional equality
theorem main_church : Church.cadd Church.ctwo Church.ctwo = Church.cfour :=
  Church.cadd_two_two

-- Verified Boolean adder
theorem main_binary : Binary.val (Binary.add Binary.twoBits Binary.twoBits) = 4 := by
  rw [Binary.val_add]
  rfl

-- Von Neumann set-theoretic model
theorem main_set :
    PeanoStruct.add SetModel.VSet.peano
        (PeanoStruct.fold SetModel.VSet.peano PNat.two)
        (PeanoStruct.fold SetModel.VSet.peano PNat.two) =
      PeanoStruct.fold SetModel.VSet.peano PNat.four :=
  SetModel.VSet.two_add_two

-- Every additive monoid with a unit
theorem main_algebra (α : Type) [Algebra.AddMonoidWithOne α] :
    Algebra.AddMonoid.add (Algebra.AddMonoidWithOne.two (α := α))
        (Algebra.AddMonoidWithOne.two (α := α)) =
      Algebra.AddMonoidWithOne.four (α := α) :=
  Algebra.AddMonoidWithOne.two_add_two α
```

## Six proofs at a glance

| Foundation | Module | Theorem | Axiom audit |
|---|---|---|---|
| Initial Peano algebra | `TwoPlusTwo/Peano/Core.lean` | `PNat.two_add_two` | none |
| Dedekind–Peano categoricity | `TwoPlusTwo/Peano/Universal.lean` | `PeanoStruct.two_add_two` | `Classical.choice` |
| Equational logic | `TwoPlusTwo/Logic/Equational.lean` | `derivable_two_add_two` | none |
| Ground completeness | `TwoPlusTwo/Logic/Normalization.lean` | `derivable_iff_denote_eq` | `propext` |
| Church numerals | `TwoPlusTwo/Church/Numerals.lean` | `cadd_two_two` | none |
| Boolean adder | `TwoPlusTwo/Binary/Bits.lean` | `val_add` | `propext`, `Quot.sound` |
| Von Neumann model | `TwoPlusTwo/SetModel/VonNeumann.lean` | `VSet.two_add_two` | `propext`, `Classical.choice`, `Quot.sound` |
| Universal algebra | `TwoPlusTwo/Algebra/AddMonoid.lean` | `AddMonoidWithOne.two_add_two` | `propext` |

The exact audit output is in [`docs/audit.txt`](docs/audit.txt).

## Screenshots

### Build and verification

![Terminal build and audit](docs/assets/terminal-build.png)

### Proof explorer

![Proof explorer](docs/assets/proof-explorer.png)

### Axiom audit

![Axiom audit](docs/assets/axiom-audit.png)

### The von Neumann numerals

![Von Neumann numerals](docs/assets/von-neumann.png)

### Repository overview

![Repository overview](docs/assets/repo-overview.png)

## Quick start

```bash
# 1. Install the pinned Lean toolchain (if needed)
curl -sSf https://elan.lean-lang.org/elan-init.sh | sh -s -- -y

# 2. Build everything
lake build

# 3. Run the machine-readable audit
lake env lean TwoPlusTwo/Audit.lean

# 4. Run the full verification script
./scripts/verify.sh
```

Or with `make`:

```bash
make build     # lake build
make audit     # axiom + computation audit
make verify    # build, audit, no-sorry scan
make docs      # regenerate the thesis HTML/PDF
```

## Verification evidence

The project is built with Lean 4.36.0. The final build reports:

```text
Build completed successfully (24 jobs).
```

The audit reports:

```text
'TwoPlusTwo.PNat.two_add_two' does not depend on any axioms
'TwoPlusTwo.Logic.derivable_two_add_two' does not depend on any axioms
'TwoPlusTwo.Church.cadd_two_two' does not depend on any axioms
'TwoPlusTwo.Binary.val_add' depends on axioms: [propext, Quot.sound]
'TwoPlusTwo.SetModel.VSet.two_add_two' depends on axioms: [propext, Classical.choice, Quot.sound]
'TwoPlusTwo.PeanoStruct.two_add_two' depends on axioms: [Classical.choice]
'TwoPlusTwo.main' does not depend on any axioms
```

The `sorry` scan is clean:

```text
$ grep -RIn --include='*.lean' -E '\b(sorry|admit)\b' TwoPlusTwo TwoPlusTwo.lean
No sorry/admit declarations found.
```

The audit also runs `#guard` checks that fail the build if the normalizer, the
adder, or the Church translation changes value.

## What is inside

- **`PNat`** — a bespoke inductive type of unary numerals, independent of Lean's
  built-in `Nat`, with addition, multiplication, order, and numeral translations.
- **Categoricity** — every second-order Dedekind–Peano structure is isomorphic to
  the initial one; `2 + 2 = 4` holds in all of them.
- **Object-level logic** — a syntax of terms and equations, a derivability
  relation, a substitution lemma, soundness, consistency, and a concrete
  derivation of `2 + 2 = 4`.
- **Normalization** — every ground term normalizes to a numeral; equality of
  normal forms is equivalent to derivability; the resulting decision procedure
  is proved correct.
- **Church numerals** — impredicative encoding, definitional `2 + 2 = 4`,
  translation to `Nat`, and multiplication.
- **Boolean adder** — full-adder correctness, ripple-carry invariant, and a
  theorem for all bit vectors.
- **Von Neumann model** — `0 = ∅`, `n + 1 = n ∪ {n}`, membership = order,
  injectivity, and a full `PeanoStruct` on the image.
- **Universal algebra** — `2 + 2 = 4` from associativity alone, instantiated in
  `Nat`, `PNat`, and endofunctions.

## Repository map

```text
.
├── TwoPlusTwo.lean                    -- umbrella module and primary theorem
├── TwoPlusTwo/
│   ├── Peano/                         -- initial algebra, order, categoricity
│   ├── Logic/                         -- syntax, derivations, normalizer
│   ├── Church/                        -- Church numerals
│   ├── Binary/                        -- verified ripple-carry adder
│   ├── Algebra/                       -- universal algebraic proof
│   ├── SetModel/                      -- von Neumann model
│   └── Audit.lean                     -- axiom and computation audit
├── docs/
│   ├── thesis.md                      -- the full thesis
│   ├── thesis.pdf                     -- typeset thesis
│   ├── verification.md                -- verification notes
│   ├── audit.txt                      -- captured audit output
│   └── assets/                        -- screenshots
├── scripts/                           -- build, audit, docs, screenshots
├── .github/workflows/ci.yml           -- continuous integration
├── lakefile.toml
├── lean-toolchain
├── Makefile
└── LICENSE
```

## The thesis

The full thesis, [**Two Plus Two Is Four: A Mechanized Thesis in Six
Foundations**](docs/thesis.md), develops the historical and philosophical
background, the formal definitions, the proof sketches, the verification
results, and the limitations of the development. A typeset PDF is available at
[`docs/thesis.pdf`](docs/thesis.pdf).

## CI

The GitHub Actions workflow installs the pinned toolchain, builds the project,
runs the audit, and rejects any commit that introduces `sorry` or `admit`.

## Citation

```bibtex
@misc{two_plus_two_formalization_2026,
  title        = {Two Plus Two Is Four: A Mechanized Thesis in Six Foundations},
  author       = {{The 2+2=4 Formalization Project}},
  year         = {2026},
  howpublished = {\url{https://github.com/shahroodazerov-stack/2-2-4}},
  note         = {Lean 4 formalization, verified by the Lean kernel}
}
```

## License

Released under the MIT License. See [`LICENSE`](LICENSE).
