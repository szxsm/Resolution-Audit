# GradingFromCoaction — 第二个原始模块验证记录

时间：2026-12-07T06:14:58+00:00（UTC）
项目根目录：`<repo>`
运行 ID：`module-20261207T060310Z`

## 范围与来源

- 原始模块：`Desingularization/LogResolution/ResolutionOverIntegers/CohenRings/RegularDescent/GradingFromCoaction.lean`
- 源文件 SHA-256：`3fd5fd7ade1b234d0817bdaf07d960ebdf5f3de45923505495a89424bfd6752e`
- 文件大小：4,135 bytes；104 行；来自 `Resolution_part3of8.tar.gz`
- 工具链：Lean 4.33.1（`leanprover--lean4---v4.33.1`）
- 构建方式：复用 `workspace/pilot`；对依赖模块使用其默认编译选项，对原始项目模块使用 `autoImplicit=false`、`maxSynthPendingDepth=3`
- 隔离：user namespace + mount namespace + network namespace + PID namespace；只读源码 bind mount；可写 `/out`；`guard.so` 禁止 `execve`、socket 等
- 资源限制：`MemoryMax=12G`、`TasksMax=128`、`CPUQuota=400%`、`lean -j2`

## 依赖与构建

计划共 **1,269** 个模块（含目标模块）：
- 复用已有缓存：**811**
- 本次新编译：**458**
- 依赖闭包中未知外部模块：**0**

首次尝试在 `Batteries/Classes/RatCast` 失败，因为依赖模块被错误地套用了原项目的
`-DautoImplicit=false`；改为仅对 original 模块使用该选项后成功。该失败运行保留在
`logs/module-20261207T060248Z`，未删除。

最终运行退出码 **0**。目标 `.olean` 编译成功，随后在同一隔离环境中执行了 10 个声明的
`#check` 与 `#print axioms`。

## 公理结果

以下 10 个声明全部只依赖标准三公理：

1. `...HomogeneousChartData.counit_single`
2. `...HomogeneousChartData.counit_eq_sum`
3. `...HomogeneousChartData.mem_weightPiece_iff`
4. `...HomogeneousChartData.one_mem_weightPiece`
5. `...HomogeneousChartData.mul_mem_weightPiece`
6. `...HomogeneousChartData.coeff_mem_weightPiece`
7. `...HomogeneousChartData.sum_coeff_eq_of_isCounital`
8. `...HomogeneousChartData.coeff_of_mem_weightPiece`
9. `...HomogeneousChartData.coeff_apply_coeAddMonoidHom`
10. `...HomogeneousChartData.isInternal_weightPiece`

完整前缀：
`Desingularization.LogResolution.ExistenceOfResolution.CohenRingPBasis.HomogeneousChartData`

每个声明均输出：

```text
depends on axioms: [propext, Classical.choice, Quot.sound]
```

`disallowed_axioms = []`，未发现 `sorryAx` 或额外公理依赖。

## 警告

目标模块自身产生 3 条非致命警告：

- `counit_single` 与 `mem_weightPiece_iff` 的 section variable 未使用（Lean 自动包含提示）
- `gradedRingOfCoaction` 是 class type 的 semireducible definition

这些警告不改变定理陈述，也不表示证明缺失；但说明源代码存在可清理的风格问题，属于 P3 级
工程质量观察，而非数学或公理缺陷。

## 证据

- `logs/module-20261207T060310Z/stdout.log`：完整构建与 `#print axioms` 输出
- `logs/module-20261207T060310Z/stderr.log`：隔离与 systemd 输出
- `logs/module-20261207T060310Z/result.json`：退出码、公理、范围
- `state/module.json`：结构化运行状态
- `audit/module_order.json`：本次依赖拓扑计划（每次运行覆盖，历史副本见各 run 的 `plan.tsv`）
- 失败尝试：`logs/module-20261207T060248Z/`（保留作为工具修正证据）

## 限制

- 这是直接 `lean` 编译，不是 Lake 全量干净构建；未验证 `lake build` 的 target 覆盖。
- 只验证了本模块的 10 个声明；不能外推到其他模块或最终主定理。
- 依赖源码中的 `sorry` 警告（例如 Batteries 的 `RatCast`）不会自动使目标失败；本次目标的
  传递公理检查未发现 `sorryAx`，但独立内核重放尚未进行。
- 未做数学语义审查、PDF 对照或独立检查器验证。
