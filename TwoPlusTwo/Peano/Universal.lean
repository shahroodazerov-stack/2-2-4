/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# Categoricity of the Peano axioms

A *Peano structure* is a type equipped with a distinguished zero, a successor,
the two separation axioms, and the second-order induction principle.  Dedekind
observed that this theory is categorical: every Peano structure is isomorphic
to the initial one, `PNat`.

This file proves that theorem in Lean and uses it to show that `2 + 2 = 4` holds
in *every* Peano structure, not merely in the initial algebra.  The proof of
categoricity is constructive except for the extraction of a preimage in
`toPNat`; the latter is a convenient packaging of the surjectivity result.
-/
import TwoPlusTwo.Peano.Order

namespace TwoPlusTwo

universe u

/-- A Dedekind–Peano structure.  The induction field is second-order, which is
what makes the structure categorical. -/
structure PeanoStruct where
  Carrier : Type u
  zero : Carrier
  succ : Carrier → Carrier
  succ_inj : Function.Injective succ
  succ_ne_zero : ∀ x, succ x ≠ zero
  induction : ∀ P : Carrier → Prop, P zero → (∀ x, P x → P (succ x)) → ∀ x, P x

namespace PeanoStruct

/-- The initial Peano structure, built from the inductive type `PNat`. -/
def initial : PeanoStruct where
  Carrier := PNat
  zero := PNat.zero
  succ := PNat.succ
  succ_inj := PNat.succ_injective
  succ_ne_zero := fun n => (PNat.zero_ne_succ n).symm
  induction := fun _P hz hs n => PNat.rec hz hs n

/-- The unique morphism from the initial Peano structure to any Peano
structure, defined by structural recursion. -/
def fold (P : PeanoStruct) : PNat → P.Carrier
  | PNat.zero => P.zero
  | PNat.succ n => P.succ (fold P n)

@[simp] theorem fold_zero (P : PeanoStruct) : fold P PNat.zero = P.zero := rfl

@[simp] theorem fold_succ (P : PeanoStruct) (n : PNat) :
    fold P (PNat.succ n) = P.succ (fold P n) := rfl

/-- `fold` is surjective: every element is the image of a numeral. -/
theorem fold_surjective (P : PeanoStruct) : Function.Surjective (fold P) := by
  intro x
  exact P.induction (fun x => ∃ n, fold P n = x)
    ⟨PNat.zero, rfl⟩
    (fun x ih => by
      obtain ⟨n, rfl⟩ := ih
      exact ⟨PNat.succ n, rfl⟩)
    x

/-- `fold` is injective, using the two Peano separation axioms. -/
theorem fold_injective (P : PeanoStruct) : Function.Injective (fold P) := by
  intro a
  induction a with
  | zero =>
      intro b h
      cases b with
      | zero => rfl
      | succ b =>
          exact False.elim (P.succ_ne_zero (fold P b) h.symm)
  | succ a ih =>
      intro b h
      cases b with
      | zero => exact False.elim (P.succ_ne_zero (fold P a) h)
      | succ b =>
          have h' : fold P a = fold P b := P.succ_inj h
          rw [ih h']

/-- The inverse of `fold`, obtained from surjectivity. -/
noncomputable def toPNat (P : PeanoStruct) (x : P.Carrier) : PNat :=
  Classical.choose (fold_surjective P x)

@[simp] theorem fold_toPNat (P : PeanoStruct) (x : P.Carrier) :
    fold P (toPNat P x) = x :=
  Classical.choose_spec (fold_surjective P x)

@[simp] theorem toPNat_fold (P : PeanoStruct) (n : PNat) :
    toPNat P (fold P n) = n :=
  fold_injective P (fold_toPNat P (fold P n))

/-- Addition transported from `PNat` along the isomorphism. -/
noncomputable def add (P : PeanoStruct) (x y : P.Carrier) : P.Carrier :=
  fold P (toPNat P x + toPNat P y)

@[simp] theorem add_fold (P : PeanoStruct) (a b : PNat) :
    add P (fold P a) (fold P b) = fold P (a + b) := by
  unfold add
  rw [toPNat_fold, toPNat_fold]

@[simp] theorem add_zero (P : PeanoStruct) (x : P.Carrier) :
    add P x P.zero = x := by
  obtain ⟨n, rfl⟩ := fold_surjective P x
  simpa using add_fold P n PNat.zero

@[simp] theorem zero_add (P : PeanoStruct) (x : P.Carrier) :
    add P P.zero x = x := by
  obtain ⟨n, rfl⟩ := fold_surjective P x
  simpa using add_fold P PNat.zero n

theorem add_succ (P : PeanoStruct) (x y : P.Carrier) :
    add P x (P.succ y) = P.succ (add P x y) := by
  obtain ⟨a, rfl⟩ := fold_surjective P x
  obtain ⟨b, rfl⟩ := fold_surjective P y
  change add P (fold P a) (fold P (PNat.succ b)) =
    P.succ (add P (fold P a) (fold P b))
  rw [add_fold, add_fold, PNat.add_succ, fold_succ]

theorem succ_add (P : PeanoStruct) (x y : P.Carrier) :
    add P (P.succ x) y = P.succ (add P x y) := by
  obtain ⟨a, rfl⟩ := fold_surjective P x
  obtain ⟨b, rfl⟩ := fold_surjective P y
  change add P (fold P (PNat.succ a)) (fold P b) =
    P.succ (add P (fold P a) (fold P b))
  rw [add_fold, add_fold, PNat.succ_add, fold_succ]

theorem add_comm (P : PeanoStruct) (x y : P.Carrier) :
    add P x y = add P y x := by
  obtain ⟨a, rfl⟩ := fold_surjective P x
  obtain ⟨b, rfl⟩ := fold_surjective P y
  rw [add_fold, add_fold, PNat.add_comm]

theorem add_assoc (P : PeanoStruct) (x y z : P.Carrier) :
    add P (add P x y) z = add P x (add P y z) := by
  obtain ⟨a, rfl⟩ := fold_surjective P x
  obtain ⟨b, rfl⟩ := fold_surjective P y
  obtain ⟨c, rfl⟩ := fold_surjective P z
  rw [add_fold, add_fold, add_fold, add_fold, PNat.add_assoc]

/-- The main theorem holds in an arbitrary Peano structure. -/
theorem two_add_two (P : PeanoStruct) :
    add P (fold P PNat.two) (fold P PNat.two) = fold P PNat.four := by
  rw [add_fold, PNat.two_add_two]

/-- Every Peano structure is a model of the same arithmetic.  In particular,
the numeral identity `2 + 2 = 4` is not an accident of the chosen encoding. -/
theorem numeral_two_add_two (P : PeanoStruct) (n : Nat) (hn : n = 2) :
    add P (fold P (PNat.ofNat n)) (fold P (PNat.ofNat n)) = fold P PNat.four := by
  subst hn
  exact two_add_two P

end PeanoStruct

end TwoPlusTwo
