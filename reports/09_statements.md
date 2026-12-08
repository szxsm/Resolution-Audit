# 数学陈述初步审查

时间：2026-12-07T21:50:00+00:00（UTC）
项目根目录：`<repo>`

本文件只做**初步**对照，不构成同行评审。结论状态：`NEEDS_EXPERT`。

## 1. 方法

- 读取 `overview.pdf` 第 2 页的主定理陈述和第 8 页的 Lean 名称表。
- 读取 `source/Resolution/Desingularization/Statements.lean` 中的定义。
- 对 strict log resolution、resolution、semistable reduction 做高层结构对照。
- 未逐行证明等价，未验证所有 typeclass 假设的可满足性。

## 2. 定义对照

### 2.1 `IsBlowup`

Lean：

```text
IsEffectiveCartier (I.comap π) ∧
∀ T g, IsEffectiveCartier (I.comap g) → ∃! h : T ⟶ X', h ≫ π = g
```

这是理想 sheaf blowup 的 universal property；与 PDF 的“单个理想 sheaf 的 blowup，未指定中心时无额外条件”一致。

### 2.2 `IsStrictNormalCrossingsAt`

Lean 要求：

- stalk 是 regular local ring；
- 存在 affine open、正则参数 `f : Fin n → Γ`；
- `D` 在该 open 上由某个子集 `J` 的乘积 `∏ i ∈ J, f i` 生成。

这与“Zariski 局部由正则参数的一部分乘积生成、且局部环正则”的 snc 定义一致。
需要专家确认：`D` 是否要求 reduced/radical；在 regular local ring 中由不同正则参数的乘积生成的理想是 radical，但 Lean 没有显式写 `IsRadical`。

### 2.3 `IsQuasiExcellentRing`

Lean 要求：

- Noetherian；
- 每个素理想的局部化是 G-ring（formal fibers geometrically regular）；
- 对每个有限型代数，regular locus 开（J-2）。

这与 Grothendieck 的 quasi-excellent 定义一致。`HasGeometricallyRegularFibers` 的具体形式
（对 `FG` 中间域量化）需要专家确认是否等价于通常的“几何正则纤维”。

### 2.4 `HasFFiniteResidueFieldAt`

Lean：

```text
∀ p [Fact p.Prime] [CharP (X.residueField x) p],
  (frobenius (X.residueField x) p).Finite
```

剩余特征 0 时没有这样的 `p`，条件空真；正剩余特征 p 时要求 Frobenius 有限，即 F-finite。与 PDF 一致。

## 3. 主定理对照

### 3.1 Strict log resolution

PDF 第 2 页与 Lean `StrictLogResolutionTheorem` 的高层结构一致：

- reduced、Noetherian、quasi-excellent；
- `B` closed、empty interior、包含 `Sing X`；
- `B` 上正剩余特征点 F-finite；
- 存在理想 `J`、blowup `π : W → X`；
- `W` regular、`π` proper、`π⁻¹(B)` snc、在 snc 开集上同构。

潜在差异：PDF 说 “the set G of points at which B is snc is open”，Lean 的
`IsStrictLogResolution` 用 `U : X.Opens` 表示该集合，并要求 `U = {x | IsStrictNormalCrossingsAt ...}`；
这与“G open”一致，但 `IsStrictNormalCrossingsAt` 的定义需专家核对。

### 3.2 Resolution

Lean `ResolutionTheorem` 明确：

- `U = (singularLocus X)ᶜ`，`Dense U`；
- 中心 `J.support ⊆ Sing X`；
- `IsBlowup`、`IsProper`、`IsRegular W`；
- `π` 在 `U` 上同构；
- `π⁻¹(Uᶜ)` snc。

与 PDF “B = Sing X，一次 blowup，正则轨迹上同构，例外除子 snc”一致。

### 3.3 Semistable reduction

Lean `SemistableReduction O`：

- `X` separated、locally finite type、quasi-compact、flat over `Spec O`；
- 光滑一般纤维；
- 存在有限扩张 `E/Frac(O)`、integral closure 的极大理想局部化（DVR）；
- 基变换后的 proper blowup `π`；
- `π` 在闭点以外同构；
- `IsRegularSemistable` 和 `IsLocallyStandardSemistable`。

与 PDF 的“有限扩张后，基变换、proper blowup、正则半稳定、一般纤维同构”结构一致。
`IsRegularSemistable` 的“每个不可约 ϖ 都是单位乘正则参数子集乘积”与标准 semistable 定义一致，
但 `IsLocallyStandardSemistable` 的 étale 局部标准模型条件需专家确认。

### 3.5 PF 与 LR

直接检查了两个内部核心声明：

- `hasPolynomialFamily_of_notAbhyankar`（PF）：PASS，标准三公理；
  证据 `logs/modulep-20261208T022334Z/`。
- `localRefinementUpToDim`（LR）：PASS，标准三公理；
  证据 `logs/modulep-20261208T022419Z/`。

`res-local-uniformization.pdf` 第 2 页明确说该论文不无条件证明 Theorem A，只证明
Theorem PF ⇒ Theorem A；PDF 第 45 页说论文不给出 PF 的证明。Lean 项目中 PF 是一个已证明
定理（不是额外公理），但 PF 的 Lean 陈述是否与 PDF 的 Theorem PF 完全一致，仍需专家对照。
LR 是 overview 第 9 节所述的局部细化定理；其 Lean 陈述与 PDF 的高层描述一致，但同样未逐行
验证。

## 4. 风险与未决问题

1. `HasGeometricallyRegularFibers` 的 `FG` 中间域量化是否精确等价于通常的 G-ring 定义。
2. `IsStrictNormalCrossingsAt` 是否要求 `D` reduced/radical；当前由乘积生成，需确认边界空集、重复参数等情况。
3. `IsQuasiExcellentRing` 是否覆盖 J-2 的所有有限型代数，还是只覆盖某种子类。
4. `SemistableReduction` 的有限扩张 `E` 是否确实对应“DVR 的有限扩张”，以及 `integralClosure` 局部化是否覆盖所有必要情形。
5. 未检查 `IsRegularSemistable` 与 “strict normal crossings divisor” 的等价性。
6. 未逐条对照四份专题 PDF 的定理编号；目前只对照 overview 的主定理。

## 5. 结论

- 初步看，主定理的假设和结论与 PDF 的高层陈述一致。
- 没有发现明显的定义弱化、结论隐藏到假设、或空类型/平凡实例。
- 但这不是专家审查，也没有形式化证明“Lean 定义 ↔ 标准定义”的等价。
- 所有上述问题标记为 `NEEDS_EXPERT`，不能据此宣称数学语义已通过。
