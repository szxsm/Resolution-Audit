# 独立内核重放记录

时间：2026-12-07T21:36:10+00:00（UTC）
工具链：Lean 4.33.1
项目根目录：`<repo>`

## 工具与边界

使用 Lean 4.33.1 自带的 `leanchecker`。它重放 `.olean` 环境并让 Lean 内核重新接受声明，
可以发现 `addDecl`/环境修改等“环境黑客”问题。

必须明确：

- 它**使用 Lean 自身内核**，不是 lean4lean/Nanoda 那种独立实现的内核。
- 它不执行公理策略；`sorryAx`/额外公理由 `#print axioms` 单独检查。
- 独立仓库 `leanprover/lean4checker` 已废弃，且其 `lean-toolchain` 为 4.29.0-rc8，
  不适用于本项目 4.33.1；因此使用内置版本。

运行环境：user/mount/net/PID namespace，非 root，源码和 `.olean` 只读挂载，
`guard_checker.so` 禁止 socket，但允许 `leanchecker` 调用受信任的 `/tool/bin/lean`。

## 结果

| 模块 | 结果 | 运行 ID |
|---|---|---|
| OpenFibres | PASS | `kernel-20261207T212903Z` |
| Desingularization.Main | PASS | `kernel-20261207T213129Z` |
| Desingularization.Statements | PASS | `kernel-20261207T213502Z` |
| StableChartsInAllAmbients | PASS | `kernel-20261207T213529Z` |
| ResolutionOverPerfectFields | PASS | `kernel-20261207T213533Z` |
| ComponentLogResolutionMixedChar | PASS | `kernel-20261207T213540Z` |
| SemistableReductionEveryDiscreteValuationRing | PASS | `kernel-20261207T213554Z` |
| GradingFromCoaction | PASS | `kernel-20261207T213607Z` |

全部退出码为 0。`Desingularization.Main` 重放耗时约 **1 分 26 秒**。

此外对 OpenFibres 运行过 `--fresh` 模式，结果 PASS；`Main` 使用普通模式，未做
`--fresh` 全常量重放（36,000+ 模块，代价过高）。

证据：

- `logs/kernel-*/stdout.log`
- `logs/kernel-*/stderr.log`
- `logs/kernel-*/exit_code`
- `audit/kernel_verification.jsonl`
- `state/kernel.json`（仅保留最后一次运行）

## 独立实现内核调查

- `leanprover/lean4checker`：README 明确标记为 deprecated；其 `lean-toolchain` 为
  `leanprover/lean4:v4.29.0-rc8`，不能直接用于 4.33.1。
- `digama0/lean4lean`：当前仓库 `lean-toolchain` 为 `leanprover/lean4:v4.36.0`，
  与项目的 4.33.1 `.olean` 不兼容；README 也说明它由 C++ 内核派生，并非完全独立实现。
- `ammkrn/nanoda_lib`：需要 `lean4export` 生成的导出文件；本次没有为 36,000+ 模块生成
  导出，也未验证其 Lean 4.33.1 格式兼容性。

因此本轮只完成 Lean 自带 `leanchecker` 的内核重放，没有完成真正独立实现的内核验证。

## 未完成

- 没有 lean4lean / Nanoda 的兼容版本实测。
- 没有构造“无效证明项”的负例；`leanchecker` 的拒绝能力未做独立负例验证。
- `--fresh` 未覆盖 `Main` 的全部 36,000+ 常量。
- 内核接受不等于数学语义正确，也不等于 PDF 陈述一致。

## 结论边界

在 Lean 4.33.1 下，上述 8 个模块的 `.olean` 均通过内置 `leanchecker` 的内核重放。
这支持“没有环境黑客/内核拒绝”的判断，但不能替代独立实现的内核、语义审查或 PDF 对照。
