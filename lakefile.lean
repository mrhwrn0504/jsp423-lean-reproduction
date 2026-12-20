import Lake
open Lake DSL

package jsp423 where
  leanOptions := #[⟨`autoImplicit, false⟩]

/-- Pinned Mathlib matching upstream commit `8822f7ddef30fadbd92e1c6ab4ed897af356af5e`. -/
require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "db584cd6d46c92f209a44c0f1c829460d327499d"

/-- Upstream proof modules (pruned fixed-point edition in `sources_slim/`, 17 modules, -24.0% lines). -/
lean_lib ErdosProblems where
  srcDir := "sources_slim"
  roots := #[`ErdosProblems.Erdos527]

lean_lib BoundedGaps where
  srcDir := "sources_slim"
  roots := #[`BoundedGaps.BombieriVinogradov.Analytic.AdditiveLargeSieve.ConsecutiveInterval]

/-- Consolidated public interface (merges ExactStatement, NoSquareSumHypothesis, IndexShift, ReviewTargets). -/
@[default_target]
lean_lib JSP423 where
  roots := #[`JSP423]

/-- Pure-Lean replacement for all 14 Python scripts (fetch, patch, verify, audit, review, self-test). -/
lean_exe jsp423 where
  root := `Main
  supportInterpreter := true
