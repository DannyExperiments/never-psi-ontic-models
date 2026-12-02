# Never-ψ-ontic models for single-system quantum measurements

[![Exact diagnostic passed](.github/badges/diagnostic.svg)](verification/README.md) [![Partial Lean verification passed](.github/badges/lean.svg)](formalization/README.md) [![PDF build passed](.github/badges/pdf.svg)](paper/BUILD.md) [![Repository verification passed](.github/badges/repository.svg)](https://github.com/DannyExperiments/never-psi-ontic-models/actions/workflows/verify.yml) [![Reserved DOI 10.5281/zenodo.24760440](.github/badges/doi.svg)](https://zenodo.org/uploads/24760440)

Every pure-state preparation and projective measurement on a single quantum system of dimension **d ≥ 3** admits a never-ψ-ontic model. This answers Leifer’s never-ψ-ontic model problem, posed in *Quanta* **3** (2014), §14.2, question 4, and catalogued as PC-000309. The construction works in dimension two, for arbitrary POVMs, and on separable infinite-dimensional Hilbert spaces.

[Paper (PDF)](paper/manuscript.pdf) · [Full proof and worked example](proof/PROBLEM_AND_PROOF.md) · [Original question in Leifer (2014)](https://doi.org/10.12743/quanta.v3i1.22) · [Lean scope](formalization/README.md)

## Explore the proof

![Rotating tree of pure-state preparations sharing ontic atoms](visualization/shared-edge-tree.gif)

The highlighted edge is one ontic atom. Its two endpoints are distinct qutrit preparations, and each puts mass 1/2 on that atom. For the coordinate-basis measurement the two Born vectors are (1, 0, 0) and (3/4, 1/4, 0). Their allocation to the shared edge is (1/2, 0, 0).

[Download the offline 3D explorer](visualization/shared-edge-explorer.zip) · [Single-file HTML source](visualization/index.html)

## Why it works

If a vertex has unassigned Born probability of total mass 2w, choose a distinct pure ray within trace distance w. The common part of the unassigned probabilities and the new state's Born probabilities has mass at least w, uniformly over measurements. Move exactly w to an edge that both preparations share. Repeating this with geometrically decreasing weights gives each vertex its full Born distribution. Unitary copies of the tree cover all rays. Every measurable event of positive preparation probability contains a shared edge atom.

## Verification and citation

The result is an analytic proof. Internal mathematical review, exact rational examples, and nine checked Lean statements accompany it. Lean covers the finite probability allocation, residual decay, and shared-atom argument. The paper proves the operator and measure-theoretic steps. Priority and expert peer review remain open.

- [Reproduction](REPRODUCIBILITY.md) · [Mathematical audit](audits/public_safe_reports/MATHEMATICAL_AUDIT.md) · [Prior literature](audits/public_safe_reports/LITERATURE_PRIORITY_AUDIT.md)
- [Citation metadata](CITATION.cff) · [Version and DOI status](release/DOI_DEPOSIT.md)
- **Reserved version DOI** [10.5281/zenodo.24760440](https://doi.org/10.5281/zenodo.24760440). The blue badge opens the private draft. The DOI resolves once Zenodo registers it at publication.
