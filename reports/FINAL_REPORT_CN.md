# Resolution-Audit 最终报告（中文）

日期：2026-12-07T21:40:00+00:00（UTC）
项目根目录：`<repo>`
Git 基线：`167ad14442976e3bdbdea4862be9c98bdba2b193`（接手时）
原始资料：`<original-inputs>`

## 0. 结论摘要

本项目独立审查 IAS 公告的 Lean 数学成果。当前实际完成的是**核心定理链**，不是全部 38,409 个文件。

- 原始 Lean 文件：38,409 个，4,534,001 物理行，8 个 gzip tar。
- 工具链：Lean 4.33.1；Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`。
- 已编译 **8 个不同的原始文件**，形成 **36,145** 个模块的 `Main` 闭包。
- **58 个声明**通过 `#print axioms`；全部只依赖 `propext`、`Classical.choice`、`Quot.sound`。
- `disallowed_axioms=[]`，在已检查声明中未发现 `sorryAx`、额外公理或环境黑客导致的额外信任。
- `leanchecker` 对 8 个核心模块的内核重放全部返回 0。
- 未完成：Lake 干净全量构建、lean4lean/Nanoda 独立实现内核、数学语义审查、PDF 逐条对照、全部 38,409 文件的覆盖。

因此，能负责地说：

> **已检查的核心链在 Lean 4.33.1 下编译成功，最终声明不依赖 `sorryAx` 或额外公理，并通过内置内核重放。**

不能负责地说：

> **“全部 38,409 个文件通过”或“全部数学成果已被独立验证”。**

## 1. 审查范围与方法

### 1.1 资料

- 8 个独立 gzip tar，解压到 `source/Resolution`，原件保留在 Windows 下载目录。
- `audit/source_manifest.json` 记录每个文件的 SHA-256、大小、行数。
- 官方身份未经签名认证；本地 SHA-256 只是内容指纹。
- PDF 工作副本已复制到 `papers/`，哈希见第 6 节。

### 1.2 工具链与依赖

- Lean：`leanprover/lean4:v4.33.1`，commit `819816b2e0a3bf405af45ae5c7af2491d8f5bee6`。
- Mathlib：`0df444a360eaa60ab8c11dca51a86af692955474`。
- 其他依赖按 `lake-manifest.json` 固定版本。
- 未使用 Lake 的用户缓存；直接对固定源码编译，输出到 `workspace/pilot`。

### 1.3 编译与隔离

- user/mount/net/IPC/UTS/PID namespace；非 root；源码只读；网络关闭。
- `guard.so` 禁止 `execve`/socket 等；检查器使用允许 `lean` 的 `guard_checker.so`。
- 6 个 P-core，6 路并行；Mathlib 与原始项目使用 `autoImplicit=false`、`maxSynthPendingDepth=3`；
  Batteries/Aesop 等使用默认选项。

## 2. 构建结果

| 目标 | 结果 | 闭包 | 新编译 | 证据 |
|---|---|---:|---:|---|
| OpenFibres | PASS | 920 | 1 | `logs/module-20261207T060234Z/` |
| GradingFromCoaction | PASS | 1,269 | 458 | `logs/module-20261207T060310Z/` |
| Desingularization.Statements | PASS | 8,691 | 7,650 | `logs/modulep-20261207T072319Z/` |
| StableChartsInAllAmbients | PASS | 10,028 | 1,338 | `logs/modulep-20261207T090442Z/` |
| ResolutionOverPerfectFields | PASS | 14,548 | 4,521 | `logs/modulep-20261207T093635Z/` |
| ComponentLogResolutionMixedChar | PASS | 21,328 | 11,436 | `logs/modulep-20261207T113807Z/` |
| Desingularization.Main | PASS | 36,145 | 9,475 | `logs/modulep-20261207T162719Z/` |
| SemistableReductionEveryDiscreteValuationRing | PASS | 36,340 | 196 | `logs/modulep-20261207T203743Z/` |

`Main` 初次运行被标记 FAIL，原因是审计清单误把 `semistableReductionTheorem` 放进 `Main`；
该定理实际位于 `SemistableReductionEveryDiscreteValuationRing`。这不是编译失败。
重新审计后 `Main` PASS，`audit/main_decls.txt` 中 40 个声明全部通过。

## 3. 公理结果

### 3.1 Main 的 40 个最终声明

运行：`modulep-20261207T204442Z`
清单：`audit/main_decls.txt`

```text
checked = 40
disallowed_axioms = []
唯一公理集合 = [propext, Classical.choice, Quot.sound]
```

包括：

- `strictLogResolutionTheorem`
- `resolutionTheorem`
- `logResolutionOfPairsTheorem`
- `principalizationTheorem`
- `localUniformizationTheorem`
- `logResolutionOverQuasiExcellent`
- `logResolutionPerfectCharP` / `resolutionPerfectCharP`
- `logResolutionFFiniteField` / `resolutionFFiniteField`
- `logResolutionCharZeroField` / `resolutionCharZeroField`
- `logResolutionNumberField` / `resolutionNumberField`
- `logResolutionInt` / `resolutionInt`
- `logResolutionRingOfIntegers` / `resolutionRingOfIntegers`
- `logResolutionWittVectors` / `resolutionWittVectors`
- `logResolutionCompleteDVRCharZero` / `resolutionCompleteDVRCharZero`
- `logResolutionPadicIntegers` / `resolutionPadicIntegers`
- `strictNormalCrossingsModelRingOfIntegers`
- `semistableReductionResidueCharP`、`semistableReductionPowerSeries`、
  `semistableReductionWittVectors`、`semistableReductionPadicIntegers`、
  `semistableReductionNumberField`、`semistableReductionFamilies`
- `semistableLocalUniformizationEqualChar`、`...EqualCharWeak`、
  `...MixedChar`、`...ResidueCharP`
- `functorialResolutionCharZero`、`functorialPrincipalizationCharZero`
- `blowupChartsTheorem`、`blowupExistenceTheorem`、`blowupProperTheorem`

### 3.2 其他核心声明

- `StableChartsInAllAmbients`：`existsStableChartAdaptedToAxesInAllAmbients`，标准三公理。
- `ResolutionOverPerfectFields`：`resolutionOverPerfectField`，标准三公理。
- `ComponentLogResolutionMixedChar`：`componentLogResolutionMixedChar`，标准三公理。
- `SemistableReductionEveryDiscreteValuationRing`：`semistableReductionTheorem`，标准三公理。
- `PolynomialFamilyOfNonAbhyankar`：`hasPolynomialFamily_of_notAbhyankar`（PF），标准三公理。
- `ResolutionInPositiveCharacteristic`：`localRefinementUpToDim`（LR），标准三公理。
- OpenFibres：2 个声明；GradingFromCoaction：10 个声明；均标准三公理。

合计 **58 个声明**，唯一公理集合为 `[propext, Classical.choice, Quot.sound]`。

## 4. 内核重放

工具：Lean 4.33.1 自带 `leanchecker`。

| 模块 | 结果 |
|---|---|
| OpenFibres | PASS |
| Desingularization.Main | PASS（约 1 分 26 秒） |
| Desingularization.Statements | PASS |
| StableChartsInAllAmbients | PASS |
| ResolutionOverPerfectFields | PASS |
| ComponentLogResolutionMixedChar | PASS |
| SemistableReductionEveryDiscreteValuationRing | PASS |
| GradingFromCoaction | PASS |

说明：

- `leanchecker` 重放 `.olean` 环境并让 Lean 内核重新接受声明，可发现环境修改。
- 它使用的是 Lean 自身内核，**不是** lean4lean/Nanoda 这类独立实现。
- `leanprover/lean4checker` 已废弃，且其锁定工具链为 4.29.0-rc8，不适用于 4.33.1。
- `--fresh` 只在 OpenFibres 上验证；`Main` 未做 36,000+ 常量的全量 fresh 重放。

## 5. 数学语义与 PDF

### 5.1 语义

已完成**初步**的数学陈述对照，详见 `reports/09_statements.md`。初步看：

- `IsBlowup` 使用理想 sheaf 的 universal property；
- `IsStrictNormalCrossingsAt` 使用正则参数子集乘积；
- `IsQuasiExcellentRing` 使用 Noetherian + G-ring + J-2；
- `HasFFiniteResidueFieldAt` 与 F-finite 定义一致；
- strict log resolution、resolution、semistable reduction 的高层假设/结论与 overview PDF 一致。

但仍需专家确认：

- `HasGeometricallyRegularFibers` 的 `FG` 中间域量化是否精确等价于 G-ring；
- snc 定义是否隐含 reduced/radical 要求；
- `IsRegularSemistable` 与标准 semistable 定义的等价性；
- `SemistableReduction` 中有限扩张/整闭局部化的精确含义；
- 是否存在结论隐藏在 typeclass/假设中、维数或特征限制遗漏、regular 与 smooth 混淆等。

### 5.2 PDF

已复制到 `papers/`，本地 SHA-256：

```text
4e1dd19a2ce5eab286dbed5aaf40ba3220b0e389c10ae1087ed776d5331ed74c  overview.pdf
377fae97fa425d569c4577fd79fbf9fc3bcf8de42dd81bc8489a5128ed3511e2  res-local-uniformization.pdf
136f595e8f1f504c98f36b010a1ed87f1837bc6c75acb9635bd61f034adc8c2c  res-varieties.pdf
771d2ed7694c13b9aa9ffe559155e627d1fd848f6f7329e1835ae1eb378c743c  res-quasi-excellent.pdf
f9bd255938fb63338a6c133aba31beba323e190b8088a56bd208b7e2122b86b9  res-F-finite.pdf
```

已用 Windows Python + `pypdf 7.3.0` 提取 467 页文本到 `papers/text/`；
`overview.pdf` 第 8 页的定理表已映射到 `audit/pdf_mapping.csv`，并对 strict log resolution、
resolution、semistable reduction 做了高层陈述对照，详见 `reports/10_pdf_comparison.md`。
四份专题 PDF 的逐页定理编号/公式尚未逐一对照；精确语义仍需专家审查，因此 PDF 项为 **PARTIAL**。
PDF 错误本身不能证明 Lean 定理错误。

## 6. 发现与风险

### P0

在已检查的 58 个声明范围内，未发现：

- `sorryAx` 依赖；
- 额外公理；
- 内核重放失败；
- `addDecl`/环境黑客导致的信任绕过。

### P1

未对数学定义和定理陈述做专家级语义审查，因此不能排除潜在的定义弱化或假设不匹配。
当前状态是 `UNRESOLVED`，不是“已确认无问题”。

### P2

PDF 与 Lean 陈述的逐条对照尚未完成。

### P3

- 并行执行器最初有两个实现错误（依赖模块选项、original/dependency 路径），已修复。
- Mathlib 必须使用 `autoImplicit=false`；错误缓存已隔离到
  `workspace/badflags_mathlib_oks_20261207T072305Z/`。
- 依赖 `Batteries/Classes/RatCast.lean` 有 `sorry` 警告；已检查目标未传递依赖 `sorryAx`，
  但这是依赖源码的工程质量问题。
- 覆盖范围仅 8/38,409 个原始文件。

## 7. 复现命令

```bash
cd <repo>
flock -n state/pilot.lock echo FREE

# 重新审计 Main 的 40 个声明
bash scripts/module_parallel.sh Desingularization.Main --decl-file audit/main_decls.txt

# 单独审计 semistableReductionTheorem
bash scripts/module_parallel.sh \
  Desingularization.SemistableReductionEveryDiscreteValuationRing \
  --decl Desingularization.semistableReductionTheorem

# 内核重放
bash scripts/check_kernel.sh Desingularization.Main
```

## 8. 证据索引

- `reports/Main.md`：Main 40 个声明
- `reports/StableChartsInAllAmbients.md`
- `reports/ResolutionOverPerfectField.md`
- `reports/ComponentLogResolutionMixedChar.md`
- `reports/Kernel.md`
- `reports/Statements.md`
- `audit/main_decls.txt`
- `audit/kernel_verification.jsonl`
- `audit/pdf_mapping.csv`、`audit/static_full.json`
- `logs/modulep-*/`、`logs/kernel-*/`
- `state/module.json`、`state/kernel.json`
- `STATUS.md`、`HANDOFF.md`

## 9. 最终判定

| 检查项 | 状态 | 覆盖 |
|---|---|---|
| 原始资料完整性 | PASS（本地指纹） | 8 tar / 38,409 Lean |
| 核心链编译 | PASS | 8 个原始文件 / 36,145 模块闭包 |
| 传递公理 | PASS | 58 个声明 |
| 内置内核重放 | PASS | 8 个核心模块 |
| 独立实现内核 | NOT DONE | lean4lean/Nanoda 未验证 |
| 数学语义 | PARTIAL | 初步对照完成，仍需专家 |
| PDF 对照 | PARTIAL | 已提取 467 页；主定理表已映射；逐页语义待专家 |
| 全量 38,409 文件 | NOT DONE | 仅核心链 |

**总体状态：核心链通过编译、公理与内置内核重放；全项目与数学语义审查未完成。**
