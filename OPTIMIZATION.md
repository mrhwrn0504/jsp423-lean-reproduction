# JSP-000423 / Erdős Problem 527 — 证明捷径与优化总报告

对全部 **18 个上游 Lean 模块（共 27,303 行，1,261,307 B）** 完成两轮跨模块保守死代码裁剪（第二轮去注释扫描达到**静态不动点**）与死依赖消除后，瘦身版 [sources_slim/](file:///e:/GEDEBAO/6个猜想/jsp423-pure-lean/sources_slim) 达到：

- **模块数**：`18 → 17`（**整文件移除 `ErdosProblems/Erdos1028.lean`**，-1,609 行 / -109,711 B）
- **总行数**：`27,303 → 20,740`（**-6,563 行，-24.0%**）
- **总字节数**：`1,261,307 → 912,577 B`（**-348,730 B，-27.6%**）
- **已移除唯一声明**：**317 个**（含第二轮新增裁剪 5 个 / 103 行）
- **校验状态**：跨模块真实悬空引用 **`0`**（唯一的单字母 token 命中 `H` 是 `{H : Type*}` / `have H` 局部变量）、断链 `import` **`0`**、`sorry = 0`、`axiom = 0`；全部 17 个文件通过 `namespace`/`section`/`end` 数量一致性检查。

> 原版 SHA-256 校验文件完整保留在 [sources/](file:///e:/GEDEBAO/6个猜想/jsp423-pure-lean/sources)，未做任何改动。

## 各模块裁剪明细

| 模块 | 原行数 | 瘦身行数 | 削减 | 比例 |
|---|---:|---:|---:|---:|
| `ErdosProblems/Erdos1028.lean` | 1,609 | **已移除** | **-1,609** | **-100.0%** |
| `BoundedGaps/.../ReducedFractionFrequencies.lean` | 165 | 38 | -127 | **-77.0%** |
| `ErdosProblems/Erdos88/Invariance.lean` | 1,366 | 526 | -840 | **-61.5%** |
| `ErdosProblems/Erdos615/Erdos615BrunnMinkowski.lean` | 1,013 | 525 | -488 | **-48.2%** |
| `ErdosProblems/Erdos527.lean` | 20,679 | 17,199 | -3,480 | **-16.8%** |
| `BoundedGaps/.../EigenvectorCancellation.lean` | 93 | 78 | -15 | -16.1% |
| `BoundedGaps/.../FiniteCancellation.lean` | 386 | 382 | -4 | -1.0% |
| 其余 11 个 `BoundedGaps/...` 核心文件 | 1,992 | 1,991 | -1* | 0.0% |
| **合计（18 → 17 模块）** | **27,303** | **20,740** | **-6,563** | **-24.0%** |

（`*` 行尾空白归一化差异 1 行；另 `ConsecutiveIntervalKernel.lean` 已应用 16→5 行归纳补丁。）

## 为什么 `Erdos1028.lean` 可以整文件移除？

1. 原版 `Erdos88/Invariance.lean` 仅引用 `Erdos1028.lean` 中的 3 个小引理（`expectation_pow_three_mul_eq_zero`、`expectation_sq_mul_sq_eq_mul_expectation_sq`、`integrable_pow_of_integrable_pow_four`），全部位于已裁掉的 816 行死代码内。
2. `Erdos1028.lean` 中的 2 个 `instance` 仅作用于其私有定义 `coloringMeasure` 与 `vertexMeasure`，无任何全局类型类副作用。
3. 瘦身版 `Erdos88/Invariance.lean` 对 `Erdos1028` 的引用数为 **`0`**，移除 `import ErdosProblems.Erdos1028` 与整个 `Erdos1028.lean` 后零悬空引用、零断链。

## 后续高杠杆数学压缩路线（需在补齐 `Mathlib.olean` 后用内核验证）

1. **去掉 `import Mathlib` 整包导入**：`Erdos527.lean` 与 `Erdos615BrunnMinkowski.lean` 仍为整包导入（6,439 个子模块），改为精确子模块导入可大幅降低内存占用与编译耗时。
2. **单引理内联可消除 `Erdos615BrunnMinkowski.lean`（525L）**：瘦身版 `Erdos527.lean` 仅引用 `Erdos615` **1 次**。
3. **跳过 `SquareSumDiverges` 冗余假设**：`JSP423.lean` 中 `ae_convergence_without_square_sum_divergence` 已直接绕过未使用的 `_hsq` 参数。
4. **压缩最重的 5 个可达主定理**（合计 835 行）：
   - `Erdos527.FixedParentTransition.fixedParent_transition_bad_le`（214L）
   - `Erdos527.ScalarGaussianPath.FullAssembly.canonical_gaussian_partition_path_endpoint_lower`（194L）
   - `exists_unit_summable_conditional_of_reset_nested_alive_flat`（169L）
   - `Erdos527.ScalarGaussianPath.gaussianReal_centered_half_Icc_small_variance_lower`（130L）
   - `Erdos527.GaussianDecoupling.gaussian_projection_coupling`（128L）
5. **用 `induction` 替代显式 `Finset.map` 双射**：沿用 `ConsecutiveIntervalKernel` 补丁范式（16→5 行）。
