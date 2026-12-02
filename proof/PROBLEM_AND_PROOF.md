# PC-000309 and its proof

**Question.** For which dimensions d ≥ 3 is there a never-ψ-ontic model for all pure-state preparations and projective measurements on a single system, with measurement contextuality permitted?

**Answer.** All d ≥ 3. The proof gives the stronger property that every positive-probability event under any preparation also has positive probability under a preparation of a different ray. The same construction works for d = 2 and for arbitrary POVMs on separable complex Hilbert spaces.

## One shared edge

Fix a parent ray ρ and outcome probabilities R still to be assigned at that vertex. R is bounded coordinatewise by the Born distribution of ρ and has total mass 2w for each measurement. Choose a fresh pure ray σ of trace distance at most w. The positive part of R minus the Born distribution of σ has total mass at most w by contraction of trace distance under measurement. The coordinatewise minimum therefore has mass ≥ w. Rescale it to mass exactly w. Divide by w to obtain a normalized response, and give the associated edge atom mass w under both endpoints.

## The complete model

Use outgoing weights r/2, r/4, r/8, … at each vertex with initial residual r. The root starts with r = 1. A child whose incoming edge has weight w starts with r = 1 − w. Enumerate vertices by the total sum of their finite positive-integer labels so that each parent and earlier sibling is available first. The residual mass at a vertex goes to zero, giving the full Born distribution there. Rotating this countable tree by every unitary covers all rays. The ontic space consists of pairs (unitary, edge), and a preparation puts its edge weights on the incident edges of its vertex. All such pairs are shared by their two endpoints.

## Qutrit example

The first edge can join e₁ to (√3/2)e₁ + (1/2)e₂. For the coordinate-basis measurement the Born distributions are (1, 0, 0) and (3/4, 1/4, 0). They share allocation (1/2, 0, 0), so the edge response is (1, 0, 0) with probability 1/2 in each preparation. The root retains (1/2, 0, 0), and the child starts with (1/4, 1/4, 0).

See the [manuscript](../paper/manuscript.pdf) for the exact statement, Borel measurability, arbitrary-outcome extension, and the limit under sequential state update.
