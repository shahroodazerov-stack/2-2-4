# Changelog

All notable changes to this formalization are documented here.

## [1.0.0] — 2026-12-14

### Added

- A self-contained Lean 4 development of `2 + 2 = 4` with no external
  dependencies.
- `PNat`: an inductive type of unary numerals, with addition, multiplication,
  order, numeral translations, and a full library of algebraic laws.
- A categoricity theorem for second-order Dedekind–Peano structures, including
  transported arithmetic and `PeanoStruct.two_add_two`.
- An object-level equational calculus with substitution, soundness,
  consistency, and a concrete derivation of `2 + 2 = 4`.
- A verified normalizer and decision procedure for ground equations, including
  a ground-completeness theorem.
- Church numerals with a definitional proof of `2 + 2 = 4` and translation
  theorems to `Nat`.
- A full adder and ripple-carry Boolean adder, with the correctness theorem
  `Binary.val_add` for all bit vectors.
- A finite von Neumann set-theoretic model with membership characterized as
  order, injectivity, and a transported Peano structure.
- A minimal additive-monoid typeclass and a proof of `2 + 2 = 4` from
  associativity alone.
- An audit module with `#print axioms`, computational checks, and build-time
  `#guard`s.
- A thesis (`docs/thesis.md` and `docs/thesis.pdf`), verification notes,
  screenshots, CI, and a reproducibility script.

### Verification

- Lean 4.36.0.
- No `sorry`, no `admit`, no user-declared axioms.
- `TwoPlusTwo.main` depends on no axioms.
