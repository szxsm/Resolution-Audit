# Resolution-Audit

Partial, reproducible build, axiom and bundled-kernel audit of the
**Resolution** Lean 4 project.

> **This repository is not a claim that all 38,409 files, all declarations, or
> all mathematical statements have been verified.** It documents the core chain
> that was actually compiled and checked, and clearly lists what remains open.

## Headline numbers

- Lean toolchain: `leanprover/lean4:v4.33.1`
- Mathlib: `0df444a360eaa60ab8c11dca51a86af692955474`
- Original project: 38,409 Lean files, 4,534,001 physical lines, 8 gzip archives
- Checked target modules: **10**
- `Desingularization.Main` closure: **36,145 modules**
- Declarations checked with `#print axioms`: **58**
- Axiom set in all checked declarations: `propext`, `Classical.choice`, `Quot.sound`
- Disallowed axioms: **none** (`disallowed_axioms=[]`)
- Modules replayed with bundled `leanchecker`: **8**, all PASS
- Lexical scan: 38,409 files, 0 direct keyword hits after stripping comments/strings

## What was verified

| Check | Result | Scope |
|---|---|---|
| Core build | PASS | 10 target modules; `Main` closure 36,145 modules |
| Transitive axioms | PASS | 58 declarations; only the standard three |
| Bundled kernel replay | PASS | 8 core modules |
| PF theorem | PASS | `hasPolynomialFamily_of_notAbhyankar` |
| LR theorem | PASS | `localRefinementUpToDim` |
| Static keyword scan | no direct hits | all 38,409 original Lean files |
| PDF text extraction | done | 5 PDFs, 467 pages |
| PDF main-theorem mapping | preliminary | overview page 8 table |
| Mathematical semantics | preliminary | `reports/09_statements.md`; needs expert |

The checked core includes `Desingularization.Main` with 40 final declarations:
`strictLogResolutionTheorem`, `resolutionTheorem`, `logResolutionOfPairsTheorem`,
`principalizationTheorem`, `localUniformizationTheorem`, the perfect/F-finite/
characteristic-zero/number-field/integer/Witt/DVR variants, semistable-reduction
variants, `functorialResolutionCharZero`, and others.

`semistableReductionTheorem`, `resolutionOverPerfectField`,
`existsStableChartAdaptedToAxesInAllAmbients`,
`componentLogResolutionMixedChar`, PF and LR were checked separately.

## What was not verified

- All 38,409 original Lean files (only the core chain and its dependencies were built).
- A clean full `lake build` of every library.
- An **independently implemented** kernel: `lean4lean` requires Lean 4.36 and is
  not compatible with 4.33.1; Nanoda would need a full `lean4export` export.
  Bundled `leanchecker` uses Lean's own kernel.
- Expert mathematical-semantic review.
- Page-by-page comparison of all five PDFs; only the overview theorem table and
  high-level statements were mapped.
- The local-uniformization paper is conditional on Theorem PF in the PDF; the
  Lean PF declaration was checked, but its exact statement matching still needs
  expert review.

## Important correction

The first `Main` run was marked `FAIL` because the audit list incorrectly put
`semistableReductionTheorem` in `Main`. The theorem is in
`Desingularization.SemistableReductionEveryDiscreteValuationRing`; the build
itself succeeded, and the corrected audits pass. See `reports/Main.md`.

## Evidence

- `reports/FINAL_REPORT_CN.md` / `reports/FINAL_REPORT_EN.md`
- `reports/Main.md` — 40 Main declarations
- `reports/Kernel.md` — bundled kernel replay
- `reports/09_statements.md` — preliminary semantic comparison
- `reports/10_pdf_comparison.md` — PDF extraction and mapping
- `reports/03_static_full.md` — full lexical scan
- `audit/main_decls.txt`, `audit/kernel_verification.jsonl`,
  `audit/pdf_mapping.csv`, `audit/static_full.json`
- `scripts/` — build and checker entrypoints

## Reproduction

The original source, PDFs, build cache and logs are **not** included in this
repository. To reproduce, place the extracted original source at
`source/Resolution` and the pinned dependencies at `source/dependencies`, then:

```bash
cd <repo>
flock -n state/pilot.lock echo FREE

# Audit the 40 Main declarations
bash scripts/module_parallel.sh Desingularization.Main --decl-file audit/main_decls.txt

# Separate semistable theorem
bash scripts/module_parallel.sh \
  Desingularization.SemistableReductionEveryDiscreteValuationRing \
  --decl Desingularization.semistableReductionTheorem

# Bundled kernel replay
bash scripts/check_kernel.sh Desingularization.Main
```

The scripts assume Lean 4.33.1 and the same pinned dependency layout. See
`config/audit.example.toml` and `scripts/README.md`.

## Licensing and redistribution

- The original Lean source and PDFs are **not** included and are **not**
  relicensed by this repository.
- Only the audit reports, small audit summaries and the audit scripts are
  included.
- No license is granted for third-party material. Check the original project's
  terms before redistributing its source or papers.

## Status

This is a **partial audit**. The core chain passes build, axiom and bundled
kernel checks. Full-project, independent-kernel, semantic and page-by-page PDF
verification remain incomplete.
