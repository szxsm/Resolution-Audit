# StableChartsInAllAmbients — 稳定坐标图定理验证

时间：2026-12-07T09:36:31+00:00（UTC）
运行 ID：`modulep-20261207T090442Z`
项目根目录：`<repo>`

## 结果

- 目标模块：`Desingularization.SemistableReduction.StableCharts.StableChartsInAllAmbients`
- 退出码：**0**
- 状态：**PASS**
- 目标声明：

```text
Desingularization.SemistableReduction.FormalFlows.existsStableChartAdaptedToAxesInAllAmbients
```

- 公理检查：

```text
depends on axioms: [propext, Classical.choice, Quot.sound]
```

- `disallowed_axioms = []`，未发现 `sorryAx` 或额外公理。

## 范围

- 依赖闭包：**10,028** 个模块
- 复用缓存：8,690
- 本次新编译：**1,338** 个原始项目模块
- 依赖层级：55
- 并行度：4
- 耗时：约 **31 分 45 秒**（09:04:46–09:36:31 UTC）
- 失败：0

这是正特征分支的核心稳定坐标图定理。其完整依赖闭包已在 Lean 4.33.1 下编译，并在隔离环境内执行
`#check` 和 `#print axioms`。

## 关键修正

首次运行失败于：

```text
object file '.../GoodOpenLoci/StableChartAdaptedToAxes.olean' does not exist
```

原因是并行执行器把所有 `is_target=0` 的模块都当作依赖，原项目模块被错误地 `cd` 到
`source/dependencies/Resolution`，导致 1,337 个原始依赖被静默跳过。

修正：按 `kind=original/dependency` 选择源码根目录；`is_target` 只控制缓存跳过与 `.ok` 写入。

## 证据

- `logs/modulep-20261207T090442Z/stdout.log`：完整编译与公理输出
- `logs/modulep-20261207T090442Z/stderr.log`
- `logs/modulep-20261207T090442Z/result.json`
- `state/module.json`
- `reports/Statements.md`（前置基线）

## 限制

- 直接 `lean` 增量编译，不是 Lake 全量干净构建。
- 只验证了该单一陈述；不能外推到 `ResolutionOverPerfectField` 或 `Main`。
- 未做独立内核重放、数学语义审查或 PDF 对照。
