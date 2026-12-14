/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# A verified normaliser and decision procedure

For ground terms, addition is confluent and terminating: every term normalises
to a numeral.  This file proves that the normal form is derivably equal to the
original term, and conversely that equality of normal forms implies derivability.
The resulting Boolean procedure decides the equational theory of ground terms.

The completeness direction is the interesting one: it is proved by induction on
the term, using the fact that numeral addition is derivable from the two
recursion equations.
-/
import TwoPlusTwo.Logic.Equational

namespace TwoPlusTwo
namespace Logic

open Term

/-- Normalisation: evaluate the ground term in the standard model and read the
result back as a numeral. -/
def normalize (t : Term) : Term := Term.numeral (PNat.toNat (Term.denote t))

@[simp] theorem normalize_zero : normalize Term.zero = Term.zero := rfl

@[simp] theorem normalize_succ (t : Term) :
    normalize (Term.succ t) = Term.succ (normalize t) := rfl

theorem normalize_add (t u : Term) :
    normalize (Term.add t u) =
      Term.numeral (PNat.toNat (Term.denote t) + PNat.toNat (Term.denote u)) := by
  unfold normalize
  change Term.numeral (PNat.toNat (Term.denote t + Term.denote u)) =
    Term.numeral (PNat.toNat (Term.denote t) + PNat.toNat (Term.denote u))
  rw [PNat.toNat_add]

/-- Numeral addition is derivable from the two recursion equations. -/
theorem derivable_numeral_add (m n : Nat) :
    Derivable ⟨Term.add (Term.numeral m) (Term.numeral n), Term.numeral (m + n)⟩ := by
  induction n with
  | zero => exact Derivable.addZero (Term.numeral m)
  | succ n ih =>
      have h1 := Derivable.addSucc (Term.numeral m) (Term.numeral n)
      have h2 := Derivable.congrSucc ih
      exact Derivable.trans h1 h2

/-- Every ground term is derivably equal to its normal form. -/
theorem derivable_normalize (t : Term) (h : t.IsGround) :
    Derivable ⟨t, normalize t⟩ := by
  induction t with
  | var n => cases h
  | zero => exact Derivable.refl Term.zero
  | succ t ih =>
      have ht : t.IsGround := h
      rw [normalize_succ]
      exact Derivable.congrSucc (ih ht)
  | add t u iht ihu =>
      have ht : t.IsGround := h.1
      have hu : u.IsGround := h.2
      rw [normalize_add]
      exact Derivable.trans
        (Derivable.congrAdd (iht ht) (ihu hu))
        (derivable_numeral_add (PNat.toNat (Term.denote t)) (PNat.toNat (Term.denote u)))

/-- Equality of normal forms is equivalent to derivability, for ground terms. -/
theorem normalize_eq_iff_derivable {t u : Term} (ht : t.IsGround) (hu : u.IsGround) :
    normalize t = normalize u ↔ Derivable ⟨t, u⟩ := by
  constructor
  · intro h
    have ht' := derivable_normalize t ht
    have hu' := derivable_normalize u hu
    have hnu : Derivable ⟨normalize t, normalize u⟩ := by
      rw [h]
      exact Derivable.refl _
    exact Derivable.trans ht' (Derivable.trans hnu (Derivable.symm hu'))
  · intro h
    have hsem : Term.denote t = Term.denote u := h.sound (fun _ => PNat.zero)
    unfold normalize
    rw [hsem]

/-- Completeness for ground equations: derivability is exactly semantic
equality in the standard Peano algebra. -/
theorem derivable_iff_denote_eq {t u : Term} (ht : t.IsGround) (hu : u.IsGround) :
    Derivable ⟨t, u⟩ ↔ Term.denote t = Term.denote u := by
  constructor
  · intro h
    exact h.sound (fun _ => PNat.zero)
  · intro h
    apply (normalize_eq_iff_derivable ht hu).mp
    unfold normalize
    rw [h]

/-- A Boolean decision procedure for ground equations. -/
def decideEq (t u : Term) : Bool := decide (normalize t = normalize u)

/-- Correctness of the decision procedure. -/
theorem decideEq_iff {t u : Term} (ht : t.IsGround) (hu : u.IsGround) :
    decideEq t u = true ↔ Derivable ⟨t, u⟩ := by
  rw [decideEq, decide_eq_true_iff]
  exact normalize_eq_iff_derivable ht hu

/-- The normal form of `2 + 2` is `4`, by computation. -/
example : normalize (Term.add Term.two Term.two) = Term.four := rfl

/-- The decision procedure accepts `2 + 2 = 4`. -/
example : decideEq (Term.add Term.two Term.two) Term.four = true := by decide

/-- It rejects `2 + 2 = 5`, and the rejection is backed by the soundness
theorem above. -/
example : decideEq (Term.add Term.two Term.two) Term.five = false := by decide

-- Computational sanity checks, printed by `#eval` in the audit file.
#eval decideEq (Term.add Term.two Term.two) Term.four
#eval decideEq (Term.add Term.two Term.two) Term.five

end Logic
end TwoPlusTwo
