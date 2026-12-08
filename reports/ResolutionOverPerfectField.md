# ResolutionOverPerfectField — 正特征消解定理验证

时间：2026-12-07T11:18:17+00:00（UTC）
运行 ID：`modulep-20261207T093635Z`
项目根目录：`<repo>`

## 结果

- 目标模块：`Desingularization.SemistableReduction.LocalRefinement.ResolutionOverPerfectFields`
- 目标声明：

```text
Desingularization.resolutionOverPerfectField
```

- 退出码：**0**
- 状态：**PASS**
- `TARGET_OK Desingularization.SemistableReduction.LocalRefinement.ResolutionOverPerfectFields`
- 公理检查：

```text
depends on axioms: [propext, Classical.choice, Quot.sound]
```

- `disallowed_axioms = []`，未发现 `sorryAx` 或额外公理。

## 范围

- 依赖闭包：**14,548** 个模块
- 复用缓存：10,027
- 本次新编译：**4,521** 个原始项目模块
- 依赖层级：62
- 并行度：4
- 耗时：约 **1 小时 41 分 37 秒**（09:36:40–11:18:17 UTC）
- 失败：0

该模块从稳定坐标图定理推出正特征完全域上的消解定理，并进一步声明
`ResolutionOverPerfectField`。

## 警告

目标及其依赖产生若干 Lean linter 警告，例如：

- `haveI` 可改为 `have`
- section variable 未使用
- `push` 语法/风格提示

这些是风格警告，不改变定理陈述，也不表示证明缺失；未发现错误级诊断。

## 证据

- `logs/modulep-20261207T093635Z/stdout.log`：完整编译与公理输出
- `logs/modulep-20261207T093635Z/stderr.log`
- `logs/modulep-20261207T093635Z/result.json`
- `state/module.json`
- `reports/StableChartsInAllAmbients.md`（依赖链前置结果）

## 限制

- 直接 `lean` 增量编译，不是 Lake 全量干净构建。
- 只验证了 `resolutionOverPerfectField` 这一条声明；不能外推到混合特征或 `Main`。
- 未做独立内核重放、数学语义审查或 PDF 对照。
