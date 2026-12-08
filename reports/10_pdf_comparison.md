# PDF 对照（初步）

时间：2026-12-07T21:45:00+00:00（UTC）
项目根目录：`<repo>`

## 1. PDF 与文本提取

| 文件 | 页数 | 本地 SHA-256 |
|---|---:|---|
| `papers/overview.pdf` | 105 | `4e1dd19a2ce5eab286dbed5aaf40ba3220b0e389c10ae1087ed776d5331ed74c` |
| `papers/res-local-uniformization.pdf` | 52 | `377fae97fa425d569c4577fd79fbf9fc3bcf8de42dd81bc8489a5128ed3511e2` |
| `papers/res-varieties.pdf` | 158 | `136f595e8f1f504c98f36b010a1ed87f1837bc6c75acb9635bd61f034adc8c2c` |
| `papers/res-quasi-excellent.pdf` | 36 | `771d2ed7694c13b9aa9ffe559155e627d1fd848f6f7329e1835ae1eb378c743c` |
| `papers/res-F-finite.pdf` | 116 | `f9bd255938fb63338a6c133aba31beba323e190b8088a56bd208b7e2122b86b9` |

使用 Windows Python + `pypdf 7.3.0` 提取文本，输出到：

```text
papers/text/<pdf-name>/page-NNN.txt
```

共 **467** 页文本（overview 105、local-uniformization 52、varieties 158、
quasi-excellent 36、F-finite 116）。提取可能有公式/排版缺失；关键公式应以 PDF 原页为准。

## 2. 总览中的定理映射

`overview.pdf` 第 8 页给出“theorem Lean name”表，直接映射到：

| PDF 标签 | Lean 声明 | 本次状态 |
|---|---|---|
| A | `Desingularization.strictLogResolutionTheorem` | 编译 + 公理 + 内核 |
| B/C | `Desingularization.resolutionTheorem` | 编译 + 公理 |
| C | `Desingularization.principalizationTheorem` | 编译 + 公理 |
| B/C | `Desingularization.logResolutionOverQuasiExcellent` | 编译 + 公理 |
| D/E | `Desingularization.semistableReductionTheorem` | 编译 + 公理 + 内核 |
| D/E | `Desingularization.semistableReductionFamilies` | 编译 + 公理 |
| F | `Desingularization.semistableLocalUniformizationResidueCharP` | 编译 + 公理 |
| G | `RationalConeComplexes.knudsenMumfordWaterman` | 仅名称映射 |
| H | `Desingularization.functorialResolutionCharZero` | 编译 + 公理 |
| H | `Desingularization.functorialPrincipalizationCharZero` | 编译 + 公理 |
| J(iii) | `Desingularization.resolutionOverPerfectField` | 编译 + 公理 + 内核 |
| M | `logResolutionOfFiniteFrobenius` | 仅名称映射 |
| I | `FunctorialOverPerfectFields.functorialResolution` | 仅名称映射 |
| I | `FunctorialOverIntegers.functorialResolutionOverIntegers` | 仅名称映射 |
| J(i)–(iv) | `WeakFactorizationAndEmbedded.*` | 仅名称映射 |
| K/L | `Together.Embedded.*` | 仅名称映射 |

CSV：`audit/pdf_mapping.csv`。

## 3. 重点陈述的高层对照

### 3.1 Strict log resolution

`overview.pdf` 第 2 页：

> Let X be a reduced Noetherian quasi-excellent scheme and B ⊆ X a closed subset with empty
> interior containing Sing X, such that every point of B of positive residue characteristic has
> F-finite residue field. Then the set G of points at which B is snc is open, and there is an ideal J
> with V(J) ⊆ B, invertible at every point of G, whose blowup π : W → X is proper, has W regular
> and π−1(B) snc, and is an isomorphism over G.

Lean `StrictLogResolutionTheorem`（`source/Resolution/Desingularization/Statements.lean:94`）：

```text
∀ (X : Scheme) [IsNoetherian X], IsQuasiExcellent X → IsReduced X →
∀ B : Closeds X, singularLocus X ⊆ B → interior B = ∅ →
  (∀ x ∈ B, HasFFiniteResidueFieldAt X x) →
  ∃ J W π, IsStrictLogResolution B J π
```

`IsStrictLogResolution` 包含 `J.support ⊆ B`、`IsBlowup`、`IsProper`、`IsRegular W`、
`π⁻¹(B)` 为 snc、`J` 在 snc 点可逆、并在 snc 开集上为同构。高层结构与 PDF 一致。

**尚未确认**：`HasFFiniteResidueFieldAt` 的定义是否精确覆盖“正剩余特征且 F-finite”；
`IsStrictNormalCrossingsAt` 是否与 PDF 的 Zariski 局部正则参数定义完全等价；`IsBlowup`
的 universal property 与“单个理想 sheaf 的 blowup”是否一致。这些需要专家逐行审查。

### 3.2 Resolution

`overview.pdf` 第 2 页说明：取 `B = Sing X`，得到由一次中心在 `Sing X` 的 blowup 完成的
消解，在正则轨迹上是同构，例外除子 snc。Lean `ResolutionTheorem` 明确要求：

- `U = (singularLocus X)ᶜ`，`Dense U`；
- `J.support ⊆ singularLocus X`；
- `IsBlowup π J`、`IsProper π`、`IsRegular W`；
- `IsIso (π ∣_ U)`；
- `π⁻¹(Uᶜ)` 为 snc。

这与 PDF 的高层陈述一致；仍需专家确认 `Dense U` 与“regular locus”定义、以及
`IsStrictNormalCrossings` 的边界条件。

### 3.3 Semistable reduction

PDF 第 2 页描述：对任意 DVR O 上平坦、有限型、光滑一般纤维的 O-scheme，存在有限扩张
E 和基变换后的 proper blowup，使 W 正则半稳定，且在一般纤维上为同构。Lean
`SemistableReductionTheorem` 定义为对所有 DVR O 的 `SemistableReduction O`；
`SemistableReduction` 内部包含有限扩张、局部化、blowup、`IsRegularSemistable`、
`IsLocallyStandardSemistable` 等条件。结构与 PDF 一致，但 `IsRegularSemistable`、
`IsLocallyStandardSemistable` 的精确定义仍需专家核对。

### 3.4 local-uniformization PDF 的 PF 条件

`res-local-uniformization.pdf` 第 2 页明确写道：该论文**不无条件证明 Theorem A**；它证明的是
Theorem PF ⇒ Theorem A（Theorem 9.1），其中 Theorem PF 是“approximate additive flows”的
存在性。PDF 第 45 页还说明，论文不给出 Theorem PF 的证明。

因此，单看这份 PDF，局部单值化结论是**条件性**的。项目声称 Theorem PF 已在 Lean 中形式化并
编译；本次直接检查了对应的 Lean 声明：

```text
Desingularization.SemistableReduction.AlgClosedValuedFields.FramesAndTaylorMaps.hasPolynomialFamily_of_notAbhyankar
```

结果：PASS，且只依赖 `[propext, Classical.choice, Quot.sound]`。
证据：`logs/modulep-20261208T022334Z/stdout.log`。

这说明 Lean 项目中 PF 是一个已证明的定理（不是额外公理），但 PF 的**数学陈述**是否与 PDF
中的 Theorem PF 完全一致，仍需专家对照。不能只凭公理检查就宣称“PDF 的 conditional 结论
已无条件验证”。

## 4. 限制

- 只做了 overview 的主定理映射；四份专题 PDF 的逐页定理编号/陈述尚未逐一对照。
- `pypdf` 文本可能有公式、上下标和符号丢失；关键处需看 PDF 原页。
- 这里的高层对照不是数学证明，也不构成同行评审。
- 没有验证 PDF 中的证明结构是否与 Lean 证明结构一致；只对照了陈述和名称。
- PDF 错误本身不能证明 Lean 定理错误；Lean 陈述与 PDF 不一致也不自动说明哪一方错误。

状态：**初步映射完成，逐条语义审查仍为 NEEDS_EXPERT。**
