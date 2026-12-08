# ComponentLogResolutionMixedChar — 混合特征分量消解定理

时间：2026-12-07T16:27:13+00:00（UTC）
运行 ID：`modulep-20261207T113807Z`
项目根目录：`<repo>`

## 结果

- 目标模块：
  `Desingularization.LogResolution.ResolutionOverIntegers.LogResolutionOverDedekind.LocalToGlobalLogResolution.MixedCharLogResolution.ComponentLogResolutionMixedChar`
- 目标声明：

```text
Desingularization.LogResolution.ExistenceOfResolution.ComponentLogResolution.componentLogResolutionMixedChar
```

- 退出码：**0**
- 状态：**PASS**
- `TARGET_OK` 已出现
- 公理检查：

```text
depends on axioms: [propext, Classical.choice, Quot.sound]
```

- `disallowed_axioms = []`，未发现 `sorryAx` 或额外公理。

## 范围

- 依赖闭包：**21,328** 个模块
- 复用缓存：9,892
- 本次新编译：**11,436** 个原始模块
- 依赖层级：75
- 并行度：6
- 耗时：约 **4 小时 49 分钟**（11:38:07–16:27:13 UTC）
- 失败：0

期间曾短暂尝试 8 路并行，确认机器只启用 6 个 P-core 后改为 6 路；缓存保留，未重复已完成模块。

## 证据

- `logs/modulep-20261207T113807Z/stdout.log`
- `logs/modulep-20261207T113807Z/stderr.log`
- `logs/modulep-20261207T113807Z/result.json`
- `state/module.json`
- `reports/ResolutionOverPerfectField.md`（正特征分支前置结果）

## 限制

- 直接 `lean` 增量编译，不是 Lake 全量干净构建。
- 只验证了 `componentLogResolutionMixedChar` 一条声明。
- 未做独立内核重放、数学语义审查或 PDF 对照。
- 该结果不自动推出 `Main` 中全部最终定理通过。
