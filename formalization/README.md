# Lean verification of the shared-edge argument

[Allocation.lean](Allocation.lean) checks the finite-outcome probability allocation and the abstract shared-edge logic from the paper. The file imports only Lean's standard library and works over arbitrary linearly ordered fields. Its convergence statements take the Archimedean property as an explicit hypothesis.

| Lean theorem | Mathematical content |
|---|---|
| `commonCapacity` | Positive-part discrepancy bounds the probability mass discarded when taking the coordinatewise minimum. |
| `allocateSharedEdge` | A common allocation of the chosen weight exists, is nonnegative, is dominated by both inputs, and conserves the two residual masses. |
| `normalizeAllocation` | The common allocation normalizes to a response probability vector and the edge weight recovers the original allocated entries. |
| `massConservation`, `dyadicRemainder`, `remainderConverges` | Geometric splitting conserves the mass at a vertex and its residual converges to zero. |
| `assignedProbabilityConverges` | The abstract pointwise accounting identities yield convergence of partial allocations to the prescribed probability. |
| `transferPositiveEvent`, `neverExclusiveIncidentEvent` | A positive finite partial sum gives a positive atom. When occupied atoms are incident to two different states, every such event is charged by another state. |

The checker treats the Born/trace-distance bound as an input inequality. The manuscript proves the bound, chooses distinct quantum rays, schedules the infinite tree, constructs the Borel preparation measures and response kernels, and identifies each quantum probability with the limit of its partial allocations. Those quantum and measure-theoretic steps, the continuous-outcome extension, and formal equivalence to the official Commons statement remain outside the Lean scope.

Run `./verify.sh` with the installed Lean 4.30.0 toolchain. A standalone compiler can be supplied as `LEAN_BIN=/absolute/path/to/lean ./verify.sh`. The script needs no Mathlib or network access. [AXIOMS.txt](AXIOMS.txt) records a clean run and the dependency report for all nine statements.
