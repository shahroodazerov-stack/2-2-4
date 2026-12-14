/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# Audit module

This module is the machine-readable evidence bundle for the project.  Building
it prints:

* the axiom dependencies of the main theorems;
* computational evaluations of the normaliser, the Boolean adder, and the
  Church-numeral translation;
* `#guard` checks that fail the build if any expected computation changes.

A theorem that prints "does not depend on any axioms" has a proof term checked
entirely by Lean's kernel, with no appeals to `sorryAx`.
-/
import TwoPlusTwo

namespace TwoPlusTwo.Audit

-- Axiom audit for the foundational and computational theorems.
#print axioms PNat.two_add_two
#print axioms PNat.add_comm
#print axioms Logic.derivable_two_add_two
#print axioms Logic.consistent
#print axioms Logic.normalize_eq_iff_derivable
#print axioms Logic.decideEq_iff
#print axioms Church.cadd_two_two
#print axioms Binary.val_add
#print axioms Algebra.AddMonoidWithOne.two_add_two
#print axioms SetModel.VSet.two_add_two
#print axioms PeanoStruct.two_add_two
#print axioms main

-- Computational checks.
#eval PNat.toNat (PNat.two + PNat.two)
#eval Logic.decideEq (Logic.Term.add Logic.Term.two Logic.Term.two) Logic.Term.four
#eval Logic.decideEq (Logic.Term.add Logic.Term.two Logic.Term.two) Logic.Term.five
#eval Binary.add Binary.twoBits Binary.twoBits
#eval Binary.val (Binary.add Binary.twoBits Binary.twoBits)
#eval Church.toNat (Church.cadd Church.ctwo Church.ctwo)
#eval Church.toNat (Church.cmul Church.ctwo Church.ctwo)

-- Build-time guards.  These are not comments: a failure aborts the build.
#guard PNat.toNat (PNat.two + PNat.two) = 4
#guard Logic.decideEq (Logic.Term.add Logic.Term.two Logic.Term.two) Logic.Term.four
#guard !Logic.decideEq (Logic.Term.add Logic.Term.two Logic.Term.two) Logic.Term.five
#guard Binary.add Binary.twoBits Binary.twoBits = Binary.fourBits
#guard Binary.val (Binary.add Binary.twoBits Binary.twoBits) = 4
#guard Church.toNat (Church.cadd Church.ctwo Church.ctwo) = 4
#guard Church.toNat (Church.cmul Church.ctwo Church.ctwo) = 4

end TwoPlusTwo.Audit
