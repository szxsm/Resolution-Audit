# Resolution-Audit

对 **Resolution** Lean 4 项目核心链的局部、可复现构建 / 公理 / 内置内核审计。

> **本仓库不声称全部 38,409 个文件、全部声明或全部数学命题都已验证。**
> 它只记录实际编译和检查过的核心链，并明确列出未完成项。

## 关键数字

- Lean：`leanprover/lean4:v4.33.1`
- Mathlib：`0df444a360eaa60ab8c11dca51a86af692955474`
- 原始项目：38,409 个 Lean 文件，4,534,001 物理行，8 个 gzip 包
- 明确检查的目标模块：**10 个**
- `Desingularization.Main` 闭包：**36,145 个模块**
- 通过 `#print axioms` 的声明：**58 个**
- 唯一公理集合：`propext`、`Classical.choice`、`Quot.sound`
- 不允许公理：**无**（`disallowed_axioms=[]`）
- 内置 `leanchecker` 重放：**8 个模块全部 PASS**
- 词法扫描：38,409 个文件，去注释/字符串后 0 个直接关键词命中

## 已验证

| 项目 | 结果 | 范围 |
|---|---|---|
| 核心构建 | PASS | 10 个目标模块；`Main` 闭包 36,145 模块 |
| 传递公理 | PASS | 58 个声明；仅标准三公理 |
| 内置内核重放 | PASS | 8 个核心模块 |
| PF 定理 | PASS | `hasPolynomialFamily_of_notAbhyankar` |
| LR 定理 | PASS | `localRefinementUpToDim` |
| 静态关键词扫描 | 无直接命中 | 全部 38,409 个原始文件 |
| PDF 文本提取 | 完成 | 5 份 PDF，467 页 |
| PDF 主定理映射 | 初步 | overview 第 8 页表 |
| 数学语义 | 初步 | `reports/09_statements.md`，仍需专家 |

## 未验证

- 全部 38,409 个原始文件；
- 全部库的 Lake 干净全量构建；
- 独立实现内核（lean4lean 需要 Lean 4.36，与 4.33.1 不兼容；Nanoda 需要完整导出）；
- 专家级数学语义审查；
- 五份 PDF 的逐页对照；
- local-uniformization PDF 明确条件于 Theorem PF；Lean PF 已检查，但陈述精确匹配仍需专家。

## 重要修正

`Main` 初次运行被标记 `FAIL`，原因是审计清单误把 `semistableReductionTheorem`
放进 `Main`。该定理实际在 `SemistableReductionEveryDiscreteValuationRing`；构建本身成功，
修正后的审计全部通过。详见 `reports/Main.md`。

## 证据

- `reports/FINAL_REPORT_CN.md` / `reports/FINAL_REPORT_EN.md`
- `reports/Main.md`
- `reports/Kernel.md`
- `reports/09_statements.md`
- `reports/10_pdf_comparison.md`
- `reports/03_static_full.md`
- `audit/main_decls.txt`、`audit/kernel_verification.jsonl`、
  `audit/pdf_mapping.csv`、`audit/static_full.json`
- `scripts/`

## 复现

原始源码、PDF、构建缓存和日志**不在**本仓库中。复现时需要把原始源码放到
`source/Resolution`、固定依赖放到 `source/dependencies`，然后：

```bash
cd <repo>
flock -n state/pilot.lock echo FREE
bash scripts/module_parallel.sh Desingularization.Main --decl-file audit/main_decls.txt
bash scripts/module_parallel.sh \
  Desingularization.SemistableReductionEveryDiscreteValuationRing \
  --decl Desingularization.semistableReductionTheorem
bash scripts/check_kernel.sh Desingularization.Main
```

## 许可与再分发

- 原始 Lean 源码和 PDF **未包含**，也不因本仓库而重新授权。
- 本仓库只包含审计报告、小型审计摘要和审计脚本。
- 第三方材料的许可需单独核对。

## 状态

**局部审计**。核心链通过构建、公理和内置内核重放；全项目、独立实现内核、语义和逐页 PDF 验证仍未完成。
