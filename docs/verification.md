# Verification notes

This document records the commands used to verify the repository and the
observed output.  It is intentionally redundant with the audit file and the CI
workflow: the point is to make the evidence easy to inspect.

## Toolchain

```text
Lean (version 4.36.0, x86_64-unknown-linux-gnu)
Lake version 5.0.0-src+611c117 (Lean version 4.36.0)
```

The toolchain is pinned in `lean-toolchain`; the project has no external Lean
dependencies.

## Build

```text
$ lake build
Build completed successfully (24 jobs).
```

## No placeholders

```text
$ grep -RIn --include='*.lean' -E '\b(sorry|admit)\b' TwoPlusTwo TwoPlusTwo.lean
(no output)

$ grep -RIn --include='*.lean' -E '^[[:space:]]*axiom[[:space:]]' TwoPlusTwo TwoPlusTwo.lean
(no output)
```

## Audit

```text
$ lake env lean TwoPlusTwo/Audit.lean
'TwoPlusTwo.PNat.two_add_two' does not depend on any axioms
'TwoPlusTwo.PNat.add_comm' does not depend on any axioms
'TwoPlusTwo.Logic.derivable_two_add_two' does not depend on any axioms
'TwoPlusTwo.Logic.consistent' depends on axioms: [propext]
'TwoPlusTwo.Logic.normalize_eq_iff_derivable' depends on axioms: [propext]
'TwoPlusTwo.Logic.decideEq_iff' depends on axioms: [propext]
'TwoPlusTwo.Church.cadd_two_two' does not depend on any axioms
'TwoPlusTwo.Binary.val_add' depends on axioms: [propext, Quot.sound]
'TwoPlusTwo.Algebra.AddMonoidWithOne.two_add_two' depends on axioms: [propext]
'TwoPlusTwo.SetModel.VSet.two_add_two' depends on axioms: [propext, Classical.choice, Quot.sound]
'TwoPlusTwo.PeanoStruct.two_add_two' depends on axioms: [Classical.choice]
'TwoPlusTwo.main' does not depend on any axioms
4
true
false
[false, false, true]
4
4
4
```

The complete captured transcript is in [`audit.txt`](audit.txt).

## Interpretation

- `TwoPlusTwo.main`, `PNat.two_add_two`, `Logic.derivable_two_add_two`, and
  `Church.cadd_two_two` are axiom-free.
- `propext` appears in metatheorems that use propositional extensionality or
  subtype extensionality. It is a standard Lean axiom, not a placeholder.
- `Quot.sound` appears in the binary and set-model developments through the use
  of Lean's quotient machinery in the background library.
- `Classical.choice` appears only in the categoricity and set-model chapters,
  where a preimage is chosen to define operations on an abstract structure.
- No theorem depends on `sorryAx`.

## Reproducing

```bash
./scripts/verify.sh
```

The script builds the project, scans for forbidden placeholders, and writes the
audit transcript to `docs/audit.txt`.
