import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# lean-quantum-error-correction, Tier 1 pilot

This library builds the binary code layer of quantum error
correction in Lean, and states the stabilizer and
Knill-Laflamme problem classes as recorded schema forms in
the same file.

The proved layer is binary code algebra. Codewords are
functions `Fin n → ZMod 2`. A code is a set of codewords that
holds 0 and is closed under addition. For that class this
file defines the Hamming weight and the Hamming distance,
and proves the first results: the weight of a sum bound, the
distance laws, error detection below the code distance, and
unique decoding for errors of weight at most `t` when
`2 * t` is below the code distance. The repetition code is
the concrete example: its codewords are 0 and the all-ones
vector, and its distance is `n`.

The stated layer is the quantum layer. The stabilizer
formalism class, the Knill-Laflamme conditions class, and
the quantum Singleton bound class are stated as recorded
schema forms with named parameters. Each one is labelled a
recorded schema form in its docstring. The Pauli group and
the operator level stabilizer layer in Lean are the GAP
step. This file does not prove the schema forms.

Honesty rule for this file: a theorem about binary code
algebra is binary code algebra. No theorem here is a theorem
about a quantum object, because no quantum object is built
here. The step from binary codes to quantum codes, for
example the CSS construction of Calderbank, Shor, and Steane
in 1996, is a GAP item.

Neither Physlib nor Mathlib holds quantum error correction
in any form. The audit is in the expansion run workspace,
file evidence/audit-v2.txt. The audit notes name the bench
areas for this field: AME states, BB84 capacity, bivariate
bicycle codes, stabilizer codes, magic distillation,
stabilizer rank, and the holographic entropy cone. The
OpenRSI discovery class named there is D2, D5, D6, D8, D22,
D43, and D44. This library covers none of those items at the
operator level. It states three of the classes as recorded
schema forms and proves the binary code algebra below them.

This file proves the first theorems of the binary code
class. It states recorded schema forms of the quantum
classes. It does not prove them. GAP.md names each gap.
-/

namespace QuantumErrorCorrection

/-- The Hamming weight of a binary vector: the number of
coordinates that are not 0. -/
def weight {n : ℕ} (x : Fin n → ZMod 2) : ℕ :=
  (Finset.univ.filter fun i => x i ≠ 0).card

/-- The Hamming distance between two binary vectors: the
number of coordinates where they differ. -/
def dist {n : ℕ} (x y : Fin n → ZMod 2) : ℕ :=
  (Finset.univ.filter fun i => x i ≠ y i).card

/-- A binary linear code on `n` bits, in the stated finite
class: a set of codewords that holds 0 and is closed under
addition. The theorems of this file run on this record. -/
structure BinaryCode (n : ℕ) where
  /-- The set of codewords. -/
  carrier : Set (Fin n → ZMod 2)
  /-- The zero vector is a codeword. -/
  zero_mem : 0 ∈ carrier
  /-- The sum of two codewords is a codeword. -/
  add_mem : ∀ x ∈ carrier, ∀ y ∈ carrier, x + y ∈ carrier

/-- The code distance condition, in stated form: each pair
of distinct codewords has distance at least `d`. The error
detection and unique decoding theorems take this condition
as a hypothesis. -/
def HasDistanceAtLeast {n : ℕ} (C : BinaryCode n) (d : ℕ) :
    Prop :=
  ∀ c ∈ C.carrier, ∀ c' ∈ C.carrier, c ≠ c' → d ≤ dist c c'

/-- A recorded schema form of the stabilizer formalism
class. `Pauli` is a parameter with no qubit count `n`. It
has no recorded tie to the n-qubit Pauli group. The name
records the intended role only. `Stab` is a parameter, the
stabilizer set inside it. `IsSubgroup` and `Abelian` are
parameters. `NegOne` is a parameter, the element -I.
`CodeSpace` is a parameter. `IsJointPlusOneEigenspace` is
a parameter predicate on `CodeSpace`. It does not take
`Stab` as an argument. It records no relation to the
stabilizer. That relation is the G1 gap in GAP.md.
`wt` is a parameter, the Pauli weight, and
`InNormalizerOutside` is a parameter that records the
Pauli operators in the normalizer outside the stabilizer.
The schema says the stabilizer is an abelian subgroup, -I
is not in it, each code space vector is a joint +1
eigenvector, and each normalizer element outside the
stabilizer has weight at least `d`, the distance. The Pauli
group at operator level is not built here. That layer is
the GAP step. This file does not prove this statement.
Source: Gottesman, Stabilizer codes and quantum error
correction, PhD thesis, Caltech (1997). -/
def StabilizerCodeStatement (Pauli : Type) (NegOne : Pauli)
    (Stab : Set Pauli) (IsSubgroup Abelian : Set Pauli → Prop)
    (CodeSpace : Type) (IsJointPlusOneEigenspace :
      CodeSpace → Prop) (wt : Pauli → ℕ)
    (InNormalizerOutside : Pauli → Prop) (d : ℕ) : Prop :=
  IsSubgroup Stab ∧ Abelian Stab ∧ NegOne ∉ Stab
    ∧ (∀ v : CodeSpace, IsJointPlusOneEigenspace v)
    ∧ (∀ g : Pauli, InNormalizerOutside g → d ≤ wt g)

/-- A recorded schema form of the Knill-Laflamme conditions
class. `Err` is a parameter, the type of error operators.
`Scalar` is a parameter, the scalar type of the conditions.
`sandwichScalar` is a parameter, the scalar function
`c (E, F)`. `projSandwich` is a parameter, the operator
`P E† F P` recorded in an abstract operator type `Op`.
`scalarAct` is a parameter, scalar action on `Op`, and
`proj` is a parameter, the code projector `P` itself, as an
element of `Op`. `Correctable` is a proposition parameter
that records correctability. It has no recorded tie to the
code, the projector, or the errors. The schema says the
Knill-Laflamme conditions, `P E† F P = c (E, F) P` for all
errors `E` and `F`, hold if and only if `Correctable`
holds. The density matrix and operator layer this
rests on is not built here. That layer is the GAP step.
This file does not prove this statement. Source: Knill and
Laflamme, Theory of quantum error-correcting codes,
Physical Review A 55 (1997). -/
def KnillLaflammeStatement (Err Scalar Op : Type)
    (sandwichScalar : Err → Err → Scalar)
    (projSandwich : Err → Err → Op)
    (scalarAct : Scalar → Op → Op) (proj : Op)
    (Correctable : Prop) : Prop :=
  (∀ E F : Err, projSandwich E F
    = scalarAct (sandwichScalar E F) proj) ↔ Correctable

/-- A recorded schema form of the quantum Singleton bound
class. `QCode` is a parameter, the type of
quantum codes. `n`, `k`, and `d` are parameters: the block
length, the number of encoded qubits, and the distance of a
code. The schema says each code in the class obeys the
quantum Singleton bound, written here as
`k + 2 * d ≤ n + 2`, the form of `n - k ≥ 2 * (d - 1)` with
no natural number subtraction. That bound is an upper bound
on the distance `d`. No quantum code is built
here. That layer is the GAP step. This file does not prove
this statement. Source: Knill and Laflamme, Theory of
quantum error-correcting codes, Physical Review A 55
(1997), the Singleton bound section. -/
def QuantumSingletonBoundStatement (QCode : Type)
    (n k d : QCode → ℕ) : Prop :=
  ∀ q : QCode, k q + 2 * d q ≤ n q + 2

/-- The weight of a binary vector is 0 if and only if the
vector is 0. Binary code algebra. -/
theorem weight_zero_iff {n : ℕ} (x : Fin n → ZMod 2) :
    weight x = 0 ↔ x = 0 := by
  constructor
  · intro h
    funext i
    simp only [Pi.zero_apply]
    by_contra hi
    have hmem : i ∈ Finset.univ.filter (fun i => x i ≠ 0) :=
      Finset.mem_filter.mpr ⟨Finset.mem_univ i, hi⟩
    have hpos : 0 < weight x :=
      Finset.card_pos.mpr ⟨i, hmem⟩
    omega
  · intro h
    rw [h]
    simp [weight]

/-- The weight of a sum is at most the sum of the weights.
Binary code algebra. The support of a sum sits inside the
union of the two supports. -/
theorem weight_add_le {n : ℕ} (x y : Fin n → ZMod 2) :
    weight (x + y) ≤ weight x + weight y := by
  have hsub : Finset.univ.filter (fun i => (x + y) i ≠ 0)
      ⊆ Finset.univ.filter (fun i => x i ≠ 0)
        ∪ Finset.univ.filter (fun i => y i ≠ 0) := by
    intro i hi
    rw [Finset.mem_filter] at hi
    simp only [Pi.add_apply] at hi
    rw [Finset.mem_union, Finset.mem_filter, Finset.mem_filter]
    by_cases hx : x i ≠ 0
    · exact Or.inl ⟨Finset.mem_univ i, hx⟩
    · right
      refine ⟨Finset.mem_univ i, ?_⟩
      by_cases hy : y i ≠ 0
      · exact hy
      · have hx0 : x i = 0 := not_not.mp hx
        have hy0 : y i = 0 := not_not.mp hy
        rw [hx0, hy0, add_zero] at hi
        exact (hi.2 rfl).elim
  calc weight (x + y)
      ≤ (Finset.univ.filter (fun i => x i ≠ 0)
          ∪ Finset.univ.filter (fun i => y i ≠ 0)).card :=
        Finset.card_le_card hsub
    _ ≤ weight x + weight y := Finset.card_union_le _ _

/-- The distance from a vector to itself is 0. Binary code
algebra. -/
theorem dist_self {n : ℕ} (x : Fin n → ZMod 2) :
    dist x x = 0 := by
  simp [dist]

/-- The Hamming distance is symmetric. Binary code algebra.
-/
theorem dist_symm {n : ℕ} (x y : Fin n → ZMod 2) :
    dist x y = dist y x := by
  unfold dist
  congr 1
  ext i
  simp [ne_comm]

/-- The Hamming distance obeys the triangle inequality.
Binary code algebra. -/
theorem dist_triangle {n : ℕ} (x y z : Fin n → ZMod 2) :
    dist x z ≤ dist x y + dist y z := by
  have hsub : Finset.univ.filter (fun i => x i ≠ z i)
      ⊆ Finset.univ.filter (fun i => x i ≠ y i)
        ∪ Finset.univ.filter (fun i => y i ≠ z i) := by
    intro i hi
    rw [Finset.mem_filter] at hi
    rw [Finset.mem_union, Finset.mem_filter, Finset.mem_filter]
    by_cases hxy : x i ≠ y i
    · exact Or.inl ⟨Finset.mem_univ i, hxy⟩
    · right
      refine ⟨Finset.mem_univ i, ?_⟩
      by_cases hyz : y i ≠ z i
      · exact hyz
      · have hxy0 : x i = y i := not_not.mp hxy
        have hyz0 : y i = z i := not_not.mp hyz
        exact absurd (hxy0.trans hyz0) hi.2
  calc dist x z
      ≤ (Finset.univ.filter (fun i => x i ≠ y i)
          ∪ Finset.univ.filter (fun i => y i ≠ z i)).card :=
        Finset.card_le_card hsub
    _ ≤ dist x y + dist y z := Finset.card_union_le _ _

/-- The distance from a codeword to the codeword plus an
error is the weight of the error. Binary code algebra. -/
theorem dist_eq_weight_add {n : ℕ} (x e : Fin n → ZMod 2) :
    dist x (x + e) = weight e := by
  unfold dist weight
  congr 1
  ext i
  simp only [Finset.mem_filter, Finset.mem_univ, true_and,
    Pi.add_apply]
  constructor
  · intro h he
    apply h
    rw [he, add_zero]
  · intro h hx
    apply h
    have key : x i + e i = x i + 0 := by
      rw [add_zero]
      exact hx.symm
    exact add_left_cancel key

/-- Error detection, binary code algebra: an error of weight
below the code distance takes a codeword to a codeword only
if the error is 0. -/
theorem error_detection {n : ℕ} {C : BinaryCode n} {d : ℕ}
    (hd : HasDistanceAtLeast C d) {c e : Fin n → ZMod 2}
    (hc : c ∈ C.carrier) (hce : c + e ∈ C.carrier)
    (he : weight e < d) : e = 0 := by
  by_contra hne
  have hne2 : c ≠ c + e := by
    intro h
    apply hne
    have key : c + e = c + 0 := by
      rw [add_zero]
      exact h.symm
    exact add_left_cancel key
  have hle := hd c hc (c + e) hce hne2
  rw [dist_eq_weight_add] at hle
  omega

/-- Unique decoding, binary code algebra: two codewords with
errors of weight at most `t`, where `2 * t` is below the
code distance, that give the same received word are the same
codeword with the same error. -/
theorem unique_decoding {n : ℕ} {C : BinaryCode n} {d t : ℕ}
    (hd : HasDistanceAtLeast C d)
    {c c' e e' : Fin n → ZMod 2}
    (hc : c ∈ C.carrier) (hc' : c' ∈ C.carrier)
    (he : weight e ≤ t) (he' : weight e' ≤ t)
    (ht : 2 * t < d) (h : c + e = c' + e') :
    c = c' ∧ e = e' := by
  have hcc : c = c' := by
    by_contra hne
    have hle := hd c hc c' hc' hne
    have htri := dist_triangle c (c + e) c'
    have h1 : dist c (c + e) = weight e := dist_eq_weight_add c e
    have h2 : dist (c + e) c' = weight e' := by
      rw [h, dist_symm]
      exact dist_eq_weight_add c' e'
    rw [h1, h2] at htri
    omega
  refine ⟨hcc, ?_⟩
  rw [hcc] at h
  exact add_left_cancel h

/-- The all-ones binary vector. -/
def allOnes (n : ℕ) : Fin n → ZMod 2 :=
  fun _ => 1

/-- The repetition code on `n` bits: the codewords are 0 and
the all-ones vector. Binary code algebra. -/
def repCode (n : ℕ) : BinaryCode n where
  carrier := {x | x = 0 ∨ x = allOnes n}
  zero_mem := Or.inl rfl
  add_mem := by
    intro x hx y hy
    rcases hx with rfl | rfl <;> rcases hy with rfl | rfl
    · exact Or.inl (add_zero 0)
    · exact Or.inr (zero_add _)
    · exact Or.inr (add_zero _)
    · left
      funext i
      simp only [Pi.add_apply, allOnes, Pi.zero_apply]
      decide

/-- The codewords of the repetition code are 0 and the
all-ones vector. Binary code algebra. -/
theorem repCode_mem_iff {n : ℕ} (x : Fin n → ZMod 2) :
    x ∈ (repCode n).carrier ↔ x = 0 ∨ x = allOnes n :=
  Iff.rfl

/-- The weight of the all-ones vector on `n` bits is `n`.
Binary code algebra. -/
theorem weight_allOnes (n : ℕ) : weight (allOnes n) = n := by
  unfold weight
  rw [Finset.filter_true_of_mem (fun i _ => by
    simp only [allOnes]
    exact one_ne_zero)]
  simp

/-- The distance from 0 to the all-ones vector on `n` bits
is `n`. Binary code algebra. -/
theorem dist_zero_allOnes (n : ℕ) :
    dist 0 (allOnes n) = n := by
  unfold dist
  rw [Finset.filter_true_of_mem (fun i _ => by
    simp only [Pi.zero_apply, allOnes]
    exact zero_ne_one)]
  simp

/-- The repetition code on `n` bits has distance at least
`n`. Binary code algebra. The only distinct codeword pair
is 0 and the all-ones vector, at distance `n`. -/
theorem repCode_distance (n : ℕ) :
    HasDistanceAtLeast (repCode n) n := by
  intro c hc c' hc' hne
  rcases hc with rfl | rfl <;> rcases hc' with rfl | rfl
  · exact absurd rfl hne
  · rw [dist_zero_allOnes]
  · rw [dist_symm, dist_zero_allOnes]
  · exact absurd rfl hne

/-- One error correction for the repetition code, binary
code algebra: for `n` at least 3, two repetition codewords
with errors of weight at most 1 that give the same received
word are the same codeword with the same error. This is
`unique_decoding` at `t = 1` with the repetition distance.
-/
theorem repCode_one_error_correction {n : ℕ} (hn : 3 ≤ n)
    {c c' e e' : Fin n → ZMod 2}
    (hc : c ∈ (repCode n).carrier)
    (hc' : c' ∈ (repCode n).carrier)
    (he : weight e ≤ 1) (he' : weight e' ≤ 1)
    (h : c + e = c' + e') : c = c' ∧ e = e' :=
  unique_decoding (repCode_distance n) hc hc' he he' (by omega) h

end QuantumErrorCorrection

#print axioms QuantumErrorCorrection.weight_zero_iff
#print axioms QuantumErrorCorrection.weight_add_le
#print axioms QuantumErrorCorrection.dist_self
#print axioms QuantumErrorCorrection.dist_symm
#print axioms QuantumErrorCorrection.dist_triangle
#print axioms QuantumErrorCorrection.dist_eq_weight_add
#print axioms QuantumErrorCorrection.error_detection
#print axioms QuantumErrorCorrection.unique_decoding
#print axioms QuantumErrorCorrection.repCode_mem_iff
#print axioms QuantumErrorCorrection.weight_allOnes
#print axioms QuantumErrorCorrection.dist_zero_allOnes
#print axioms QuantumErrorCorrection.repCode_distance
#print axioms QuantumErrorCorrection.repCode_one_error_correction
