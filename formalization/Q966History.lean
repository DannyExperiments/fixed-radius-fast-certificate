import Mathlib

/-! Conditional deterministic core of the fixed-radius FAST counterexample.
The vertex scores and convex weights are real; ties away from the recurrent
vertex are permitted. Indices of rounds in this module start at zero. -/
open scoped BigOperators

namespace FASTHistory
variable {V : Type*} [Fintype V] [DecidableEq V]

def Pure (w : V → ℝ) (best : V) : Prop := ∀ i, w i = if i = best then 1 else 0

/-- If one vertex strictly outscores every rival, every maximizing convex
combination puts all its weight on that vertex. -/
theorem unique_convex_maximizer (best : V) (s w : V → ℝ)
    (nonneg : ∀ i, 0 ≤ w i) (normalized : ∑ i, w i = 1)
    (gap : ∀ i, i ≠ best → s i < s best)
    (optimal : s best ≤ ∑ i, w i * s i) : Pure w best := by
  classical
  have nonnegTerm (i : V) : 0 ≤ w i * (s best - s i) := by
    apply mul_nonneg (nonneg i)
    by_cases hi : i = best
    · simp [hi]
    · exact sub_nonneg.mpr (gap i hi).le
  have total : (∑ i, w i * (s best - s i)) ≤ 0 := by
    simp_rw [mul_sub]
    rw [Finset.sum_sub_distrib, ← Finset.sum_mul, normalized, one_mul]
    linarith
  have away (i : V) (hi : i ≠ best) : w i = 0 := by
    by_contra hn
    have hp : 0 < w i * (s best - s i) :=
      mul_pos (lt_of_le_of_ne (nonneg i) (Ne.symm hn)) (sub_pos.mpr (gap i hi))
    have hle := Finset.single_le_sum (f := fun j => w j * (s best - s j))
      (fun j _ => nonnegTerm j) (Finset.mem_univ i)
    linarith
  have concentrate : (∑ i, w i) = w best :=
    Finset.sum_eq_single best (fun i _ h => away i h) (by simp)
  intro i
  by_cases hi : i = best
  · subst i
    simpa using concentrate.symm.trans normalized
  · simp [hi, away i hi]

omit [Fintype V] [DecidableEq V] in
/-- The paper's repeated-action numerical margins are uniform over every
rival vertex, including the thin auxiliary vertices of the full simplex. -/
theorem separated_scores (best : V) (ridge perturb : V → ℝ)
    (lead : 1/4 ≤ ridge best) (safe : -(1/16) ≤ perturb best)
    (flat : ∀ i, i ≠ best → ridge i = 0)
    (small : ∀ i, i ≠ best → perturb i ≤ 1/16) :
    ∀ i, i ≠ best → ridge i + perturb i < ridge best + perturb best := by
  intro i hi
  rw [flat i hi]
  linarith [small i hi]

/-- A recommendation is observable only until stopping. If round k is live,
every earlier round was live. At later live rounds the score-gap hypothesis
is needed only along the repeated-best history. -/
theorem no_switch_before_stopping (T : ℕ) (best : V)
    (live : ℕ → Prop) (down : ∀ {j k}, j ≤ k → live k → live j)
    (weights scores : ℕ → V → ℝ)
    (initial : Pure (weights 0) best)
    (nonneg : ∀ k i, 0 ≤ weights k i)
    (normalized : ∀ k, ∑ i, weights k i = 1)
    (recommend : ∀ k, live k → scores k best ≤ ∑ i, weights k i * scores k i)
    (gap : ∀ k, 0 < k → k < T → live k →
      (∀ j, j < k → Pure (weights j) best) →
      ∀ i, i ≠ best → scores k i < scores k best) :
    ∀ k, k < T → live k → Pure (weights k) best := by
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    intro hk hLive
    by_cases hzero : k = 0
    · simpa [hzero] using initial
    · apply unique_convex_maximizer best (scores k) (weights k)
        (nonneg k) (normalized k) _ (recommend k hLive)
      apply gap k (Nat.pos_of_ne_zero hzero) hk hLive
      intro j hj
      exact ih j hj (hj.trans hk) (down hj.le hLive)

#print axioms unique_convex_maximizer
#print axioms separated_scores
#print axioms no_switch_before_stopping
end FASTHistory
