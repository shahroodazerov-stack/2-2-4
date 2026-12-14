/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# The 2+2=4 project

This is the umbrella module for the formalization.  It collects the six
independent proofs of `2 + 2 = 4` developed in the project:

1. `PNat.two_add_two` — direct computation in the initial Peano algebra.
2. `Logic.derivable_two_add_two` — an object-level equational derivation.
3. `Church.cadd_two_two` — definitional equality for Church numerals.
4. `Binary.val_add` — correctness of a ripple-carry Boolean circuit.
5. `SetModel.VSet.two_add_two` — the von Neumann set-theoretic model.
6. `Algebra.AddMonoidWithOne.two_add_two` — the universal algebraic form.

The root theorem `TwoPlusTwo.main` records the primary statement.
-/
import TwoPlusTwo.Peano.Core
import TwoPlusTwo.Peano.Order
import TwoPlusTwo.Peano.Universal
import TwoPlusTwo.Logic.Syntax
import TwoPlusTwo.Logic.Equational
import TwoPlusTwo.Logic.Normalization
import TwoPlusTwo.Church.Numerals
import TwoPlusTwo.Binary.Bits
import TwoPlusTwo.Algebra.AddMonoid
import TwoPlusTwo.SetModel.VonNeumann

namespace TwoPlusTwo

/-- The primary theorem of the project: `2 + 2 = 4` in the initial Peano
algebra. -/
theorem main : PNat.two + PNat.two = PNat.four := PNat.two_add_two

/-- The same identity as an object-level derivation in equational logic. -/
theorem main_logic : Logic.Derivable ⟨Logic.Term.add Logic.Term.two Logic.Term.two,
    Logic.Term.four⟩ :=
  Logic.derivable_two_add_two

/-- The same identity for Church numerals, by definitional equality. -/
theorem main_church : Church.cadd Church.ctwo Church.ctwo = Church.cfour :=
  Church.cadd_two_two

/-- The same identity computed by the verified Boolean adder. -/
theorem main_binary : Binary.val (Binary.add Binary.twoBits Binary.twoBits) = 4 := by
  rw [Binary.val_add]
  rfl

/-- The same identity in the von Neumann set-theoretic model. -/
theorem main_set :
    PeanoStruct.add SetModel.VSet.peano
        (PeanoStruct.fold SetModel.VSet.peano PNat.two)
        (PeanoStruct.fold SetModel.VSet.peano PNat.two) =
      PeanoStruct.fold SetModel.VSet.peano PNat.four :=
  SetModel.VSet.two_add_two

/-- The same identity in every additive monoid with a unit. -/
theorem main_algebra (α : Type) [Algebra.AddMonoidWithOne α] :
    Algebra.AddMonoid.add (Algebra.AddMonoidWithOne.two (α := α))
        (Algebra.AddMonoidWithOne.two (α := α)) =
      Algebra.AddMonoidWithOne.four (α := α) :=
  Algebra.AddMonoidWithOne.two_add_two α

end TwoPlusTwo
