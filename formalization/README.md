# Deterministic recommendation before stopping

[Q966History.lean](Q966History.lean) proves three results over the real numbers for an arbitrary finite vertex set.

- `unique_convex_maximizer` proves that every maximizing convex mixture is concentrated at the unique highest-scoring vertex. It compares the score deficit of each positive-weight coordinate with the total deficit.
- `separated_scores` proves a strict score advantage from the paper’s lead and perturbation bounds. The repeated vertex has ridge score at least 1/4 and perturbation at least −1/16. Every other vertex has ridge score zero and perturbation at most 1/16.
- `no_switch_before_stopping` proves by strong induction that the recommendation remains on the initial vertex in every live round before a specified horizon. Its separation hypothesis is required only along past histories that have always chosen the vertex. The recommendation may be any maximizing convex mixture. The live predicate permits the procedure to stop early.

In the paper, the simplex vertices are e₁, e₂, the origin and the thin auxiliary vertices. Affineness makes the score of a convex mixture the corresponding average of vertex scores. The paper derives the ridge scores from observations, establishes the perturbation event’s probability and proves that the stopping boundary crosses before the horizon. Those probabilistic, matrix and stopping-boundary steps remain outside this certificate.

The workflow pins Lean and Mathlib 4.30.0. With the pinned dependencies available, run `lake build Q966History` and `lake env lean -DwarningAsError=true Q966History.lean` in this directory. The source prints the axioms of all three declarations. [Workflow](../.github/workflows/lean.yml)
