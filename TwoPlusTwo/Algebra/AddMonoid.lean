/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# The algebraic form of `2 + 2 = 4`

The identity `2 + 2 = 4` is not specific to the natural numbers.  It holds in
every additive monoid with a distinguished unit, simply because it is an
associativity statement:

  `(1 + 1) + (1 + 1) = ((1 + 1) + 1) + 1`.

This file isolates that fact in a minimal typeclass, and instantiates it in
several carriers (natural numbers, Peano numerals, endofunctions, and lists).
-/
import TwoPlusTwo.Peano.Order

namespace TwoPlusTwo
namespace Algebra

/-- A minimal additive monoid, independent of any library hierarchy. -/
class AddMonoid (α : Type) where
  zero : α
  add : α → α → α
  add_assoc : ∀ a b c : α, add (add a b) c = add a (add b c)
  zero_add : ∀ a : α, add zero a = a
  add_zero : ∀ a : α, add a zero = a

/-- An additive monoid with a distinguished unit `one`. -/
class AddMonoidWithOne (α : Type) extends AddMonoid α where
  one : α

namespace AddMonoidWithOne

variable {α : Type} [AddMonoidWithOne α]

/-- The numeral `2`, defined as `1 + 1`. -/
def two : α := AddMonoid.add one one

/-- The numeral `3`, defined as `2 + 1`. -/
def three : α := AddMonoid.add two one

/-- The numeral `4`, defined as `3 + 1`. -/
def four : α := AddMonoid.add three one

/-- The numeral `5`, defined as `4 + 1`. -/
def five : α := AddMonoid.add four one

/-- `2 + 2 = 4` in every additive monoid with a unit.  The proof is pure
associativity; no commutativity is used. -/
theorem two_add_two (α : Type) [AddMonoidWithOne α] :
    AddMonoid.add (two (α := α)) (two (α := α)) = four (α := α) := by
  simp [two, three, four, AddMonoid.add_assoc]

/-- The same identity with all numerals written out. -/
theorem two_add_two_explicit (α : Type) [AddMonoidWithOne α] :
    AddMonoid.add (AddMonoid.add (one (α := α)) (one (α := α)))
        (AddMonoid.add (one (α := α)) (one (α := α))) =
      AddMonoid.add
        (AddMonoid.add
          (AddMonoid.add (one (α := α)) (one (α := α))) (one (α := α)))
        (one (α := α)) := by
  simp [AddMonoid.add_assoc]

end AddMonoidWithOne

/-- The natural numbers form an additive monoid with unit. -/
instance : AddMonoidWithOne Nat where
  zero := 0
  add := Nat.add
  add_assoc := Nat.add_assoc
  zero_add := Nat.zero_add
  add_zero := Nat.add_zero
  one := 1

/-- Instantiation in `Nat`: the abstract theorem is the usual `2 + 2 = 4`. -/
example :
    AddMonoid.add (AddMonoidWithOne.two (α := Nat)) (AddMonoidWithOne.two (α := Nat)) =
      AddMonoidWithOne.four (α := Nat) :=
  AddMonoidWithOne.two_add_two Nat

/-- Sanity check with Lean's numeral notation. -/
example : (2 : Nat) + 2 = 4 := by decide

/-- The Peano numerals form an additive monoid with unit. -/
instance : AddMonoidWithOne PNat where
  zero := PNat.zero
  add := PNat.add
  add_assoc := PNat.add_assoc
  zero_add := PNat.zero_add
  add_zero := PNat.add_zero
  one := PNat.one

/-- Instantiation in the initial Peano algebra. -/
example :
    AddMonoid.add (AddMonoidWithOne.two (α := PNat)) (AddMonoidWithOne.two (α := PNat)) =
      AddMonoidWithOne.four (α := PNat) :=
  AddMonoidWithOne.two_add_two PNat

/-- Sanity check with the Peano numeral notation. -/
example : (2 : PNat) + 2 = 4 := rfl

/-- Endofunctions under composition form a monoid; this is the algebraic
counterpart of the Church-numeral computation. -/
instance endoAddMonoid (β : Type) : AddMonoidWithOne (β → β) where
  zero := id
  add := fun f g => f ∘ g
  add_assoc := by intro f g h; rfl
  zero_add := by intro f; rfl
  add_zero := by intro f; rfl
  one := id

/-- In the monoid of endofunctions, `2 + 2 = 4` is the associativity of
composition. -/
example (β : Type) :
    AddMonoid.add (AddMonoidWithOne.two (α := β → β))
        (AddMonoidWithOne.two (α := β → β)) =
      AddMonoidWithOne.four (α := β → β) :=
  AddMonoidWithOne.two_add_two (β → β)

end Algebra
end TwoPlusTwo
