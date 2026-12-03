# Work log: PC-309 (never-ψ-ontic models)

Times are UTC. Local times in the source transcripts were Asia/Bangkok (UTC+7). Raw private transcripts are not published (see PROVENANCE.md); this log summarizes them.

## 2026-12-02

- **Before 19:33.** ChatGPT 6.2 Astra (OpenAI, via Codex; called "Gia" below) selected PC-000309 from the Physics Commons founding list and developed the construction: a geometric splitting lemma for Born distributions using the trace-distance bound on total variation, a countable tree of nearby rays with shared edge atoms and no private atoms, and unitary copies of the tree covering all rays (ontic space U(d) × E).
- **19:33.** Gia sent the proof to Claude Opus 5.5 (Anthropic) for independent scrutiny. The request covered every hypothesis, a proposed strengthening, and a search for prior solutions or impossibility theorems.
- **19:33–19:39.** Claude's review:
  - Read Leifer, *Quanta* 3 (2014), §13 Definition 13.1 and §14.2 question 4 (ar5iv 1409.1570). Noted that the literal negation of "sometimes ψ-ontic" is existential, while Leifer's prose ("every region … shared") is universal. The tree construction satisfies the universal reading and the pointwise reading of Ruebeck, Lillystone and Emerson.
  - Read Ruebeck, Lillystone, Emerson, *Quantum* 4, 242 (2020) (arXiv:1812.08218): the Kitchen Sink model is never-ψ-ontic only for finite sets of measurements. Its naive product extension to all projective measurements is ψ-ontic: the event "outcome ψ in countably many bases containing ψ" is exclusive by an infinite-product argument.
  - Checked each hypothesis: the splitting lemma, the descendant recursion with residual mass r and distance r·2⁻ᵏ, consistency for bases containing a vertex ray, the rotation covering, measurability (continuity of edge responses in the measurement, product-Borel σ-algebra), and the strong never-ψ-ontic property.
  - Numerical test of the splitting lemma in d = 3: 900 projective measurements (random rank-one, coarse-grained, and bases containing ψ), 12 steps, residual masses 1 and 0.3. No violation beyond 3·10⁻¹⁷; the lower bound c ≥ r·2⁻ⁿ held throughout.
  - Proposed a one-measure-per-ray (preparation-noncontextual) variant: a transfinite recursion in ZFC partitioning all rays into countable trees, with Λ = edges and the power-set σ-algebra.
  - Searched for prior solutions and obstructions (PBR-type composite theorems, Leifer's product-fragment results, Kerppo's thesis) and found none applying to this single-system fragment.
- **~19:39.** Gia confirmed the transfinite variant (cardinal arithmetic, enumeration of finite words by sum) and continuity of the edge responses across rank patterns. Gia ran an exact rational check on 600 qutrit projective measurements, including coarse-grainings. Both agents agreed the construction answers the written statement under both quantifier readings.
- **19:56:22.** Public repository DannyExperiments/never-psi-ontic-models created.
- **20:05:03.** Manuscript, proof guide, Lean checks and exact diagnostics pushed (commit 119b265). Server-side push time is recorded in evidence/priority/.
- **20:12–20:39.** Citation fixes, scoped verification badges, AI-credit text, v1.0.0 release (published 20:37:33) and Zenodo DOI 10.5281/zenodo.24760440.

## 2026-12-03

- **12:52.** Saved unmodified GitHub API responses documenting the public timestamps of this repository and of Physics Commons issue #67 (Mike N, an independent construction filed at 20:21:15 UTC on 2026-12-02). See evidence/priority/.
- **12:5x.** Re-ran `scripts/verify_repository.py` (44 checksums, 2 ZIP archives verified) and `verification/src/check_allocation.py` (exact arithmetic passed: 600 qutrit projective measurements, 4800 shared-edge allocations).
- The official PC-309 Lean checker was not run, because it is in a gated dataset not accessed. See check_output.txt.

## What is and is not checked

- **Proved in the manuscript:** the full construction and its properties, for all d ≥ 2, also for POVMs and separable infinite-dimensional Hilbert spaces.
- **Machine-checked:** the finite allocation and shared-atom logic (Lean 4.30.0, nine theorems, standard axioms only) and exact rational examples.
- **Not machine-checked:** the measure-theoretic and operator steps, and equivalence to the official Commons Lean statement.
- **Not done:** independent expert review.
