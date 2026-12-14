/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# The order on Peano numerals

The order is defined intrinsically, by the existence of an additive difference.
We then prove that it agrees with the order on Lean's `Nat` under the numeral
translation.  This is a small illustration of the transport principle that is
used throughout the project: a structure-preserving map lets one move
statements between the initial Peano algebra and its standard interpretation.
-/
import TwoPlusTwo.Peano.Core

namespace TwoPlusTwo
namespace PNat

/-- `a ≤ b` means that `b` is obtained from `a` by adding something. -/
def le (a b : PNat) : Prop := ∃ c, a + c = b

instance : LE PNat := ⟨le⟩

/-- Strict order is defined as `≤` together with inequality. -/
def lt (a b : PNat) : Prop := a ≤ b ∧ a ≠ b

instance : LT PNat := ⟨lt⟩

theorem le_iff_toNat {a b : PNat} : a ≤ b ↔ toNat a ≤ toNat b := by
  constructor
  · rintro ⟨c, rfl⟩
    rw [toNat_add]
    exact Nat.le_add_right _ _
  · intro h
    obtain ⟨c, hc⟩ := Nat.le.dest h
    refine ⟨ofNat c, ?_⟩
    calc
      a + ofNat c = ofNat (toNat a) + ofNat c := by rw [ofNat_toNat]
      _ = ofNat (toNat a + c) := by rw [ofNat_add]
      _ = ofNat (toNat b) := by rw [hc]
      _ = b := ofNat_toNat b

theorem lt_iff_toNat {a b : PNat} : a < b ↔ toNat a < toNat b := by
  change PNat.lt a b ↔ toNat a < toNat b
  unfold lt
  rw [le_iff_toNat, Nat.lt_iff_le_and_ne]
  constructor
  · rintro ⟨h, hne⟩
    exact ⟨h, fun heq => hne (toNat_injective heq)⟩
  · rintro ⟨h, hne⟩
    exact ⟨h, fun heq => hne (congrArg toNat heq)⟩

protected theorem le_refl (a : PNat) : a ≤ a := by
  rw [le_iff_toNat]
  exact Nat.le_refl _

protected theorem le_trans {a b c : PNat} (hab : a ≤ b) (hbc : b ≤ c) : a ≤ c := by
  rw [le_iff_toNat] at *
  exact Nat.le_trans hab hbc

protected theorem le_antisymm {a b : PNat} (hab : a ≤ b) (hba : b ≤ a) : a = b := by
  rw [le_iff_toNat] at *
  exact toNat_injective (Nat.le_antisymm hab hba)

protected theorem le_total (a b : PNat) : a ≤ b ∨ b ≤ a := by
  rcases Nat.le_total (toNat a) (toNat b) with h | h
  · exact Or.inl (le_iff_toNat.mpr h)
  · exact Or.inr ((le_iff_toNat (a := b) (b := a)).mpr h)

theorem le_zero_iff {a : PNat} : a ≤ zero ↔ a = zero := by
  constructor
  · rintro ⟨c, hc⟩
    have h := congrArg toNat hc
    simp only [toNat_add, toNat_zero] at h
    have ha : toNat a = 0 := by omega
    exact toNat_injective ha
  · rintro rfl
    exact PNat.le_refl zero

theorem zero_le (a : PNat) : zero ≤ a := by
  rw [le_iff_toNat]
  exact Nat.zero_le _

theorem le_succ_self (a : PNat) : a ≤ succ a := by
  rw [le_iff_toNat]
  exact Nat.le_succ _

theorem lt_succ_self (a : PNat) : a < succ a := by
  rw [lt_iff_toNat]
  exact Nat.lt_succ_self _

theorem succ_le_succ {a b : PNat} (h : a ≤ b) : succ a ≤ succ b := by
  rw [le_iff_toNat] at *
  simpa [toNat_succ] using Nat.succ_le_succ h

theorem le_of_succ_le_succ {a b : PNat} (h : succ a ≤ succ b) : a ≤ b := by
  rw [le_iff_toNat] at *
  simpa [toNat_succ] using Nat.le_of_succ_le_succ h

theorem add_le_add_left {a b : PNat} (h : a ≤ b) (c : PNat) : c + a ≤ c + b := by
  rw [le_iff_toNat] at *
  rw [toNat_add, toNat_add]
  exact Nat.add_le_add_left h c.toNat

theorem add_le_add_right {a b : PNat} (h : a ≤ b) (c : PNat) : a + c ≤ b + c := by
  rw [le_iff_toNat] at *
  rw [toNat_add, toNat_add]
  exact Nat.add_le_add_right h c.toNat

theorem le_add_right (a b : PNat) : a ≤ a + b := by
  rw [le_iff_toNat, toNat_add]
  exact Nat.le_add_right _ _

theorem le_add_left (a b : PNat) : a ≤ b + a := by
  rw [le_iff_toNat, toNat_add]
  exact Nat.le_add_left _ _

/-- Numeral comparison is decidable, because it is decidable in `Nat`. -/
instance (a b : PNat) : Decidable (a ≤ b) :=
  decidable_of_iff (toNat a ≤ toNat b) le_iff_toNat.symm

instance (a b : PNat) : Decidable (a < b) :=
  decidable_of_iff (toNat a < toNat b) lt_iff_toNat.symm

end PNat
end TwoPlusTwo
