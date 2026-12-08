# Desingularization.Main — 最终主定理公理检查

最后更新：2026-12-07T20:44:55+00:00（UTC）
项目根目录：`<repo>`

## 1. 构建

- 构建运行：`modulep-20261207T162719Z`
- 目标：`Desingularization.Main`
- 依赖闭包：**36,145** 个模块
- 复用缓存：26,670
- 新编译：**9,475**
- 层级：74
- 并行度：6
- 编译耗时：约 **4 小时 10 分钟**
- 目标 `.olean` 编译成功；`TARGET_OK Desingularization.Main` 已出现

构建运行最终被标记为 `FAIL`，原因不是编译失败，而是最初的审计清单里包含了
`Desingularization.semistableReductionTheorem`。该定理不在 `Main.lean`，而在
`Desingularization.SemistableReductionEveryDiscreteValuationRing`。
随后已用正确的模块单独检查。

## 2. Main 内 40 个最终声明的公理检查

审计运行：`modulep-20261207T204442Z`

清单：`audit/main_decls.txt`，共 40 个声明。

结果：

```text
checked = 40
disallowed_axioms = []
唯一的公理集合 = [propext, Classical.choice, Quot.sound]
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

全部 40 个声明均输出：

```text
depends on axioms: [propext, Classical.choice, Quot.sound]
```

没有 `sorryAx`，没有额外公理。

## 3. SemistableReductionTheorem

`Desingularization.semistableReductionTheorem` 位于独立模块，单独运行：

- 运行：`modulep-20261207T203743Z`
- 模块：`Desingularization.SemistableReductionEveryDiscreteValuationRing`
- 闭包：36,340 模块
- 新编译：196
- 结果：**PASS**

```text
depends on axioms: [propext, Classical.choice, Quot.sound]
```

## 4. 证据

- `logs/modulep-20261207T162719Z/`：Main 完整编译
- `logs/modulep-20261207T203721Z/`：`strictLogResolutionTheorem` + `resolutionTheorem`
- `logs/modulep-20261207T204442Z/`：40 个 Main 声明
- `logs/modulep-20261207T203743Z/`：`semistableReductionTheorem`
- `audit/main_decls.txt`
- `state/module.json`

## 5. 限制

- 这是直接 `lean` 增量编译 + `#print axioms`，不是独立内核重放。
- 公理检查只能说明没有额外的公理依赖，不能验证数学语义或定义是否与标准数学一致。
- 尚未做 Lake 干净全量构建、PDF 对照或专家评审。
- 已编译的原始文件仍只是 38,409 个中的少数核心模块；不能据此宣称“全部 38,409 个文件通过”。
