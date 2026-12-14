/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# Von Neumann numerals as a set-theoretic model

The finite von Neumann ordinals are defined by

  `0 = ∅`,  `n + 1 = n ∪ {n}`.

This file represents the finite ordinals as predicates on `PNat`:

  `V 0 = ∅`,  `V (n+1) = V n ∪ {n}`.

We prove that membership is exactly the usual order (`m ∈ V n ↔ m < n`), that
`V` is injective, and that the image of `V` carries a genuine Peano structure.
The categoricity theorem from `Peano.Universal` then gives `2 + 2 = 4` in this
set-theoretic model.
-/
import TwoPlusTwo.Peano.Universal

namespace TwoPlusTwo
namespace SetModel

/-- The finite von Neumann ordinal associated with a Peano numeral, represented
as a predicate on `PNat`. -/
def V : PNat → PNat → Prop
  | PNat.zero, _ => False
  | PNat.succ n, m => m = n ∨ V n m

@[simp] theorem V_zero (m : PNat) : V PNat.zero m ↔ False := Iff.rfl

@[simp] theorem V_succ (n m : PNat) : V (PNat.succ n) m ↔ m = n ∨ V n m := Iff.rfl

/-- Membership in a von Neumann numeral is the usual strict order. -/
theorem mem_V_iff (n m : PNat) : V n m ↔ PNat.toNat m < PNat.toNat n := by
  induction n generalizing m with
  | zero => simp [V]
  | succ n ih =>
      rw [V_succ, ih m, PNat.toNat_succ]
      constructor
      · rintro (rfl | h) <;> omega
      · intro h
        rcases Nat.lt_succ_iff_lt_or_eq.mp h with hlt | heq
        · exact Or.inr hlt
        · exact Or.inl (PNat.toNat_injective heq)

/-- Every numeral belongs to its successor. -/
theorem self_mem_succ (n : PNat) : V (PNat.succ n) n := Or.inl rfl

/-- No numeral belongs to zero. -/
theorem not_mem_zero (m : PNat) : ¬ V PNat.zero m := by simp

/-- The von Neumann numerals are transitive sets. -/
theorem V_transitive {n m k : PNat} (hm : V n m) (hk : V m k) : V n k := by
  rw [mem_V_iff] at *
  omega

/-- The map `n ↦ V n` is injective. -/
theorem V_injective : Function.Injective V := by
  intro a b h
  apply PNat.toNat_injective
  have h1 : ¬ PNat.toNat a < PNat.toNat b := by
    intro hlt
    have hb : V b a := (mem_V_iff b a).mpr hlt
    have ha : V a a := by
      rw [h]
      exact hb
    exact (Nat.lt_irrefl _) ((mem_V_iff a a).mp ha)
  have h2 : ¬ PNat.toNat b < PNat.toNat a := by
    intro hlt
    have ha : V a b := (mem_V_iff a b).mpr hlt
    have hb : V b b := by
      rw [← h]
      exact ha
    exact (Nat.lt_irrefl _) ((mem_V_iff b b).mp hb)
  omega

/-- The image of `V`, as a subtype of predicates. -/
abbrev VSet : Type := { s : PNat → Prop // ∃ n, V n = s }

namespace VSet

/-- The set `0 = ∅`. -/
def zero : VSet := ⟨V PNat.zero, ⟨PNat.zero, rfl⟩⟩

/-- The set-theoretic successor `x ∪ {x}`.  The chosen preimage of `x` is used
only to name the new element; injectivity of `V` makes the result independent of
the choice. -/
noncomputable def succ (x : VSet) : VSet :=
  let n := Classical.choose x.property
  ⟨V (PNat.succ n), ⟨PNat.succ n, rfl⟩⟩

theorem succ_val (x : VSet) :
    (succ x).val = V (PNat.succ (Classical.choose x.property)) := rfl

theorem choose_val (x : VSet) : V (Classical.choose x.property) = x.val :=
  Classical.choose_spec x.property

/-- The successor operation is injective. -/
theorem succ_injective : Function.Injective succ := by
  intro x y h
  have hval : (succ x).val = (succ y).val := congrArg Subtype.val h
  rw [succ_val, succ_val] at hval
  have hsucc : PNat.succ (Classical.choose x.property) =
      PNat.succ (Classical.choose y.property) := V_injective hval
  have hchoose : Classical.choose x.property = Classical.choose y.property :=
    PNat.succ.inj hsucc
  apply Subtype.ext
  rw [← choose_val x, ← choose_val y, hchoose]

/-- No successor is zero. -/
theorem succ_ne_zero (x : VSet) : succ x ≠ zero := by
  intro h
  have hval : (succ x).val = zero.val := congrArg Subtype.val h
  rw [succ_val] at hval
  have hsucc : PNat.succ (Classical.choose x.property) = PNat.zero := V_injective hval
  exact PNat.zero_ne_succ (Classical.choose x.property) hsucc.symm

/-- The successor of the set named by `V n` is the set named by `V (n+1)`.
This lemma removes the dependence on the chosen preimage. -/
theorem succ_of_V (n : PNat) :
    succ ⟨V n, ⟨n, rfl⟩⟩ = ⟨V (PNat.succ n), ⟨PNat.succ n, rfl⟩⟩ := by
  apply Subtype.ext
  rw [succ_val]
  have hchoose : Classical.choose (show ∃ k, V k = V n from ⟨n, rfl⟩) = n :=
    V_injective (Classical.choose_spec (show ∃ k, V k = V n from ⟨n, rfl⟩))
  rw [hchoose]

/-- Induction for the set-theoretic numerals, transported from `PNat`. -/
theorem induction (P : VSet → Prop) (hz : P zero)
    (hs : ∀ x, P x → P (succ x)) (x : VSet) : P x := by
  let n := Classical.choose x.property
  have hx : x = ⟨V n, ⟨n, rfl⟩⟩ := by
    apply Subtype.ext
    exact (choose_val x).symm
  rw [hx]
  induction n with
  | zero =>
      show P zero
      exact hz
  | succ n ih =>
      rw [← succ_of_V n]
      exact hs ⟨V n, ⟨n, rfl⟩⟩ ih

/-- The set-theoretic numerals form a Peano structure. -/
noncomputable def peano : PeanoStruct where
  Carrier := VSet
  zero := zero
  succ := succ
  succ_inj := succ_injective
  succ_ne_zero := succ_ne_zero
  induction := induction

/-- `2 + 2 = 4` in the von Neumann model. -/
theorem two_add_two :
    PeanoStruct.add peano
        (PeanoStruct.fold peano PNat.two) (PeanoStruct.fold peano PNat.two) =
      PeanoStruct.fold peano PNat.four :=
  PeanoStruct.two_add_two peano

/-- The set-theoretic reading of the numerals used in the theorem. -/
theorem two_is_succ_succ_zero :
    PeanoStruct.fold peano PNat.two =
      succ (succ zero) := rfl

end VSet

end SetModel
end TwoPlusTwo
