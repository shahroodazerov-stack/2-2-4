/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# Syntax and semantics of the language of arithmetic

This file defines the first-order term language with one constant (`zero`), one
unary function symbol (`succ`), one binary function symbol (`add`), and
countably many variables.  Terms are interpreted in the Peano algebra `PNat`.
The substitution lemma is the semantic backbone of the object-level proof
system developed in the next file.
-/
import TwoPlusTwo.Peano.Universal

namespace TwoPlusTwo
namespace Logic

/-- Terms of the language of arithmetic. -/
inductive Term : Type
  | var : Nat → Term
  | zero : Term
  | succ : Term → Term
  | add : Term → Term → Term
  deriving DecidableEq, Repr

namespace Term

def one : Term := succ zero
def two : Term := succ one
def three : Term := succ two
def four : Term := succ three
def five : Term := succ four

/-- The numeral term corresponding to a meta-level natural number. -/
def numeral : Nat → Term
  | 0 => zero
  | n + 1 => succ (numeral n)

/-- Interpretation of terms in the Peano algebra, relative to a variable
assignment. -/
def eval (ρ : Nat → PNat) : Term → PNat
  | var n => ρ n
  | zero => PNat.zero
  | succ t => PNat.succ (eval ρ t)
  | add t u => PNat.add (eval ρ t) (eval ρ u)

/-- Capture-avoiding substitution, represented as a function from variables to
terms.  Since the language has no binders, substitution is particularly simple. -/
def subst (σ : Nat → Term) : Term → Term
  | var n => σ n
  | zero => zero
  | succ t => succ (subst σ t)
  | add t u => add (subst σ t) (subst σ u)

/-- The semantic substitution lemma. -/
theorem eval_subst (σ : Nat → Term) (ρ : Nat → PNat) (t : Term) :
    eval ρ (subst σ t) = eval (fun n => eval ρ (σ n)) t := by
  induction t with
  | var n => rfl
  | zero => rfl
  | succ t ih => exact congrArg PNat.succ ih
  | add t u iht ihu => rw [subst, eval, eval, iht, ihu]

/-- A term is ground when it contains no variables. -/
def IsGround : Term → Prop
  | var _ => False
  | zero => True
  | succ t => t.IsGround
  | add t u => t.IsGround ∧ u.IsGround

/-- Boolean reflection of groundness, for computation. -/
def isGround : Term → Bool
  | var _ => false
  | zero => true
  | succ t => isGround t
  | add t u => isGround t && isGround u

theorem isGround_iff (t : Term) : isGround t = true ↔ t.IsGround := by
  induction t with
  | var n => simp [isGround, IsGround]
  | zero => simp [isGround, IsGround]
  | succ t ih => simpa [isGround, IsGround] using ih
  | add t u iht ihu => simp [isGround, IsGround, iht, ihu]

/-- Ground terms have a canonical interpretation, independent of the
assignment.  This is the semantic value used by the normaliser. -/
def denote (t : Term) : PNat := eval (fun _ => PNat.zero) t

/-- The semantics of a numeral term is the corresponding numeral. -/
@[simp] theorem eval_numeral (ρ : Nat → PNat) (n : Nat) :
    eval ρ (numeral n) = PNat.ofNat n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [numeral, eval, ih]; rfl

end Term

/-- A syntactic equation. -/
structure Equation where
  lhs : Term
  rhs : Term
  deriving DecidableEq, Repr

namespace Equation

/-- Smart constructor for equations. -/
def mk' (t u : Term) : Equation := ⟨t, u⟩

end Equation

end Logic
end TwoPlusTwo
