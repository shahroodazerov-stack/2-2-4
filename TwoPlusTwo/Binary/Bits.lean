/-
Copyright (c) 2026 The 2+2=4 Formalization Project
Released under the MIT license. See LICENSE for details.

# A verified ripple-carry adder

This file gives a computational proof of `2 + 2 = 4` at the level of Boolean
circuits.  Bits are little-endian lists of Booleans.  A full adder computes the
sum and carry of three input bits; a ripple-carry chain composes full adders.
The correctness theorem states that the numerical value of the output list is
the sum of the numerical values of the input lists, for *all* bit vectors, not
just the concrete instance `2 + 2`.

The final section instantiates the theorem at `2` and `4`, and `#eval` prints
the actual output bits.
-/
import TwoPlusTwo.Peano.Order

namespace TwoPlusTwo
namespace Binary

/-- A bit vector is a little-endian list of Booleans. -/
abbrev Bits := List Bool

/-- The numerical value of one bit. -/
def bitVal (b : Bool) : Nat := if b then 1 else 0

/-- The numerical value of a little-endian bit vector. -/
def val : Bits → Nat
  | [] => 0
  | b :: bs => bitVal b + 2 * val bs

/-- Exclusive or. -/
def xor (a b : Bool) : Bool := a != b

/-- The sum output of a full adder. -/
def sum (a b c : Bool) : Bool := xor (xor a b) c

/-- The carry output of a full adder. -/
def carry (a b c : Bool) : Bool := (a && b) || ((xor a b) && c)

/-- A full adder, returning `(sum, carry)`. -/
def fullAdder (a b c : Bool) : Bool × Bool := (sum a b c, carry a b c)

/-- Functional correctness of the full adder. -/
theorem fullAdder_spec (a b c : Bool) :
    bitVal (fullAdder a b c).1 + 2 * bitVal (fullAdder a b c).2 =
      bitVal a + bitVal b + bitVal c := by
  cases a <;> cases b <;> cases c <;> rfl

/-- A ripple-carry chain over a list of input pairs.  The accumulator records
the carry from the less significant position. -/
def rippleZip : List (Bool × Bool) → Bool → Bits × Bool
  | [], c => ([], c)
  | (a, b) :: ps, c =>
      let (s, c') := fullAdder a b c
      let (ss, c'') := rippleZip ps c'
      (s :: ss, c'')

/-- The length of the sum output equals the length of the input. -/
theorem rippleZip_length (pairs : List (Bool × Bool)) (c : Bool) :
    (rippleZip pairs c).1.length = pairs.length := by
  induction pairs generalizing c with
  | nil => rfl
  | cons p ps ih =>
      obtain ⟨a, b⟩ := p
      simp [rippleZip, ih]

/-- The append lemma for the value function. -/
theorem val_append (xs ys : Bits) :
    val (xs ++ ys) = val xs + 2 ^ xs.length * val ys := by
  induction xs with
  | nil => simp [val]
  | cons b bs ih =>
      rw [List.cons_append, val, val, ih, List.length_cons, Nat.pow_succ]
      rw [Nat.mul_comm (2 ^ bs.length) 2, Nat.mul_assoc]
      omega

/-- Appending zeros does not change the value. -/
theorem val_replicate_false (n : Nat) : val (List.replicate n false) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [List.replicate, val, bitVal, ih]

/-- Padding with zeros to a larger width does not change the value. -/
def pad (n : Nat) (bs : Bits) : Bits :=
  bs ++ List.replicate (n - bs.length) false

theorem val_pad (n : Nat) (bs : Bits) : val (pad n bs) = val bs := by
  unfold pad
  rw [val_append, val_replicate_false, Nat.mul_zero, Nat.add_zero]

theorem pad_length (n : Nat) (bs : Bits) (h : bs.length ≤ n) : (pad n bs).length = n := by
  unfold pad
  rw [List.length_append, List.length_replicate]
  omega

/-- Correctness of the ripple-carry chain. -/
theorem rippleZip_spec (pairs : List (Bool × Bool)) (c : Bool) :
    val (rippleZip pairs c).1 + 2 ^ pairs.length * bitVal (rippleZip pairs c).2 =
      val (pairs.map Prod.fst) + val (pairs.map Prod.snd) + bitVal c := by
  induction pairs generalizing c with
  | nil => simp [rippleZip, val]
  | cons p ps ih =>
      obtain ⟨a, b⟩ := p
      simp only [rippleZip, List.map_cons, List.length_cons, val]
      -- Unfold the two `let` bindings introduced by `rippleZip`.
      generalize hc : fullAdder a b c = sc at *
      obtain ⟨s, c'⟩ := sc
      generalize hc' : rippleZip ps c' = sc' at *
      obtain ⟨ss, c''⟩ := sc'
      simp only at hc hc' ⊢
      have hfull := fullAdder_spec a b c
      rw [hc] at hfull
      simp only at hfull
      have ih' := ih c'
      rw [hc'] at ih'
      simp only at ih'
      rw [Nat.pow_succ, Nat.mul_comm (2 ^ ps.length) 2, Nat.mul_assoc]
      omega

/-- Add two bit vectors, retaining the final carry as an extra most-significant
bit. -/
def addAux (w : Nat) (a b : Bits) : Bits :=
  let pairs := List.zip (pad w a) (pad w b)
  let (s, c) := rippleZip pairs false
  s ++ [c]

/-- Value correctness of the padded adder. -/
theorem val_addAux (w : Nat) (a b : Bits) (ha : a.length ≤ w) (hb : b.length ≤ w) :
    val (addAux w a b) = val a + val b := by
  unfold addAux
  let pairs := List.zip (pad w a) (pad w b)
  let s := (rippleZip pairs false).1
  let c := (rippleZip pairs false).2
  have hpa : (pad w a).length = w := pad_length w a ha
  have hpb : (pad w b).length = w := pad_length w b hb
  have hzip : pairs.length = w := by
    simp [pairs, List.length_zip, hpa, hpb]
  have hfst : pairs.map Prod.fst = pad w a := by
    simp [pairs, List.map_fst_zip, hpa, hpb]
  have hsnd : pairs.map Prod.snd = pad w b := by
    simp [pairs, List.map_snd_zip, hpa, hpb]
  have hspec := rippleZip_spec pairs false
  rw [hzip, hfst, hsnd] at hspec
  simp only [bitVal, Bool.false_eq_true, ite_false, Nat.add_zero] at hspec
  rw [val_pad, val_pad] at hspec
  have hlen : s.length = w := by
    simp [s, pairs, rippleZip_length, hzip]
  have hval : val (s ++ [c]) = val s + 2 ^ s.length * bitVal c := by
    rw [val_append]
    simp [val]
  rw [hval, hlen]
  exact hspec

/-- The public adder: use one more bit than the larger input, so that the final
carry is representable. -/
def add (a b : Bits) : Bits :=
  addAux (Nat.max a.length b.length) a b

/-- Correctness of the public adder for all bit vectors. -/
theorem val_add (a b : Bits) : val (add a b) = val a + val b := by
  unfold add
  exact val_addAux _ a b (Nat.le_max_left _ _) (Nat.le_max_right _ _)

/-- The two-bit encoding of `2`: little-endian `[false, true]`. -/
def twoBits : Bits := [false, true]

/-- The three-bit encoding of `4`: little-endian `[false, false, true]`. -/
def fourBits : Bits := [false, false, true]

/-- The five-bit encoding of `5`. -/
def fiveBits : Bits := [true, false, true]

/-- Concrete computation: the ripple-carry adder adds `2` and `2` to get `4`. -/
example : add twoBits twoBits = fourBits := rfl

/-- The value theorem instantiated at `2 + 2`. -/
example : val (add twoBits twoBits) = 4 := by
  rw [val_add]
  rfl

/-- The adder rejects `2 + 2 = 5` at the level of values. -/
example : val (add twoBits twoBits) ≠ 5 := by
  rw [val_add]
  decide

-- The actual output bits, printed for inspection.
#eval add twoBits twoBits
#eval val (add twoBits twoBits)

end Binary
end TwoPlusTwo
