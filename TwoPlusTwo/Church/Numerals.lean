/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# Church numerals

In the pure lambda calculus, the numeral `n` is the `n`-fold iterator
`λf x. f (f (... x))`.  This file represents Church numerals in dependent type
theory, defines addition by composition of iterators, and proves

  `cadd ctwo ctwo = cfour`

by definitional equality.  We also prove the semantic translation theorem: the
usual interpretation of Church numerals in `Nat` sends `cadd (cnum m) (cnum n)`
to `m + n`.  The latter proof makes the computational content explicit and
connects the type-theoretic encoding to the inductive Peano development.
-/
import TwoPlusTwo.Peano.Order

namespace TwoPlusTwo
namespace Church

/-- The type of Church numerals.  The impredicative encoding quantifies over an
arbitrary type `α`; this is the type-theoretic counterpart of System F's
`∀α. (α → α) → α → α`. -/
def CNat : Type 1 := (α : Type) → (α → α) → α → α

/-- The Church numeral zero. -/
def czero : CNat := fun _ _ x => x

/-- The Church successor. -/
def csucc (n : CNat) : CNat := fun α f x => f (n α f x)

/-- Church addition: iterate `f` first `n` times and then `m` times. -/
def cadd (m n : CNat) : CNat := fun α f x => m α f (n α f x)

/-- Church multiplication: compose the iterators. -/
def cmul (m n : CNat) : CNat := fun α f => m α (n α f)

/-- The numeral `2`. -/
def ctwo : CNat := csucc (csucc czero)

/-- The numeral `3`. -/
def cthree : CNat := csucc ctwo

/-- The numeral `4`. -/
def cfour : CNat := csucc cthree

/-- The numeral `5`. -/
def cfive : CNat := csucc cfour

/-- The canonical embedding of meta-level naturals into Church numerals. -/
def cnum : Nat → CNat
  | 0 => czero
  | n + 1 => csucc (cnum n)

/-- The standard interpretation of a Church numeral as a natural number. -/
def toNat (c : CNat) : Nat := c Nat (fun n => n + 1) 0

/-- A local copy of the iterator, to keep the development independent of any
library conventions. -/
def iterate {α : Type} (f : α → α) : Nat → α → α
  | 0, x => x
  | n + 1, x => f (iterate f n x)

/-- Post-composing an iterate with `f` commutes with the iterate. -/
theorem iterate_succ_apply {α : Type} (f : α → α) (n : Nat) (x : α) :
    iterate f n (f x) = f (iterate f n x) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      change f (iterate f n (f x)) = f (f (iterate f n x))
      rw [ih]

/-- Iterating `m + n` times is the same as iterating `n` times and then `m`
times. -/
theorem iterate_add {α : Type} (f : α → α) (m n : Nat) (x : α) :
    iterate f (m + n) x = iterate f m (iterate f n x) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      change f (iterate f (m + n) x) = iterate f m (f (iterate f n x))
      rw [iterate_succ_apply, ih]

/-- The Church numeral `cnum n` iterates its argument exactly `n` times. -/
theorem cnum_apply (n : Nat) (α : Type) (f : α → α) (x : α) :
    cnum n α f x = iterate f n x := by
  induction n with
  | zero => rfl
  | succ n ih =>
      change f (cnum n α f x) = f (iterate f n x)
      rw [ih]

/-- The Church numeral `cnum n` is the `n`-fold iterate, as a function. -/
theorem cnum_eq_iterate (n : Nat) (α : Type) (f : α → α) :
    cnum n α f = iterate f n := by
  funext x
  exact cnum_apply n α f x

/-- Composition of iterators multiplies their lengths. -/
theorem iterate_comp {α : Type} (f : α → α) (m n : Nat) (x : α) :
    iterate (fun y => iterate f n y) m x = iterate f (m * n) x := by
  induction m with
  | zero =>
      rw [Nat.zero_mul]
      rfl
  | succ m ih =>
      change iterate f n (iterate (fun y => iterate f n y) m x) =
        iterate f ((m + 1) * n) x
      rw [ih, ← iterate_add, Nat.add_comm, Nat.succ_mul]

/-- The interpretation of the canonical numerals is the identity. -/
@[simp] theorem toNat_cnum (n : Nat) : toNat (cnum n) = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
      change cnum n Nat (fun k => k + 1) 0 + 1 = n + 1
      have ih' : cnum n Nat (fun k => k + 1) 0 = n := ih
      rw [ih']

/-- Church addition on canonical numerals computes addition of naturals. -/
theorem cadd_cnum (m n : Nat) : cadd (cnum m) (cnum n) = cnum (m + n) := by
  funext α f x
  simp only [cadd, cnum_apply, iterate_add]

/-- The definitional miracle: `2 + 2 = 4` holds by computation alone. -/
theorem cadd_two_two : cadd ctwo ctwo = cfour := rfl

/-- The same theorem, expressed through the numeral embedding. -/
theorem cadd_two_two' : cadd (cnum 2) (cnum 2) = cnum 4 := rfl

/-- Semantic correctness of Church addition on canonical numerals. -/
theorem toNat_cadd_cnum (m n : Nat) :
    toNat (cadd (cnum m) (cnum n)) = m + n := by
  rw [cadd_cnum, toNat_cnum]

/-- Church addition is commutative on canonical numerals. -/
theorem cadd_comm_cnum (m n : Nat) :
    cadd (cnum m) (cnum n) = cadd (cnum n) (cnum m) := by
  rw [cadd_cnum, cadd_cnum, Nat.add_comm]

/-- Church addition is associative on canonical numerals. -/
theorem cadd_assoc_cnum (m n k : Nat) :
    cadd (cadd (cnum m) (cnum n)) (cnum k) = cadd (cnum m) (cadd (cnum n) (cnum k)) := by
  rw [cadd_cnum, cadd_cnum, cadd_cnum, cadd_cnum, Nat.add_assoc]

/-- Multiplication on canonical numerals. -/
theorem cmul_cnum (m n : Nat) : cmul (cnum m) (cnum n) = cnum (m * n) := by
  funext α f x
  unfold cmul
  rw [cnum_eq_iterate m α (cnum n α f), cnum_eq_iterate n α f]
  rw [cnum_apply (m * n) α f x]
  exact iterate_comp f m n x

end Church
end TwoPlusTwo
