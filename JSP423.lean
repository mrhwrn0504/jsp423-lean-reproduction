import ErdosProblems.Erdos527

/-!
Consolidated Lean 4 interface for JSP-000423 / Erdős Problem 527.
Replaces four separate files (`ExactStatement.lean`, `NoSquareSumHypothesis.lean`,
`IndexShift.lean`, `ReviewTargets.lean`) with one minimal module.

Upstream mathematics: Marcus Michelen & Mehtaab Sawhney.
Upstream formalization: `plby/lean-proofs` (Codex / GPT-5.6 Sol),
commit `8822f7ddef30fadbd92e1c6ab4ed897af356af5e`.
Local consolidation & pure-Lean tooling: mrhwrn0504.
-/

open Filter MeasureTheory
open scoped BigOperators

namespace JSP423Audit

/-- Original real-coefficient problem retaining both upstream hypotheses. -/
theorem original_problem
    (a : ℕ → ℝ) (hsq : Erdos527.SquareSumDiverges a)
    (hsmall : Erdos527.DecaysFasterThanInvSqrt a) :
    ∀ᵐ ε ∂Erdos527.rademacherProductMeasure,
      ∃ z : ℂ, ‖z‖ = 1 ∧ Erdos527.SeriesConvergesAt a ε z :=
  Erdos527.erdos_527 a hsq hsmall

/-- Same statement with both hypotheses and convergence expanded. -/
theorem original_problem_expanded
    (a : ℕ → ℝ)
    (hsq : Tendsto (fun N ↦ ∑ n ∈ Finset.range N, |a n| ^ 2) atTop atTop)
    (hsmall : (fun n : ℕ ↦ |a n|) =o[atTop] (fun n : ℕ ↦ (Real.sqrt (n : ℝ))⁻¹)) :
    ∀ᵐ ε ∂Erdos527.rademacherProductMeasure,
      ∃ z : ℂ, ‖z‖ = 1 ∧
        Summable (fun n : ℕ ↦ ((ε n * a n : ℝ) : ℂ) * z ^ n)
          (SummationFilter.conditional ℕ) :=
  original_problem a hsq hsmall

/-- Equivalence between upstream conditional summability and ordinary partial sums. -/
theorem seriesConvergesAt_iff_partialSums (a ε : ℕ → ℝ) (z : ℂ) :
    Erdos527.SeriesConvergesAt a ε z ↔
      ∃ L : ℂ, Tendsto
        (fun N : ℕ ↦ ∑ n ∈ Finset.range N, ((ε n * a n : ℝ) : ℂ) * z ^ n)
        atTop (nhds L) := by
  change (∃ L : ℂ, Tendsto
    (fun s : Finset ℕ ↦ ∑ n ∈ s, ((ε n * a n : ℝ) : ℂ) * z ^ n)
    (SummationFilter.conditional ℕ).filter (nhds L)) ↔ _
  simp only [SummationFilter.conditional_filter_eq_map_range,
    Filter.tendsto_map'_iff, Function.comp_def]

/-- Original problem stated directly in terms of ordinary finite partial sums. -/
theorem original_problem_partial_sums
    (a : ℕ → ℝ) (hsq : Erdos527.SquareSumDiverges a)
    (hsmall : Erdos527.DecaysFasterThanInvSqrt a) :
    ∀ᵐ ε ∂Erdos527.rademacherProductMeasure,
      ∃ z : ℂ, ‖z‖ = 1 ∧ ∃ L : ℂ, Tendsto
        (fun N : ℕ ↦ ∑ n ∈ Finset.range N, ((ε n * a n : ℝ) : ℂ) * z ^ n)
        atTop (nhds L) := by
  filter_upwards [original_problem a hsq hsmall] with ε ⟨z, hz, hc⟩
  exact ⟨z, hz, (seriesConvergesAt_iff_partialSums a ε z).mp hc⟩

/-- Upstream analytic conclusion without the unused `SquareSumDiverges` hypothesis. -/
theorem ae_convergence_without_square_sum_divergence
    (a : ℕ → ℝ) (hsmall : Erdos527.DecaysFasterThanInvSqrt a) :
    ∀ᵐ ε ∂Erdos527.rademacherProductMeasure,
      ∃ z : ℂ, ‖z‖ = 1 ∧ Erdos527.SeriesConvergesAt a ε z :=
  Erdos527.ae_of_arbitrarily_high_measurable_good_sets
    Erdos527.rademacherProductMeasure _ fun η hη hηone ↦
      Erdos527.TerminalAE.exists_measurable_convergence_goodSet
        a hsmall (N0 := 1) (by norm_num)
        (Erdos527.TerminalAE.eventualAdaptiveTransitionBound a hsmall (N0 := 1) (by norm_num))
        η hη hηone

/-- Expanded statement without `SquareSumDiverges`. -/
theorem literal_statement
    (a : ℕ → ℝ)
    (hsmall : (fun n : ℕ ↦ |a n|) =o[atTop] (fun n : ℕ ↦ (Real.sqrt (n : ℝ))⁻¹)) :
    ∀ᵐ ε ∂Erdos527.rademacherProductMeasure,
      ∃ z : ℂ, ‖z‖ = 1 ∧
        Summable (fun n : ℕ ↦ ((ε n * a n : ℝ) : ℂ) * z ^ n)
          (SummationFilter.conditional ℕ) :=
  ae_convergence_without_square_sum_divergence a hsmall

/-- Finite-prefix bridge between `n = 0` and `n = 1` indexing conventions. -/
theorem partial_sums_drop_zero {E : Type*} [AddCommGroup E]
    [TopologicalSpace E] [IsTopologicalAddGroup E]
    (f : ℕ → E) (L : E)
    (h : Tendsto (fun N : ℕ ↦ ∑ n ∈ Finset.range N, f n) atTop (nhds L)) :
    Tendsto (fun N : ℕ ↦ ∑ n ∈ Finset.range N, f (n + 1)) atTop (nhds (L - f 0)) := by
  simpa only [Function.comp_def, Finset.sum_range_succ', add_sub_cancel_right] using
    (h.comp (tendsto_add_atTop_nat 1)).sub_const (f 0)

-- Direct kernel axiom & declaration inspection (replaces ReviewTargets.lean & regex log scraping).
#print axioms Erdos527.erdos_527
#print axioms JSP423Audit.original_problem
#print axioms JSP423Audit.original_problem_expanded
#print axioms JSP423Audit.original_problem_partial_sums
#print axioms JSP423Audit.ae_convergence_without_square_sum_divergence
#print axioms JSP423Audit.literal_statement
#print axioms JSP423Audit.partial_sums_drop_zero

#check Erdos527.rademacherMeasure_singleton_one
#check Erdos527.rademacherMeasure_singleton_neg_one
#check Erdos527.ae_rademacherProduct_signs
#check Erdos527.rademacherProductMeasure_map_eval
#check Erdos527.iIndepFun_eval_rademacherProduct

end JSP423Audit
