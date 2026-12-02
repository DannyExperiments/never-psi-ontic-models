import Std

open Std Lean.Grind

namespace SharedEdge

section FiniteOutcome
variable {Scalar Outcome : Type} [Field Scalar] [LE Scalar] [LT Scalar]
variable [LawfulOrderLT Scalar] [IsLinearOrder Scalar] [OrderedRing Scalar]

/-- Finite sum of weights, using an enumeration of the outcomes. -/
def total : List Outcome → (Outcome → Scalar) → Scalar
  | [], _ => 0
  | i :: is, p => p i + total is p

private theorem totalMono (is : List Outcome) (p q : Outcome → Scalar)
    (h : ∀ i, p i ≤ q i) : total is p ≤ total is q := by
  induction is with
  | nil => simp [total, Std.le_refl]
  | cons i is ih =>
    simp only [total]
    have hi := h i
    grind

omit [LE Scalar] [LT Scalar] [LawfulOrderLT Scalar] [IsLinearOrder Scalar] [OrderedRing Scalar] in
private theorem totalSub (is : List Outcome) (p q : Outcome → Scalar) :
    total is (fun i => p i - q i) = total is p - total is q := by
  induction is with
  | nil => simp only [total]; grind
  | cons i is ih => simp only [total, ih]; grind

omit [LE Scalar] [LT Scalar] [LawfulOrderLT Scalar] [IsLinearOrder Scalar] [OrderedRing Scalar] in
private theorem totalScale (is : List Outcome) (a : Scalar) (p : Outcome → Scalar) :
    total is (fun i => a * p i) = a * total is p := by
  induction is with
  | nil => simp [total, Semiring.mul_zero]
  | cons i is ih => simp only [total, ih, Semiring.left_distrib]

/-- Positive part of a scalar, using the abstract linear order. -/
noncomputable def positivePart (x : Scalar) : Scalar := by
  classical
  exact if 0 ≤ x then x else 0

/-- Pointwise greatest common mass of two vectors. -/
noncomputable def common (p q : Scalar) : Scalar := by
  classical
  exact if p ≤ q then p else q

private theorem commonBounds {p q : Scalar} (hp : 0 ≤ p) (hq : 0 ≤ q) :
    0 ≤ common p q ∧ common p q ≤ p ∧ common p q ≤ q := by
  classical
  unfold common
  split <;> grind

private theorem commonLoss {r p q : Scalar} (hr : r ≤ p) :
    r - common r q ≤ positivePart (p - q) := by
  classical
  unfold common positivePart
  split <;> split <;> grind

/-- The positive-part discrepancy bounds the mass lost in a common subdistribution. -/
theorem commonCapacity (is : List Outcome) (residual source neighbor : Outcome → Scalar)
    (hDominated : ∀ i, residual i ≤ source i) :
    total is residual - total is (fun i => common (residual i) (neighbor i)) ≤
      total is (fun i => positivePart (source i - neighbor i)) := by
  rw [← totalSub]
  exact totalMono _ _ _ (fun i => commonLoss (hDominated i))

/-- The finite shared-edge allocation, including both residual mass invariants.
The distance estimate is supplied as a scalar bound on the positive-part discrepancy. -/
theorem allocateSharedEdge (is : List Outcome) (residual source neighbor : Outcome → Scalar)
    (w : Scalar) (hw : 0 < w)
    (hResidual : total is residual = w + w) (hNeighbor : total is neighbor = 1)
    (hResidualNonneg : ∀ i, 0 ≤ residual i) (hNeighborNonneg : ∀ i, 0 ≤ neighbor i)
    (hDominated : ∀ i, residual i ≤ source i)
    (hDistance : total is (fun i => positivePart (source i - neighbor i)) ≤ w) :
    ∃ allocation : Outcome → Scalar,
      total is allocation = w ∧
      (∀ i, 0 ≤ allocation i ∧ allocation i ≤ residual i ∧ allocation i ≤ neighbor i) ∧
      total is (fun i => residual i - allocation i) = w ∧
      total is (fun i => neighbor i - allocation i) = 1 - w := by
  let c : Outcome → Scalar := fun i => common (residual i) (neighbor i)
  let C : Scalar := total is c
  have hCapacity : total is residual - C ≤ w := by
    have hb := commonCapacity is residual source neighbor hDominated
    exact Std.IsPreorder.le_trans _ _ _ hb hDistance
  have hCW : w ≤ C := by grind
  have hC : 0 < C := by grind
  have hCne : C ≠ 0 := by grind
  let scale : Scalar := w / C
  have hScaleMul : scale * C = w := Field.div_mul_cancel hCne
  have hScaleNonneg : 0 ≤ scale := by
    apply Classical.byContradiction
    intro h
    have hs : scale < 0 := by grind
    have hn := OrderedRing.mul_lt_mul_of_pos_right hs hC
    rw [hScaleMul, Semiring.zero_mul] at hn
    grind
  have hScaleLeOne : scale ≤ 1 := by
    apply Classical.byContradiction
    intro h
    have hs : 1 < scale := by grind
    have hn := OrderedRing.mul_lt_mul_of_pos_right hs hC
    rw [hScaleMul, Semiring.one_mul] at hn
    grind
  have hMass : total is (fun i => scale * c i) = w := by
    rw [totalScale]
    exact hScaleMul
  refine ⟨fun i => scale * c i, hMass, ?_, ?_, ?_⟩
  · intro i
    obtain ⟨hc, hr, hn⟩ := commonBounds (hResidualNonneg i) (hNeighborNonneg i)
    have hcLe : scale * c i ≤ c i := by
      have he := OrderedRing.mul_le_mul_of_nonneg_right hScaleLeOne hc
      simpa only [Semiring.one_mul] using he
    exact ⟨OrderedRing.mul_nonneg hScaleNonneg hc,
      Std.IsPreorder.le_trans _ _ _ hcLe hr, Std.IsPreorder.le_trans _ _ _ hcLe hn⟩
  · rw [totalSub, hMass, hResidual]
    grind
  · rw [totalSub, hMass, hNeighbor]

/-- An allocated vector of mass `w` determines one shared normalized response. -/
theorem normalizeAllocation (is : List Outcome) (allocation : Outcome → Scalar) (w : Scalar)
    (hw : 0 < w) (hMass : total is allocation = w) (hNonneg : ∀ i, 0 ≤ allocation i) :
    ∃ response : Outcome → Scalar, total is response = 1 ∧
      (∀ i, 0 ≤ response i ∧ w * response i = allocation i) := by
  have hwne : w ≠ 0 := by grind
  have hInvMul := Field.inv_mul_cancel hwne
  have hInv : 0 ≤ w⁻¹ := by
    apply Classical.byContradiction
    intro h
    have hi : w⁻¹ < 0 := by grind
    have hn := OrderedRing.mul_lt_mul_of_pos_right hi hw
    rw [hInvMul, Semiring.zero_mul] at hn
    grind
  refine ⟨fun i => w⁻¹ * allocation i, ?_, ?_⟩
  · rw [totalScale, hMass, hInvMul]
  · intro i
    refine ⟨OrderedRing.mul_nonneg hInv (hNonneg i), ?_⟩
    rw [← Semiring.mul_assoc, Field.mul_inv_cancel hwne, Semiring.one_mul]

end FiniteOutcome

section Halving
variable {Scalar : Type} [Field Scalar] [LE Scalar] [LT Scalar]
variable [LawfulOrderLT Scalar] [IsLinearOrder Scalar] [OrderedRing Scalar]
attribute [local instance] Semiring.natCast

/-- Total unassigned mass after the first `n` outgoing edges at a vertex. -/
def remaining (initial : Scalar) : Nat → Scalar
  | 0 => initial
  | n + 1 => remaining initial n / 2

/-- Total mass allocated to the first `n` outgoing edges at a vertex. -/
def assigned (initial : Scalar) : Nat → Scalar
  | 0 => 0
  | n + 1 => assigned initial n + remaining initial (n + 1)

private theorem twiceRemaining (initial : Scalar) (n : Nat) :
    remaining initial (n + 1) * 2 = remaining initial n := by
  have hTwo : (2 : Scalar) ≠ 0 := by grind
  exact Field.div_mul_cancel hTwo

/-- An outgoing edge takes half the residual, preserving the total mass. -/
theorem massConservation (initial : Scalar) (n : Nat) :
    assigned initial n + remaining initial n = initial := by
  induction n with
  | zero => simp only [assigned, remaining, AddCommMonoid.zero_add]
  | succ n ih =>
    simp only [assigned]
    have hh := twiceRemaining initial n
    grind

/-- The unassigned mass after `n` steps multiplied by `2^n` is the initial mass. -/
theorem dyadicRemainder (initial : Scalar) (n : Nat) :
    remaining initial n * (2 : Scalar) ^ n = initial := by
  induction n with
  | zero => simp only [remaining, Semiring.pow_zero, Semiring.mul_one]
  | succ n ih =>
    rw [Semiring.pow_succ, ← Semiring.mul_assoc,
      CommSemiring.mul_comm (remaining initial (n + 1)) ((2 : Scalar) ^ n),
      Semiring.mul_assoc, twiceRemaining, CommSemiring.mul_comm]
    exact ih

/-- The remainder eventually lies below any positive tolerance. An Archimedean
bound is explicit because a linearly ordered field need not be Archimedean. -/
theorem remainderConverges (arch : ∀ x : Scalar, ∃ k : Nat, x < (k : Scalar))
    (initial ε : Scalar) (hε : 0 < ε) :
    ∃ N : Nat, ∀ n : Nat, N ≤ n → remaining initial n < ε := by
  obtain ⟨N, hN⟩ := arch (initial / ε)
  refine ⟨N, fun n hn => ?_⟩
  have hnPow : N < (2 : Nat) ^ n := Nat.lt_of_le_of_lt hn Nat.lt_two_pow_self
  have hCast : (N : Scalar) < (((2 : Nat) ^ n : Nat) : Scalar) :=
    OrderedRing.natCast_lt_natCast_of_lt _ _ hnPow
  rw [Semiring.natCast_pow] at hCast
  have hBound : initial / ε < (2 : Scalar) ^ n := by grind
  have hInitialLt : initial < ((2 : Scalar) ^ n) * ε := by
    have hεne : ε ≠ 0 := by grind
    have hm := OrderedRing.mul_lt_mul_of_pos_right hBound hε
    simpa only [Field.div_mul_cancel hεne] using hm
  have hPowNat : 0 < (2 : Nat) ^ n := Nat.lt_of_le_of_lt (Nat.zero_le n) Nat.lt_two_pow_self
  have hPowPos : (0 : Scalar) < (2 : Scalar) ^ n := by
    have hz : ((0 : Nat) : Scalar) < (((2 : Nat) ^ n : Nat) : Scalar) :=
      OrderedRing.natCast_lt_natCast_of_lt _ _ hPowNat
    rw [Semiring.natCast_zero, Semiring.natCast_pow] at hz
    grind
  apply Classical.byContradiction
  intro h
  have hNonStrict : ε ≤ remaining initial n := by grind
  have hProd := OrderedRing.mul_le_mul_of_nonneg_right hNonStrict (Std.le_of_lt hPowPos)
  rw [dyadicRemainder, CommSemiring.mul_comm] at hProd
  grind

/-- Pointwise telescoping and approximation to the original predicted probability.
The explicit scalar bound on the residual is the bound by its total mass. -/
theorem assignedProbabilityConverges
    (arch : ∀ x : Scalar, ∃ k : Nat, x < (k : Scalar))
    (predicted initial : Scalar) (assignedAt residualAt portion : Nat → Scalar)
    (hAssigned : assignedAt 0 = 0) (hResidual : residualAt 0 = predicted)
    (hSpend : ∀ n, assignedAt (n + 1) = assignedAt n + portion n)
    (hKeep : ∀ n, residualAt (n + 1) = residualAt n - portion n)
    (hBounds : ∀ n, 0 ≤ residualAt n ∧ residualAt n ≤ remaining initial n)
    (ε : Scalar) (hε : 0 < ε) :
    ∃ N : Nat, ∀ n : Nat, N ≤ n →
      predicted - ε < assignedAt n ∧ assignedAt n ≤ predicted := by
  have hTotal (n : Nat) : assignedAt n + residualAt n = predicted := by
    induction n with
    | zero => rw [hAssigned, hResidual, AddCommMonoid.zero_add]
    | succ n ih => rw [hSpend, hKeep]; grind
  obtain ⟨N, hSmall⟩ := remainderConverges arch initial ε hε
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨hNonneg, hLe⟩ := hBounds n
  have hApprox := hSmall n hn
  have hExact := hTotal n
  grind

end Halving

section AtomicEvents
variable {Scalar State Atom : Type} [Field Scalar] [LE Scalar] [LT Scalar]
variable [LawfulOrderLT Scalar] [IsLinearOrder Scalar] [OrderedRing Scalar]

/-- An atomically represented event has positive mass exactly when some finite
partial sum of its atom weights is positive. This definition needs no chosen
infinite sum. For a countably supported nonnegative measure it is equivalent
to positivity of the event's measure. -/
def PositiveEvent (weights : State → Atom → Scalar) (state : State) (event : Atom → Prop) : Prop :=
  ∃ atoms : List Atom, (∀ atom, atom ∈ atoms → event atom) ∧ 0 < total atoms (weights state)

private theorem positiveAtomOfTotal (atoms : List Atom) (weights : Atom → Scalar)
    (h : 0 < total atoms weights) : ∃ atom, atom ∈ atoms ∧ 0 < weights atom := by
  induction atoms with
  | nil =>
    simp only [total] at h
    exact False.elim (by grind)
  | cons atom atoms ih =>
    by_cases hp : 0 < weights atom
    · exact ⟨atom, List.mem_cons_self, hp⟩
    · have hr : 0 < total atoms weights := by
        simp only [total] at h
        grind
      obtain ⟨other, hm, hPos⟩ := ih hr
      exact ⟨other, List.mem_cons_of_mem _ hm, hPos⟩

/-- If every occupied atom is shared with a different state, no positive
atomic event is exclusive to its original preparation. -/
theorem transferPositiveEvent (weights : State → Atom → Scalar)
    (shared : ∀ state atom, 0 < weights state atom →
      ∃ other, other ≠ state ∧ 0 < weights other atom)
    (state : State) (event : Atom → Prop) (h : PositiveEvent weights state event) :
    ∃ other, other ≠ state ∧ PositiveEvent weights other event := by
  obtain ⟨atoms, hEvent, hTotal⟩ := h
  obtain ⟨atom, hMem, hAtom⟩ := positiveAtomOfTotal atoms (weights state) hTotal
  obtain ⟨other, hDifferent, hOther⟩ := shared state atom hAtom
  refine ⟨other, hDifferent, [atom], ?_, ?_⟩
  · intro candidate hCandidate
    have he : candidate = atom := List.mem_singleton.mp hCandidate
    subst candidate
    exact hEvent atom hMem
  · simpa only [total, Semiring.add_zero] using hOther

/-- Incident-edge weights for the preparations indexed by the edge endpoints. -/
noncomputable def incidentWeights (endpoints : Atom → State × State)
    (weights : Atom → Scalar) (state : State) (atom : Atom) : Scalar := by
  classical
  exact if state = (endpoints atom).1 ∨ state = (endpoints atom).2 then weights atom else 0

/-- Distinct edge endpoints rule out exclusive events for all incident-edge
preparations. This covers the support argument independently of normalization. -/
theorem neverExclusiveIncidentEvent (endpoints : Atom → State × State)
    (weights : Atom → Scalar) (distinct : ∀ atom, (endpoints atom).1 ≠ (endpoints atom).2)
    (state : State) (event : Atom → Prop)
    (h : PositiveEvent (incidentWeights endpoints weights) state event) :
    ∃ other, other ≠ state ∧ PositiveEvent (incidentWeights endpoints weights) other event := by
  classical
  refine transferPositiveEvent (incidentWeights endpoints weights) ?_ state event h
  intro original atom hPos
  unfold incidentWeights at hPos
  split at hPos
  next belongs =>
    rcases belongs with left | right
    · refine ⟨(endpoints atom).2, ?_, ?_⟩
      · rw [left]; exact Ne.symm (distinct atom)
      · unfold incidentWeights
        rw [if_pos (Or.inr rfl)]
        exact hPos
    · refine ⟨(endpoints atom).1, ?_, ?_⟩
      · rw [right]; exact distinct atom
      · unfold incidentWeights
        rw [if_pos (Or.inl rfl)]
        exact hPos
  next outside => exact False.elim (by grind)

end AtomicEvents

end SharedEdge

#print axioms SharedEdge.commonCapacity
#print axioms SharedEdge.allocateSharedEdge

#print axioms SharedEdge.normalizeAllocation
#print axioms SharedEdge.massConservation
#print axioms SharedEdge.dyadicRemainder
#print axioms SharedEdge.remainderConverges
#print axioms SharedEdge.transferPositiveEvent

#print axioms SharedEdge.assignedProbabilityConverges
#print axioms SharedEdge.neverExclusiveIncidentEvent
