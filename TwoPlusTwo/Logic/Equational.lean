/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# An object-level equational proof system

This file defines a small equational calculus for the language of arithmetic and
proves its soundness with respect to the standard Peano algebra.  The calculus
has the usual rules of equational logic (reflexivity, symmetry, transitivity,
congruence for the function symbols) together with the two recursion equations
for addition.

The concrete derivation `derivable_two_add_two` is a genuine proof object: it is
not obtained by evaluation or by appealing to Lean's built-in arithmetic.  The
soundness theorem then connects it to semantics.
-/
import TwoPlusTwo.Logic.Syntax

namespace TwoPlusTwo
namespace Logic

/-- Derivability in the equational theory of addition. -/
inductive Derivable : Equation → Prop
  | refl (t : Term) : Derivable ⟨t, t⟩
  | symm {t u : Term} : Derivable ⟨t, u⟩ → Derivable ⟨u, t⟩
  | trans {t u v : Term} : Derivable ⟨t, u⟩ → Derivable ⟨u, v⟩ → Derivable ⟨t, v⟩
  | congrSucc {t u : Term} : Derivable ⟨t, u⟩ → Derivable ⟨Term.succ t, Term.succ u⟩
  | congrAdd {t u v w : Term} :
      Derivable ⟨t, u⟩ → Derivable ⟨v, w⟩ → Derivable ⟨Term.add t v, Term.add u w⟩
  | addZero (t : Term) : Derivable ⟨Term.add t Term.zero, t⟩
  | addSucc (t u : Term) :
      Derivable ⟨Term.add t (Term.succ u), Term.succ (Term.add t u)⟩

namespace Derivable

/-- The equational calculus is sound in the standard Peano algebra: every
derivable equation is true under every assignment. -/
theorem sound {e : Equation} (h : Derivable e) (ρ : Nat → PNat) :
    Term.eval ρ e.lhs = Term.eval ρ e.rhs := by
  induction h with
  | refl t => rfl
  | symm _ ih => exact ih.symm
  | trans _ _ ih1 ih2 => exact ih1.trans ih2
  | congrSucc _ ih => exact congrArg PNat.succ ih
  | congrAdd _ _ ih1 ih2 => simp [Term.eval, ih1, ih2]
  | addZero t => exact PNat.add_zero _
  | addSucc t u => exact PNat.add_succ _ _

/-- The calculus is closed under substitution.  This is the syntactic
counterpart of the semantic substitution lemma. -/
theorem subst {e : Equation} (h : Derivable e) (σ : Nat → Term) :
    Derivable ⟨Term.subst σ e.lhs, Term.subst σ e.rhs⟩ := by
  induction h with
  | refl t => exact Derivable.refl (Term.subst σ t)
  | symm _ ih => exact Derivable.symm ih
  | trans _ _ ih1 ih2 => exact Derivable.trans ih1 ih2
  | congrSucc _ ih => exact Derivable.congrSucc ih
  | congrAdd _ _ ih1 ih2 => exact Derivable.congrAdd ih1 ih2
  | addZero t => exact Derivable.addZero (Term.subst σ t)
  | addSucc t u => exact Derivable.addSucc (Term.subst σ t) (Term.subst σ u)

end Derivable

/-- The equational theory is consistent: it does not prove `0 = 1`. -/
theorem consistent : ¬ Derivable ⟨Term.zero, Term.succ Term.zero⟩ := by
  intro h
  have hsem := h.sound (fun _ => PNat.zero)
  exact PNat.zero_ne_succ PNat.zero hsem

/-- A genuine derivation of `2 + 2 = 4` in the object calculus.  The proof
proceeds by two applications of the successor recursion equation, followed by
the zero recursion equation, with congruence and transitivity. -/
theorem derivable_two_add_two :
    Derivable ⟨Term.add Term.two Term.two, Term.four⟩ :=
  Derivable.trans (Derivable.addSucc Term.two Term.one)
    (Derivable.trans
      (Derivable.congrSucc (Derivable.addSucc Term.two Term.zero))
      (Derivable.congrSucc (Derivable.congrSucc (Derivable.addZero Term.two))))

/-- Semantic reading of the object-level derivation. -/
theorem derivable_two_add_two_semantics :
    Term.eval (fun _ => PNat.zero) (Term.add Term.two Term.two) = PNat.four :=
  derivable_two_add_two.sound _

/-- The calculus does not prove `2 + 2 = 5`; this is a consequence of
soundness, not a brute-force search. -/
theorem not_derivable_two_add_two_eq_five :
    ¬ Derivable ⟨Term.add Term.two Term.two, Term.five⟩ := by
  intro h
  have hsem := h.sound (fun _ => PNat.zero)
  have h45 : (PNat.four ≠ PNat.five) := by decide
  exact h45 hsem

/-- The derivation remains valid after an arbitrary substitution.  As a
concrete instance, substituting the numeral `3` for every variable yields the
same ground theorem. -/
theorem derivable_two_add_two_after_subst :
    Derivable ⟨Term.add Term.two Term.two, Term.four⟩ := by
  have h := derivable_two_add_two.subst (fun _ => Term.three)
  simpa [Term.subst, Term.two, Term.one, Term.zero, Term.three, Term.four] using h

end Logic
end TwoPlusTwo
