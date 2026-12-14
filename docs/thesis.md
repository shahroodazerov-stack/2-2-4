# Abstract

This thesis presents a machine-checked study of the identity

$$
2 + 2 = 4.
$$

The identity is elementary, but it is not isolated.  It sits at the intersection
of arithmetic, logic, type theory, computation, set theory, and universal
algebra.  We formalize six independent proofs of the identity in Lean 4:

1. a direct computation in the initial algebra of the Peano signature;
2. an object-level derivation in a sound equational calculus;
3. a definitional equality for Church numerals in dependent type theory;
4. a correctness theorem for a verified ripple-carry Boolean adder;
5. a proof in a finite-rank von Neumann set-theoretic model;
6. a proof in every additive monoid with a distinguished unit.

The development contains no `sorry`, no `admit`, and no user-declared axioms.
Every theorem is checked by Lean's kernel.  The primary theorem,
`TwoPlusTwo.main`, has no axiom dependencies at all.  The repository includes a
normalizer and a proved-correct decision procedure for ground equations, a
categoricity theorem for Dedekind–Peano structures, and a machine-readable audit
of every central result.

The thesis is deliberately both foundational and methodological.  It is a
small theorem used as a lens: the point is not that `2 + 2 = 4` is difficult,
but that the *same* proposition admits materially different proofs, and that a
proof assistant can make the differences precise.

---

# 1. Introduction

## 1.1 The question

What does it mean to prove that $2+2=4$?  The question has a trivial answer
and a deep one.  The trivial answer is that the numerals are defined so that
the equation computes.  The deep answer is that the equation is a meeting point
for several foundational programs:

- **Arithmetic.**  The Peano axioms describe the natural numbers up to
  isomorphism.  The equation is a theorem of the initial algebra.
- **Logic.**  The equation can be derived from recursion equations in a formal
  proof calculus, independently of evaluation.
- **Type theory.**  The Church encoding represents numerals as iterators, and
  the equation becomes a definitional equality.
- **Computation.**  A Boolean circuit computes the sum; correctness is a theorem
  about all inputs, not a test of one input.
- **Set theory.**  The finite von Neumann ordinals realize the natural numbers
  as sets, and the equation holds in that model.
- **Universal algebra.**  The equation is an associativity identity, valid in
  every additive monoid with a unit.

A single formal system can host all six developments.  This thesis does so in
Lean 4 and keeps the interfaces between them explicit.

## 1.2 Historical orientation

The history of $2+2=4$ is the history of the concept of number.  Egyptian and
Babylonian scribes computed with concrete quantities; Euclid's *Elements* treated
numbers geometrically; Frege and Russell sought to reduce arithmetic to logic;
Peano isolated the successor axioms; Dedekind proved that the second-order
axioms are categorical; Hilbert asked for consistency proofs; Gödel showed the
limits of formal arithmetic; Gentzen and Prawitz developed natural deduction;
Curry, Howard, and de Bruijn discovered the correspondence between proofs and
programs.

Whitehead and Russell's *Principia Mathematica* famously reaches
$1+1=2$ only after a long preliminary development.  The present work is not a
reduction of arithmetic to logic in that sense.  It is a *mechanized comparative
study*: each foundation is represented by a precise Lean development, and the
relations between the representations are proved as theorems.

## 1.3 Contributions

The repository makes the following contributions.

- **A self-contained Peano development.**  The type `PNat` is defined
  inductively, with addition, multiplication, order, and numeral translations.
  The usual algebraic laws are proved from the constructors.  A categoricity
  theorem shows that every Dedekind–Peano structure is isomorphic to `PNat`.
- **An object-level proof system.**  The inductive type `Logic.Derivable`
  contains derivations in an equational calculus with substitution, congruence,
  and the two recursion equations for addition.  Soundness is proved relative to
  `PNat`.  A concrete derivation of `2 + 2 = 4` is constructed, and the
  non-derivability of `2 + 2 = 5` follows from soundness.
- **A verified normalizer and decision procedure.**  Every ground term is
  proved derivably equal to a numeral.  Equality of normal forms is equivalent
  to derivability, and the resulting Boolean procedure is proved correct.
- **A type-theoretic proof.**  Church numerals are defined by impredicative
  quantification.  `cadd ctwo ctwo = cfour` holds by `rfl`, and the translation
  to `Nat` is proved to be a homomorphism.
- **A computational proof.**  A full adder and a ripple-carry chain are defined
  on little-endian Boolean lists.  The theorem `Binary.val_add` states that the
  value of the output is the sum of the values of the inputs for all bit
  vectors.
- **A set-theoretic model.**  The finite von Neumann ordinals are represented as
  predicates, membership is proved to coincide with order, and the image of the
  representation is equipped with a `PeanoStruct`.  The categoricity theorem
  then yields the identity in the model.
- **An algebraic proof.**  A minimal `AddMonoidWithOne` class is introduced, and
  `2 + 2 = 4` is proved from associativity alone.
- **A reproducibility and audit layer.**  The repository contains a CI workflow,
  audit commands, a no-`sorry` check, and a generated audit transcript.

## 1.4 What is not claimed

This thesis does **not** prove the consistency of full Peano arithmetic from
nothing.  Gödel's second incompleteness theorem rules out such a proof inside
PA itself.  The consistency theorem in this development concerns a specific
equational fragment, and it is proved by exhibiting a model in the ambient type
theory.  Likewise, the von Neumann development is a finite-rank set-theoretic
model inside Lean's type theory; it is not a formalization of ZF and does not
yield a proof of Con(ZF).

The thesis also does not claim that the six proofs are independent in the sense
of using disjoint axioms.  They share the ambient kernel and the Peano
development where convenient.  The claim is that they are *conceptually*
different proofs, with different proof objects, different computational
content, and different foundational readings.

---

# 2. Foundations and methodology

## 2.1 Lean 4 and dependent type theory

Lean 4 is a dependently typed programming language and proof assistant based on
the Calculus of Constructions with inductive types, quotient types, and a
universe hierarchy.  Propositions are types; proofs are terms.  A theorem is
accepted when its proof term type-checks against the statement in the kernel.

The project uses only the Lean core library, not Mathlib.  This is a deliberate
choice.  It keeps the dependency footprint small, makes the build fast and
reproducible, and forces the arithmetic to be developed from first principles.
The toolchain is pinned in `lean-toolchain`:

```text
leanprover/lean4:v4.36.0
```

The build is described by `lakefile.toml` and requires no external packages.

## 2.2 The de Bruijn criterion

A proof assistant satisfies the *de Bruijn criterion* when its trusted kernel is
small and all complex automation produces proof terms that the kernel checks.
Lean's elaborator, simplifier, and tactics are not trusted; they construct terms
that are re-checked.

This project follows the criterion in practice:

- There are no `sorry` or `admit` declarations.
- There are no user-declared axioms.
- The audit commands use `#print axioms` to display the axioms on which each
  theorem depends.
- The primary theorem depends on no axioms at all.

The audit output is reproduced in Section 9 and in `docs/audit.txt`.

## 2.3 Axioms and classical reasoning

Lean's core includes three standard axioms that can appear in proofs:
`propext` (propositional extensionality), `Quot.sound` (quotient soundness), and
`Classical.choice` (choice).  They are not `sorry`; they are part of the
foundational contract of Lean.

The concrete Peano theorem, the Church-numeral theorem, the object-level
derivation, and the primary theorem are axiom-free.  Some metatheorems use
`propext` because they quantify over propositions or use subtype extensionality.
The set-theoretic model additionally uses `Classical.choice` to choose a
preimage of a set under the numeral representation.  These dependencies are
reported honestly by the audit.

## 2.4 Reproducibility

The repository is designed to be reproduced from a clean checkout:

```bash
curl -sSf https://elan.lean-lang.org/elan-init.sh | sh -s -- -y
lake build
lake env lean TwoPlusTwo/Audit.lean
```

The CI workflow runs the build and the audit on every push and pull request.
The `scripts/verify.sh` script performs the same checks locally, including a
scan for `sorry` and `admit`.

---

# 3. The initial Peano algebra

## 3.1 The type of numerals

The type `PNat` is the initial algebra of the signature with one constant and one
unary operation:

```lean
inductive PNat : Type
  | zero : PNat
  | succ : PNat → PNat
```

The numerals are defined explicitly:

```lean
def one   : PNat := succ zero
def two   : PNat := succ one
def three : PNat := succ two
def four  : PNat := succ three
def five  : PNat := succ four
```

Using explicit definitions, rather than only typeclass literals, keeps the
computation transparent to the kernel.

## 3.2 Addition and its laws

Addition is defined by recursion on the second argument:

```lean
def add : PNat → PNat → PNat
  | a, zero     => a
  | a, succ b   => succ (add a b)
```

The two recursion equations hold definitionally.  The left unit law,
associativity, and commutativity require induction:

```lean
theorem zero_add (a : PNat) : zero + a = a
theorem add_assoc (a b c : PNat) : a + b + c = a + (b + c)
theorem add_comm (a b : PNat) : a + b = b + a
```

Cancellation follows by induction:

```lean
theorem add_right_cancel {a b c : PNat} (h : a + c = b + c) : a = b
theorem add_left_cancel  {a b c : PNat} (h : c + a = c + b) : a = b
```

Multiplication is defined similarly, and the distributive laws, associativity,
commutativity, and unit laws are proved.  The development also proves that the
numeral embedding `ofNat : Nat → PNat` is an injective semiring homomorphism,
with inverse `toNat`.

## 3.3 The main computation

The central theorem of the Peano chapter is a definitional computation:

```lean
theorem two_add_two : two + two = four := rfl
```

The proof term is `rfl` because the recursion equations reduce the left-hand side
to the right-hand side.  This is not a weakness; it is the computational content
of the initial algebra.  The point of the surrounding development is to show
that the same proposition also has non-computational proofs.

A second proof unfolds the computation explicitly:

```lean
theorem two_add_two_explicit : two + two = four := by
  rw [show two = succ one from rfl]
  rw [add_succ]
  rw [show one = succ zero from rfl]
  rw [add_succ]
  rw [add_zero]
  rfl
```

## 3.4 Order

The order is defined intrinsically:

$$
a \le b \quad \Longleftrightarrow \quad \exists c,\ a + c = b.
$$

The development proves reflexivity, transitivity, antisymmetry, totality,
compatibility with addition, and decidability.  The key transport theorem is

```lean
theorem le_iff_toNat {a b : PNat} : a ≤ b ↔ toNat a ≤ toNat b
```

Order is not needed for the main identity, but it demonstrates that the Peano
algebra supports the full arithmetic structure, not just addition.

## 3.5 Categoricity

A `PeanoStruct` is a type with a distinguished zero, a successor, the two
separation axioms, and the second-order induction principle:

```lean
structure PeanoStruct where
  Carrier : Type u
  zero : Carrier
  succ : Carrier → Carrier
  succ_inj : Function.Injective succ
  succ_ne_zero : ∀ x, succ x ≠ zero
  induction : ∀ P : Carrier → Prop,
    P zero → (∀ x, P x → P (succ x)) → ∀ x, P x
```

The unique morphism from `PNat` to a Peano structure is defined by recursion:

```lean
def fold (P : PeanoStruct) : PNat → P.Carrier
  | PNat.zero   => P.zero
  | PNat.succ n => P.succ (fold n)
```

The proof of categoricity has two directions.  Surjectivity is proved by
induction in the target structure.  Injectivity uses the separation axioms:
`succ` is injective, and no successor is zero.  Hence `fold` is a bijection.

Addition in an arbitrary Peano structure is transported along the bijection:

```lean
noncomputable def add (P : PeanoStruct) (x y : P.Carrier) : P.Carrier :=
  fold P (toPNat P x + toPNat P y)
```

The recursion equations, associativity, and commutativity follow from the
corresponding laws in `PNat`.  The main theorem holds in every Peano structure:

```lean
theorem PeanoStruct.two_add_two (P : PeanoStruct) :
    add P (fold P PNat.two) (fold P PNat.two) = fold P PNat.four
```

This is a precise sense in which `2 + 2 = 4` is not an accident of the chosen
representation.

---

# 4. Object-level equational logic

## 4.1 Syntax and semantics

The term language has variables, zero, successor, and addition:

```lean
inductive Term : Type
  | var : Nat → Term
  | zero : Term
  | succ : Term → Term
  | add : Term → Term → Term
```

Terms are interpreted in `PNat` under a variable assignment
$\rho : \mathbb{N} \to \mathrm{PNat}$:

```lean
def eval (ρ : Nat → PNat) : Term → PNat
  | var n      => ρ n
  | zero       => PNat.zero
  | succ t     => PNat.succ (eval ρ t)
  | add t u    => PNat.add (eval ρ t) (eval ρ u)
```

Substitution is a function from variables to terms.  The semantic substitution
lemma is proved by induction:

$$
\llbracket t[\sigma] \rrbracket_\rho
  = \llbracket t \rrbracket_{\lambda n.\, \llbracket \sigma(n) \rrbracket_\rho}.
$$

## 4.2 Derivations

The equational calculus is an inductive family indexed by equations:

```lean
inductive Derivable : Equation → Prop
  | refl (t) : Derivable ⟨t, t⟩
  | symm : Derivable ⟨t, u⟩ → Derivable ⟨u, t⟩
  | trans : Derivable ⟨t, u⟩ → Derivable ⟨u, v⟩ → Derivable ⟨t, v⟩
  | congrSucc : Derivable ⟨t, u⟩ → Derivable ⟨succ t, succ u⟩
  | congrAdd : Derivable ⟨t, u⟩ → Derivable ⟨v, w⟩ →
      Derivable ⟨add t v, add u w⟩
  | addZero (t) : Derivable ⟨add t zero, t⟩
  | addSucc (t u) : Derivable ⟨add t (succ u), succ (add t u)⟩
```

The rules are the standard rules of equational logic together with the two
recursion equations for addition.  The calculus is closed under substitution by
an induction on derivations.

## 4.3 Soundness and consistency

Soundness is proved by induction on the derivation:

```lean
theorem Derivable.sound {e : Equation} (h : Derivable e) (ρ : Nat → PNat) :
    Term.eval ρ e.lhs = Term.eval ρ e.rhs
```

Consistency follows immediately: if `0 = 1` were derivable, it would hold in
`PNat`, where it does not.

```lean
theorem consistent : ¬ Derivable ⟨Term.zero, Term.succ Term.zero⟩
```

This is a relative consistency result for the equational fragment: the fragment
is consistent because `PNat` is a model.

## 4.4 A concrete derivation

The proof of `2 + 2 = 4` is a concrete derivation tree, not an appeal to
evaluation:

```lean
theorem derivable_two_add_two :
    Derivable ⟨Term.add Term.two Term.two, Term.four⟩ :=
  Derivable.trans (Derivable.addSucc Term.two Term.one)
    (Derivable.trans
      (Derivable.congrSucc (Derivable.addSucc Term.two Term.zero))
      (Derivable.congrSucc (Derivable.congrSucc (Derivable.addZero Term.two))))
```

Reading from the inside out: the two successor equations expose the two
successors of the second summand, and the zero equation removes the final
`+ 0`.  Congruence and transitivity assemble the steps.

The non-derivability of `2 + 2 = 5` is not a separate search; it follows from
soundness and the fact that `4 ≠ 5` in `PNat`:

```lean
theorem not_derivable_two_add_two_eq_five :
    ¬ Derivable ⟨Term.add Term.two Term.two, Term.five⟩
```

## 4.5 Normalization and ground completeness

For ground terms, evaluation is a normalizer.  The normal form of `t` is the
numeral of its value:

```lean
def normalize (t : Term) : Term :=
  Term.numeral (PNat.toNat (Term.denote t))
```

The development proves:

- `derivable_normalize`: every ground term is derivably equal to its normal form;
- `normalize_eq_iff_derivable`: equality of normal forms is equivalent to
  derivability;
- `derivable_iff_denote_eq`: derivability is equivalent to semantic equality;
- `decideEq_iff`: the Boolean procedure `decideEq` is correct.

The completeness direction is the interesting one.  It uses the derivable
numeral-addition lemma

$$
\vdash \underline{m} + \underline{n} = \underline{m+n},
$$

which is proved by induction on $n$ from the two recursion equations.  This is
a small but genuine completeness theorem for the ground equational theory.

---

# 5. Church numerals and type theory

## 5.1 The encoding

In the impredicative encoding, a numeral is a polymorphic iterator:

```lean
def CNat : Type 1 := (α : Type) → (α → α) → α → α

def czero : CNat := fun _ _ x => x
def csucc (n : CNat) : CNat := fun α f x => f (n α f x)
def cadd (m n : CNat) : CNat := fun α f x => m α f (n α f x)
```

The numeral `2` is `csucc (csucc czero)`, and `4` is four successors of zero.

## 5.2 Definitional equality

The identity is a definitional equality:

```lean
theorem cadd_two_two : cadd ctwo ctwo = cfour := rfl
```

This is a different proof from the Peano computation.  It is a fact about
function composition: applying `f` twice and then twice again is applying `f`
four times.  The proof term is checked by the kernel's reduction machinery, not
by induction on an inductive datatype.

## 5.3 Translation to arithmetic

To connect the encoding to the Peano development, define the standard
interpretation:

```lean
def toNat (c : CNat) : Nat := c Nat (fun n => n + 1) 0
```

The development proves that canonical numerals translate correctly and that
Church addition is a homomorphism:

```lean
theorem toNat_cnum (n : Nat) : toNat (cnum n) = n
theorem cadd_cnum (m n : Nat) : cadd (cnum m) (cnum n) = cnum (m + n)
theorem toNat_cadd_cnum (m n : Nat) :
    toNat (cadd (cnum m) (cnum n)) = m + n
```

Commutativity and associativity on canonical numerals follow.  Multiplication is
also defined by composition of iterators, with correctness theorem
`cmul_cnum`.

## 5.4 What definitional equality buys

The Church proof is short because the encoding is designed so that computation
is definitional.  The Peano proof is short for the same reason.  The contrast is
instructive: both are `rfl` proofs, but they compute in different algebras.  The
translation theorem is what makes the relationship precise.

---

# 6. Boolean circuits and computation

## 6.1 Bits and values

A bit vector is a little-endian list of Booleans:

```lean
abbrev Bits := List Bool

def bitVal (b : Bool) : Nat := if b then 1 else 0

def val : Bits → Nat
  | []      => 0
  | b :: bs => bitVal b + 2 * val bs
```

The encoding of `2` is `[false, true]`; the encoding of `4` is
`[false, false, true]`.

## 6.2 Full adder

A full adder computes the sum and carry of three bits:

```lean
def sum (a b c : Bool) : Bool := xor (xor a b) c
def carry (a b c : Bool) : Bool := (a && b) || ((xor a b) && c)
def fullAdder (a b c : Bool) : Bool × Bool := (sum a b c, carry a b c)
```

Its specification is a theorem, proved by exhaustive case analysis on the three
Boolean inputs:

```lean
theorem fullAdder_spec (a b c : Bool) :
    bitVal (fullAdder a b c).1 + 2 * bitVal (fullAdder a b c).2 =
      bitVal a + bitVal b + bitVal c
```

## 6.3 Ripple carry

A ripple-carry chain processes a list of input pairs:

```lean
def rippleZip : List (Bool × Bool) → Bool → Bits × Bool
  | [], c => ([], c)
  | (a, b) :: ps, c =>
      let (s, c') := fullAdder a b c
      let (ss, c'') := rippleZip ps c'
      (s :: ss, c'')
```

The correctness invariant is:

$$
\operatorname{val}(\text{sum}) + 2^{n} \cdot \operatorname{bitVal}(\text{carry})
  = \operatorname{val}(\text{left}) + \operatorname{val}(\text{right}) + \operatorname{bitVal}(c).
$$

It is proved by induction on the list of pairs, using `fullAdder_spec` and the
arithmetic identity $2^{n+1} = 2 \cdot 2^n$.  The final adder pads both inputs
to the same width and retains the final carry as an extra bit:

```lean
theorem val_add (a b : Bits) : val (add a b) = val a + val b
```

This theorem holds for all bit vectors.  The concrete identity `2 + 2 = 4` is an
instance:

```lean
example : add twoBits twoBits = fourBits := rfl
example : val (add twoBits twoBits) = 4 := by rw [val_add]; rfl
```

The circuit proof is a proof of *functional correctness*, not a test.  The
`#eval` output in the audit (`[false, false, true]` and `4`) is a sanity check,
not the proof.

---

# 7. The von Neumann model

## 7.1 Finite ordinals as sets

The finite von Neumann ordinal $n$ is defined by

$$
0 = \varnothing, \qquad n+1 = n \cup \{n\}.
$$

The development represents a set as a predicate on `PNat`:

```lean
def V : PNat → PNat → Prop
  | PNat.zero, _ => False
  | PNat.succ n, m => m = n ∨ V n m
```

Thus `V n m` means $m \in n$.  The basic membership theorem is

```lean
theorem mem_V_iff (n m : PNat) : V n m ↔ PNat.toNat m < PNat.toNat n
```

The proof is by induction on $n$.  It uses the fact that a natural number less
than $n+1$ is either less than $n$ or equal to $n$.

## 7.2 Structural properties

The development proves:

- no numeral belongs to zero;
- every numeral belongs to its successor;
- membership is transitive (`V_transitive`);
- the map $n \mapsto V n$ is injective (`V_injective`).

Injectivity is proved without extensionality axioms for sets.  If `V a = V b`,
then `a ∈ V a ↔ a ∈ V b`, and similarly for `b`.  The membership
characterization turns these into inequalities among natural numbers; the
antisymmetry of `<` gives `a = b`.

## 7.3 A Peano structure on the image

The image of `V` is a subtype:

```lean
abbrev VSet : Type := { s : PNat → Prop // ∃ n, V n = s }
```

On this subtype, zero is `V 0` and successor is `V (n+1)` for a chosen preimage
of a set.  The choice is eliminated by injectivity of `V`.  The development
proves:

```lean
theorem succ_injective : Function.Injective succ
theorem succ_ne_zero (x : VSet) : succ x ≠ zero
theorem induction (P : VSet → Prop) : P zero →
    (∀ x, P x → P (succ x)) → ∀ x, P x
```

Packaging these fields gives a `PeanoStruct`, and the categoricity theorem from
Section 3 yields

```lean
theorem SetModel.VSet.two_add_two :
    PeanoStruct.add peano
        (PeanoStruct.fold peano PNat.two) (PeanoStruct.fold peano PNat.two) =
      PeanoStruct.fold peano PNat.four
```

This is a set-theoretic proof in the precise sense that the carriers are sets
represented by predicates, membership is defined by the von Neumann recursion,
and the Peano operations are defined on the resulting subtype.  It is a
finite-rank model inside Lean's type theory, not a formalization of ZF.

---

# 8. Universal algebra

The identity is an associativity statement.  Define a minimal additive monoid
with a unit:

```lean
class AddMonoidWithOne (α : Type) extends AddMonoid α where
  one : α
```

The numerals are

```lean
def two   : α := add one one
def three : α := add two one
def four  : α := add three one
```

and the theorem is

```lean
theorem two_add_two : add two two = four := by
  simp [two, three, four, AddMonoid.add_assoc]
```

No commutativity is used.  The theorem is instantiated in `Nat`, in `PNat`, and
in the monoid of endofunctions under composition.  The endofunction instance is
the algebraic counterpart of the Church-numeral computation: applying a function
twice and then twice again is applying it four times.

---

# 9. Verification results

## 9.1 Build

The project builds with Lean 4.36.0:

```text
$ lake build
Build completed successfully (24 jobs).
```

The build includes the umbrella module `TwoPlusTwo` and its dependencies.  The
audit module is built separately:

```text
$ lake env lean TwoPlusTwo/Audit.lean
```

## 9.2 Axiom audit

The current audit output is:

```text
'TwoPlusTwo.PNat.two_add_two' does not depend on any axioms
'TwoPlusTwo.PNat.add_comm' does not depend on any axioms
'TwoPlusTwo.Logic.derivable_two_add_two' does not depend on any axioms
'TwoPlusTwo.Logic.consistent' depends on axioms: [propext]
'TwoPlusTwo.Logic.normalize_eq_iff_derivable' depends on axioms: [propext]
'TwoPlusTwo.Logic.decideEq_iff' depends on axioms: [propext]
'TwoPlusTwo.Church.cadd_two_two' does not depend on any axioms
'TwoPlusTwo.Binary.val_add' depends on axioms: [propext, Quot.sound]
'TwoPlusTwo.Algebra.AddMonoidWithOne.two_add_two' depends on axioms: [propext]
'TwoPlusTwo.SetModel.VSet.two_add_two' depends on axioms: [propext, Classical.choice, Quot.sound]
'TwoPlusTwo.PeanoStruct.two_add_two' depends on axioms: [Classical.choice]
'TwoPlusTwo.main' does not depend on any axioms
```

The dependencies are standard Lean axioms, not `sorry`.  The primary theorem
`TwoPlusTwo.main` is axiom-free.  The `propext` dependencies in the metatheory
come from propositional extensionality in subtype and equality reasoning; they
are expected and documented.  The categoricity theorem
`PeanoStruct.two_add_two` depends only on `Classical.choice`, which is used in
the construction of the inverse of the unique homomorphism.

## 9.3 No `sorry`

The repository contains no `sorry`, `admit`, or user-declared `axiom`
declarations in the Lean sources.  The verification script checks this
mechanically:

```text
$ ./scripts/verify.sh
No sorry/admit/axiom declarations found.
```

## 9.4 Computational checks

The audit prints:

```text
4
true
false
[false, false, true]
4
4
4
```

These are, respectively: the value of `2 + 2` in `PNat`; acceptance of
`2 + 2 = 4` by the decision procedure; rejection of `2 + 2 = 5`; the output bits
of the adder; the value of the output; the translation of the Church numeral
`2 + 2`; and the translation of `2 * 2`.

## 9.5 Theorem index

| Result | Module | Statement |
|---|---|---|
| Peano computation | `Peano/Core.lean` | `PNat.two_add_two` |
| Categoricity | `Peano/Universal.lean` | `PeanoStruct.two_add_two` |
| Object derivation | `Logic/Equational.lean` | `derivable_two_add_two` |
| Soundness | `Logic/Equational.lean` | `Derivable.sound` |
| Consistency | `Logic/Equational.lean` | `consistent` |
| Ground completeness | `Logic/Normalization.lean` | `derivable_iff_denote_eq` |
| Decision procedure | `Logic/Normalization.lean` | `decideEq_iff` |
| Church numerals | `Church/Numerals.lean` | `cadd_two_two` |
| Church translation | `Church/Numerals.lean` | `toNat_cadd_cnum` |
| Boolean adder | `Binary/Bits.lean` | `val_add` |
| Set model | `SetModel/VonNeumann.lean` | `VSet.two_add_two` |
| Universal algebra | `Algebra/AddMonoid.lean` | `AddMonoidWithOne.two_add_two` |
| Primary theorem | `TwoPlusTwo.lean` | `TwoPlusTwo.main` |

---

# 10. Discussion

## 10.1 What the comparison shows

The six proofs are not merely six copies of the same argument.  They have
different proof objects and different computational behavior.

- The Peano proof is a computation in an inductive algebra.
- The equational proof is a derivation tree with explicit symmetry,
  transitivity, congruence, and substitution steps.
- The Church proof is a definitional equality between higher-order functions.
- The Boolean proof is an induction over bit vectors with a carry invariant.
- The set-theoretic proof is a model construction followed by categoricity.
- The algebraic proof is an associativity calculation in an arbitrary monoid.

The translation theorems between these worlds are often more informative than
the identity itself.  `toNat_cadd_cnum`, `val_add`, `mem_V_iff`, and
`PeanoStruct.add_fold` are examples.

## 10.2 Formal versus informal proof

An informal proof of $2+2=4$ typically says: "two plus two is four by
definition."  A formal proof must specify the definition, the logic, and the
representation.  The six developments make those choices explicit.  This is the
main methodological value of the exercise: the identity is simple enough that
every foundational commitment is visible.

## 10.3 Limits and trust

Lean's kernel is the trusted base.  The project relies on the standard Lean
axioms for some metatheorems, and it relies on the correctness of the Lean
implementation.  It does not verify the compiler or the kernel.  These are
standard trust assumptions in proof engineering.

The development is also not a formalization of all of mathematics.  It is a
carefully scoped study of one identity in six foundational settings.

## 10.4 Future work

Natural extensions include:

- a formalization of first-order PA with quantifiers and the induction schema;
- a proof of the completeness theorem for equational logic (Birkhoff's theorem);
- a formalized compiler from arithmetic expressions to the Boolean adder;
- a proof of the categoricity of the finite von Neumann ordinals in a
  set-theoretic universe with extensionality;
- a proof of `2 + 2 = 4` in a verified hardware description language;
- a formal comparison of proof-term sizes and normalization behavior.

---

# 11. References

1. Giuseppe Peano. *Arithmetices principia, nova methodo exposita*. 1889.
2. Richard Dedekind. *Was sind und was sollen die Zahlen?* 1888.
3. Alfred North Whitehead and Bertrand Russell. *Principia Mathematica*. 1910–1913.
4. Kurt Gödel. *Über formal unentscheidbare Sätze der Principia Mathematica und
   verwandter Systeme I*. 1931.
5. Gerhard Gentzen. *Untersuchungen über das logische Schließen*. 1935.
6. Haskell B. Curry and Robert Feys. *Combinatory Logic*. 1958.
7. William A. Howard. *The formulae-as-types notion of construction*. 1969.
8. N. G. de Bruijn. *A survey of the project Automath*. 1980.
9. Thierry Coquand and Gérard Huet. *The Calculus of Constructions*. 1988.
10. Lean FRO. *The Lean 4 Theorem Prover and Programming Language*.
    <https://lean-lang.org>.
11. Alonzo Church. *A formulation of the simple theory of types*. 1940.
12. Saunders Mac Lane. *Categories for the Working Mathematician*. 1971.

---

# Appendix A: Repository map

```text
.
├── TwoPlusTwo.lean                    -- umbrella module and primary theorem
├── TwoPlusTwo/
│   ├── Peano/
│   │   ├── Core.lean                  -- PNat, arithmetic, numerals
│   │   ├── Order.lean                 -- order and decidability
│   │   └── Universal.lean             -- Peano structures and categoricity
│   ├── Logic/
│   │   ├── Syntax.lean                -- terms, evaluation, substitution
│   │   ├── Equational.lean            -- derivations, soundness, consistency
│   │   └── Normalization.lean         -- normalizer, completeness, decision
│   ├── Church/Numerals.lean            -- Church numerals
│   ├── Binary/Bits.lean                -- verified ripple-carry adder
│   ├── Algebra/AddMonoid.lean          -- universal algebraic proof
│   ├── SetModel/VonNeumann.lean        -- von Neumann model
│   └── Audit.lean                      -- axiom and computation audit
├── docs/
│   ├── thesis.md                       -- this thesis
│   ├── thesis.pdf                      -- typeset version
│   ├── verification.md                 -- verification notes
│   ├── audit.txt                       -- captured audit output
│   └── assets/                         -- screenshots and figures
├── scripts/
│   ├── verify.sh                       -- build, audit, no-sorry check
│   ├── build_docs.sh                   -- generate thesis HTML/PDF
│   └── screenshots.py                  -- generate documentation images
├── .github/workflows/ci.yml            -- continuous integration
├── lakefile.toml
├── lean-toolchain
├── Makefile
├── README.md
└── LICENSE
```

# Appendix B: Audit transcript

The full transcript is in `docs/audit.txt`.  It is generated by

```bash
lake env lean TwoPlusTwo/Audit.lean | tee docs/audit.txt
```

and is checked into the repository so that the evidence is visible without
building the project.

---

*The theorem is small.  The point is the company it keeps.*
