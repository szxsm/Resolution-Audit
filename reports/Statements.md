# Desingularization.Statements — 基础陈述模块编译记录

时间：2026-12-07T09:03:45+00:00（UTC）
运行 ID：`modulep-20261207T072319Z`
项目根目录：`<repo>`

## 结果

- 目标：`Desingularization.Statements`
- 退出码：**0**
- 状态：**PASS**
- `TARGET_OK Desingularization.Statements`
- 目标 `.olean`：`workspace/pilot/Desingularization/Statements.olean`（801,264 bytes）

## 范围

- 依赖闭包：**8,691** 个模块
- 复用有效缓存：1,041
- 本次新编译：**7,650**
- 依赖层级：122 层
- 并行度：4 路
- 耗时：约 **1 小时 40 分钟**（07:23–09:03 UTC）
- 失败：0

这是定义与定理陈述基线，不包含本次运行的公理检查（`declarations` 为空）。它证明原始
`Statements` 模块可以在 Lean 4.33.1 下、使用固定依赖版本编译成功。

## 关键修正

并行版最初失败于：

```text
Mathlib/LinearAlgebra/TensorProduct/Quotient.lean:84:20: error: unsolved goals
```

根因：Mathlib 的 `lakefile.lean` 要求 `autoImplicit=false`、`maxSynthPendingDepth=3`；
先前依赖模块使用了 Lean 默认选项。

修正后：

- `mathlib` 包与原始项目模块使用 `autoImplicit=false`、`maxSynthPendingDepth=3`
- Batteries、Aesop 等其他依赖使用默认选项
- 错误的 Mathlib 缓存已隔离到
  `workspace/badflags_mathlib_oks_20261207T072305Z/`，未作为有效证据
- `Mathlib/LinearAlgebra/TensorProduct/Quotient` 在修正后编译通过

## 证据

- `logs/modulep-20261207T072319Z/stdout.log`
- `logs/modulep-20261207T072319Z/stderr.log`
- `logs/modulep-20261207T072319Z/result.json`
- `state/module.json`
- `audit/module_order.json`
- `audit/module_levels.json`
- 每次运行的 `logs/<run_id>/levels/*.tsv`

## 限制

- 这是直接 `lean` 增量编译，不是 Lake 全量干净构建。
- `Statements` 没有定理声明，因此本次没有 `#print axioms` 证据。
- 不能据此推断后续证明模块或 `Main` 主定理通过。
