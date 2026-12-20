# JSP-000423 Pure-Lean 4 Project

Zero-Python, minimal pure-Lean 4 consolidation of `mrhwrn0504/jsp423-lean-reproduction` (Erdős Problem 527).

## Files (4 total, 0 `.py`, 0 `.json`, 0 `.patch`)

- `lean-toolchain` — pinned to `leanprover/lean4:v4.33.0` (matches upstream Mathlib).
- `lakefile.lean` — declarative Lake package & pinned Mathlib dependency (replaces `reproduce.py`, `incremental.py`).
- `JSP423.lean` — single consolidated interface merging `ExactStatement.lean`, `NoSquareSumHypothesis.lean`, `IndexShift.lean`, and `ReviewTargets.lean`, plus direct `#print axioms` / `#check` inspection.
- `Main.lean` — pure Lean 4 CLI replacing all 14 Python scripts, `sources.lock.json`, `targets.json`, and `patches/kernel-v4.33.0.patch`.

## Commands

```sh
lake exe jsp423 fetch    # Download 18 pinned upstream .lean files, normalize LF, apply patch, verify SHA-256
lake exe jsp423 audit    # Verify SHA-256 digests of all 18 prepared upstream modules
lake exe jsp423 verify   # Build JSP423 via Lake and check exact standard axioms (propext, Classical.choice, Quot.sound)
lake exe jsp423 test     # Run 6 built-in pure-Lean self-tests
```

## Key Findings

1. Converting the 14 `.py` files (1,380 lines) to pure Lean/Lake eliminates **100%** of Python/JSON/patch tooling, but **does not** shorten the mathematical proof itself — the proof lives inside the 18 upstream `.lean` modules (**27,314 lines**, of which `Erdos527.lean` alone is **20,679 lines**).
2. Static reachability analysis of `Erdos527.lean` found **218 potentially unreachable non-instance declarations (~3,825 lines, ~18.5%)** beyond the declarations reachable from `erdos_527`, `ae_convergence`, `exists_measurable_convergence_goodSet`, `eventualAdaptiveTransitionBound`, and the 5 model declarations. Kernel-level dead-code pruning (using `Lean.Environment` dependency closure) is the real path to a smaller proof.
3. The `SquareSumDiverges` hypothesis carried by `Erdos527.erdos_527` is unused by the analytic core (exposed directly by `JSP423Audit.ae_convergence_without_square_sum_divergence`).

## Attribution

- Informal mathematics: Marcus Michelen & Mehtaab Sawhney
- Upstream Lean formalization: `plby/lean-proofs` (Codex / GPT-5.6 Sol), commit `8822f7ddef30fadbd92e1c6ab4ed897af356af5e`
- Original reproduction & Python tooling: 王泉智 (`mrhwrn0504/jsp423-lean-reproduction`)
