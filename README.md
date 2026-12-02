# lean-quantum-error-correction

[![Lean](https://github.com/richardsondx/lean-quantum-error-correction/actions/workflows/lean.yml/badge.svg)](https://github.com/richardsondx/lean-quantum-error-correction/actions/workflows/lean.yml)
[![Lean 4](https://img.shields.io/badge/Lean-v4.36.0-blue)](https://github.com/leanprover/lean4/releases/tag/v4.36.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)


Quantum error correction in Lean. The library builds the binary code layer: codewords are functions `Fin n → ZMod 2`, and a code is a set of codewords that holds 0 and is closed under addition. For that class it defines the Hamming weight and the Hamming distance, and it proves the first theorems of the class: the distance laws, error detection, and unique decoding. The error detection and unique decoding theorems take the condition `HasDistanceAtLeast C d` as a hypothesis. The repetition code is the concrete example. It states the quantum layer as recorded schema forms with named parameters: the stabilizer formalism class, the Knill-Laflamme conditions class, and the quantum Singleton bound class. Each schema form is labelled as such. The Pauli group and the operator level stabilizer layer in Lean are the GAP step. A theorem about binary code algebra is described as binary code algebra in this file. No theorem here is a theorem about a quantum object. Lean checks every theorem.

## Part of Physics in Lean

This project is part of [Physics in Lean](https://github.com/richardsondx/physics-in-lean). Physics in Lean builds the Lean libraries that physics needs. Lean checks every definition in the program.

## Where it sits

| **UPSTREAM** · [Mathlib](https://github.com/leanprover-community/mathlib4) ↑ |
| --- |
| Mathlib gives the base: manifolds, analysis, and algebra. This project builds on that base. |
| **THIS PROJECT** |
| A Tier 1 pilot. It builds on Mathlib v4.36.0. It proves its theorems in the binary code class, and it states the stabilizer and Knill-Laflamme classes as recorded schema forms. The sibling library lean-quantum-information builds the finite diagonal class of quantum information. This pilot imports none of it. |
| **ADJACENT** · [Physlib](https://github.com/leanprover-community/physlib) → · [CSLib](https://github.com/leanprover/cslib) → |
| Physlib is the community physics library in Lean. CSLib is the community computer science library in Lean. This project is separate from both. Physlib holds zero files for quantum error correction, stabilizer codes in the quantum sense, syndromes, surface codes, and magic states. |

## Status

Pilot done. Tier 1, 2 Dec 2026, independent checker verdict v01.

Audit, 2 Dec 2026: error correction 0 files in Physlib, 0 in Mathlib. Knill 0 and 0. Laflamme 0 and 0. Code distance 0 and 0. Syndrome 0 and 0. Surface code 0 and 0. Magic state 0 and 0. Stabilizer 2 and 64: the Physlib hits are group action stabilizer subgroups in crystal symmetry and Higgs files, and the Mathlib hits are group action stabilizer files. None of them holds a stabilizer code.

## What Lean has checked

Thirteen named theorems, all inside the axiom allowlist. Each one depends on exactly these axioms: propext, Classical.choice, Quot.sound. One exception: `repCode_mem_iff` depends on propext and Quot.sound only.

- `weight_zero_iff` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the weight of a binary vector is 0 if and only if the vector is 0. Binary code algebra.
- `weight_add_le` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the weight of a sum is at most the sum of the weights. Binary code algebra.
- `dist_self` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the distance from a vector to itself is 0. Binary code algebra.
- `dist_symm` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the Hamming distance is symmetric. Binary code algebra.
- `dist_triangle` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the Hamming distance obeys the triangle inequality. Binary code algebra.
- `dist_eq_weight_add` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the distance from a vector to the vector plus an error is the weight of the error. Binary code algebra.
- `error_detection` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): an error of weight below d takes a codeword to a codeword only if the error is 0. The theorem takes the condition `HasDistanceAtLeast C d` as a hypothesis: every two distinct codewords sit at distance at least d. The file proves that condition for the repetition code only. It does not prove it for a general code or at operator level. Binary code algebra.
- `unique_decoding` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): two codewords with errors of weight at most t, where 2 * t is below d, that give the same received word are the same codeword with the same error. The theorem takes the condition `HasDistanceAtLeast C d` as a hypothesis: every two distinct codewords sit at distance at least d. The file proves that condition for the repetition code only. It does not prove it for a general code or at operator level. Binary code algebra.
- `repCode_mem_iff` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the codewords of the repetition code are 0 and the all-ones vector. Binary code algebra.
- `weight_allOnes` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the weight of the all-ones vector on n bits is n. Binary code algebra.
- `dist_zero_allOnes` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the distance from 0 to the all-ones vector on n bits is n. Binary code algebra.
- `repCode_distance` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): the repetition code on n bits has distance at least n. Binary code algebra.
- `repCode_one_error_correction` in [lean/QuantumErrorCorrection.lean](lean/QuantumErrorCorrection.lean): for n at least 3, the repetition code corrects one error, as unique decoding at t = 1. Binary code algebra.

Three statements sit in the same file, stated and not proved:

- `StabilizerCodeStatement`: a recorded schema form of the stabilizer formalism class, Gottesman 1997. `Pauli`, `Stab`, `IsSubgroup`, `Abelian`, `NegOne`, `CodeSpace`, `IsJointPlusOneEigenspace`, `wt`, `InNormalizerOutside`, and `d` are parameters. `Pauli` is a parameter with no qubit count n. It has no recorded tie to the n-qubit Pauli group. The name records the intended role only. The schema says the stabilizer is an abelian subgroup, -I is not in it, each CodeSpace element satisfies the parameter predicate `IsJointPlusOneEigenspace`, and d is at most wt g for each g with `InNormalizerOutside g`. The Pauli group at operator level is the GAP step.
- `KnillLaflammeStatement`: a recorded schema form of the Knill-Laflamme conditions class, Knill and Laflamme 1997. `Err`, `Scalar`, `Op`, `sandwichScalar`, `projSandwich`, `scalarAct`, and `proj` are parameters. `Correctable` is a proposition parameter that records correctability, with no recorded tie to the code, the projector, or the errors. The schema says the conditions P E† F P = c(E,F) P for all errors E and F hold if and only if `Correctable` holds. The operator layer is the GAP step.
- `QuantumSingletonBoundStatement`: a recorded schema form of the quantum Singleton bound class. `QCode`, `n`, `k`, and `d` are parameters. The schema says each code in the class obeys the quantum Singleton bound: n - k is at least 2 * (d - 1), an upper bound on the distance d, written here as k + 2 * d ≤ n + 2. No quantum code is built here.

Lean exits 0, no sorry, no admit.

## What this project covers

- Binary vectors over ZMod 2, with Hamming weight and Hamming distance.
- The distance laws: self distance 0, symmetry, and the triangle inequality.
- Error detection for errors of weight below d, in the binary code class. The theorem takes `HasDistanceAtLeast C d` as a hypothesis, where every two distinct codewords sit at distance at least d. The file proves that condition for the repetition code only. It does not prove it for a general code or at operator level.
- Unique decoding for errors of weight at most t when 2 * t is below d, in the binary code class. The theorem takes `HasDistanceAtLeast C d` as a hypothesis, where every two distinct codewords sit at distance at least d. The file proves that condition for the repetition code only. It does not prove it for a general code or at operator level.
- The repetition code: its two codewords, its distance n, and its one error correction case for n at least 3.
- Recorded schema forms, in Lean, of the stabilizer formalism class, the Knill-Laflamme conditions class, and the quantum Singleton bound class.

## What this project does not claim

- It does not solve any OpenRSI problem or bench task. No bench task is solved here.
- It does not construct any quantum code at the operator level. No quantum code is constructed here.
- It does not build the Pauli group, the stabilizer formalism, or the Knill-Laflamme conditions at operator level in Lean. GAP.md names those steps.
- It does not build the five-qubit code, the Steane code, surface codes, or magic state distillation. GAP.md names those items.
- It does not claim any open problem as proved.

Those items stay open. See [GAP.md](GAP.md).

## How to build and check it

Baseline: Lean v4.36.0, Mathlib v4.36.0.

```bash
lake build QuantumErrorCorrection
```

Exit 0, no sorry. The check script in the expansion kit compiles lean/QuantumErrorCorrection.lean against the pinned Mathlib and prints the axioms.

Every file must pass with exit 0. Every file must have no sorry. Every file may use only three axioms: propext, Classical.choice, and Quot.sound.

## The rules

- Every item needs Lean exit 0, no sorry, and only three axioms: propext, Classical.choice, and Quot.sound.
- A definition with no theorem is a definition. We label a theorem about algebra as algebra.
- We claim no proof unless Lean checks it. Each gap file lists every hypothesis with no Lean proof. For each one, it names a paper and the result or construction it covers, or the word `open`.
- AI tools draft the Lean code. Lean checks every claim. An independent judge pass checks each claim against the files. A human approves each push.

## Prior work

Physlib holds zero files for quantum error correction, Knill, Laflamme, code distance, syndrome, surface code, and magic state. Its two stabilizer files use stabilizer in the group action sense, in crystal symmetry and Higgs physics. Mathlib holds zero files for those terms as well. Its 64 stabilizer files are group action stabilizer files. A direct grep of the Physlib folders finds no folder named for error correction or quantum codes. This project builds the binary code layer for quantum error correction and states the three classes as recorded schema forms. The audit is in the expansion run workspace, file evidence/audit-v2.txt.

## Citing the project

To cite this library, use:

```bibtex
@misc{lean-quantum-error-correction,
  author = {Dackam, Richardson and the Physics in Lean community},
  title = {lean-quantum-error-correction: Quantum error correction in Lean},
  year = {2026},
  publisher = {GitHub},
  journal = {GitHub repository},
  howpublished = {\url{https://github.com/richardsondx/lean-quantum-error-correction}},
}
```

Cite the hub for the program as a whole. Cite this repo for this library only.

## Author

Richardson Dackam, independent researcher, Toronto, Canada.
LinkedIn: https://linkedin.com/in/richardsondx
X: https://x.com/RichardsonDx

## License

MIT. See LICENSE.
