# Resolution-Audit — Final Report (English)

Date: 2026-12-07T21:40:00+00:00 (UTC)
Project root: `<repo>`
Git baseline: `167ad14442976e3bdbdea4862be9c98bdba2b193`
Original inputs: `<original-inputs>`

## 0. Executive summary

This audit covers the **core theorem chain** of the submitted Lean development, not all 38,409 files.

- 38,409 Lean files, 4,534,001 physical lines, 8 gzip archives.
- Lean 4.33.1; Mathlib `0df444a360eaa60ab8c11dca51a86af692955474`.
- 8 distinct original modules compiled; the `Desingularization.Main` closure contains **36,145** modules.
- **58 declarations** checked with `#print axioms`; all depend only on
  `propext`, `Classical.choice`, `Quot.sound`.
- `disallowed_axioms=[]`; no `sorryAx`, extra axioms, or environment-hacking evidence in the checked targets.
- Bundled `leanchecker` replays 8 core modules successfully.
- Not done: clean full Lake build, independent implementations (lean4lean/Nanoda), mathematical-semantic review,
  page-by-page PDF comparison, and coverage of all 38,409 files.

Therefore:

> **The checked core chain compiles under Lean 4.33.1, the final declarations have no `sorryAx` or extra axioms, and pass bundled kernel replay.**

We do **not** claim:

> **“All 38,409 files pass” or “all mathematical results have been independently verified.”**

## 1. Inputs and environment

- Archives: 8 independent gzip tars, extracted to `source/Resolution`; originals preserved.
- Per-file SHA-256, size and line count: `audit/source_manifest.json`.
- Official identity is not authenticated; local hashes are content fingerprints only.
- Toolchain: `leanprover/lean4:v4.33.1`, commit `819816b2e0a3bf405af45ae5c7af2491d8f5bee6`.
- Mathlib: `0df444a360eaa60ab8c11dca51a86af692955474`; other dependencies pinned by `lake-manifest.json`.
- No Lake user cache was imported; pinned sources were compiled directly into `workspace/pilot`.

## 2. Build results

| Target | Result | Closure | New | Evidence |
|---|---|---:|---:|---|
| OpenFibres | PASS | 920 | 1 | `logs/module-20261207T060234Z/` |
| GradingFromCoaction | PASS | 1,269 | 458 | `logs/module-20261207T060310Z/` |
| Desingularization.Statements | PASS | 8,691 | 7,650 | `logs/modulep-20261207T072319Z/` |
| StableChartsInAllAmbients | PASS | 10,028 | 1,338 | `logs/modulep-20261207T090442Z/` |
| ResolutionOverPerfectFields | PASS | 14,548 | 4,521 | `logs/modulep-20261207T093635Z/` |
| ComponentLogResolutionMixedChar | PASS | 21,328 | 11,436 | `logs/modulep-20261207T113807Z/` |
| Desingularization.Main | PASS | 36,145 | 9,475 | `logs/modulep-20261207T162719Z/` |
| SemistableReductionEveryDiscreteValuationRing | PASS | 36,340 | 196 | `logs/modulep-20261207T203743Z/` |

The first `Main` run was marked FAIL because the audit list incorrectly placed
`semistableReductionTheorem` in `Main`; the theorem lives in
`SemistableReductionEveryDiscreteValuationRing`. The build itself succeeded, and the corrected audits pass.

## 3. Axiom results

`Main`, 40 declarations (`audit/main_decls.txt`, run `modulep-20261207T204442Z`):

```text
checked = 40
disallowed_axioms = []
unique axiom set = [propext, Classical.choice, Quot.sound]
```

Key declarations include `strictLogResolutionTheorem`, `resolutionTheorem`,
`logResolutionOfPairsTheorem`, `principalizationTheorem`, `localUniformizationTheorem`,
the perfect/F-finite/char-zero/number-field/integer/Witt/DVR variants, the semistable-reduction
variants, `functorialResolutionCharZero`, and `functorialPrincipalizationCharZero`.

Other checked targets:

- `existsStableChartAdaptedToAxesInAllAmbients` — standard axioms.
- `resolutionOverPerfectField` — standard axioms.
- `componentLogResolutionMixedChar` — standard axioms.
- `semistableReductionTheorem` — standard axioms.
- `hasPolynomialFamily_of_notAbhyankar` (PF) — standard axioms.
- `localRefinementUpToDim` (LR) — standard axioms.
- OpenFibres (2 declarations) and GradingFromCoaction (10 declarations) — standard axioms.

Total: **58 declarations**, all with the standard three axioms.

## 4. Kernel replay

Tools: bundled `leanchecker` from Lean 4.33.1.

PASS: OpenFibres, `Desingularization.Main` (about 1m26s), `Statements`,
`StableChartsInAllAmbients`, `ResolutionOverPerfectFields`,
`ComponentLogResolutionMixedChar`, `SemistableReductionEveryDiscreteValuationRing`,
`GradingFromCoaction`.

Caveats:

- `leanchecker` uses Lean's own kernel. It is not an independent implementation such as lean4lean or Nanoda.
- The old `leanprover/lean4checker` repository is deprecated and pins Lean 4.29.0-rc8; it is not usable here.
- `--fresh` was tested on OpenFibres only; `Main` was not replayed in full fresh mode.

## 5. Semantics and PDFs

A **preliminary** statement review is in `reports/09_statements.md`. At a high level,
`IsBlowup`, `IsStrictNormalCrossingsAt`, `IsQuasiExcellentRing`, and `HasFFiniteResidueFieldAt`
match the standard notions, and the strict-log-resolution, resolution, and semistable-reduction
statements match the overview PDF.

Expert review is still required for `HasGeometricallyRegularFibers` (the `FG` intermediate-field
quantification), reduced/radical requirements in the snc definition, `IsRegularSemistable`,
finite extensions/integral-closure localization in `SemistableReduction`, hidden hypotheses,
characteristic/dimension restrictions, and regularity vs smoothness.

PDFs copied to `papers/` with local SHA-256:

```text
4e1dd19a2ce5eab286dbed5aaf40ba3220b0e389c10ae1087ed776d5331ed74c  overview.pdf
377fae97fa425d569c4577fd79fbf9fc3bcf8de42dd81bc8489a5128ed3511e2  res-local-uniformization.pdf
136f595e8f1f504c98f36b010a1ed87f1837bc6c75acb9635bd61f034adc8c2c  res-varieties.pdf
771d2ed7694c13b9aa9ffe559155e627d1fd848f6f7329e1835ae1eb378c743c  res-quasi-excellent.pdf
f9bd255938fb63338a6c133aba31beba323e190b8088a56bd208b7e2122b86b9  res-F-finite.pdf
```

PDF text was extracted with Windows Python + `pypdf 7.3.0` (467 pages under `papers/text/`).
The theorem table on page 8 of `overview.pdf` is mapped in `audit/pdf_mapping.csv`; high-level
statements for strict log resolution, resolution and semistable reduction were compared in
`reports/10_pdf_comparison.md`. The four topic PDFs have not been mapped page by page, and exact
semantic equivalence remains expert work, so the PDF check is **PARTIAL**.
A PDF inconsistency would not by itself prove a Lean error.

## 6. Findings

- P0: none in the checked 58 declarations; no `sorryAx`, extra axioms, kernel rejection,
  or environment-hacking evidence.
- P1: unresolved; no expert-level semantic review of definitions/statements.
- P2: PDF comparison not performed.
- P3: tooling issues fixed (Mathlib options, parallel original/dependency path);
  `Batteries/Classes/RatCast.lean` has a `sorry` warning (not imported into the checked targets'
  axiom dependency); coverage is 8/38,409 files.

## 7. Reproduction

```bash
cd <repo>
flock -n state/pilot.lock echo FREE

bash scripts/module_parallel.sh Desingularization.Main --decl-file audit/main_decls.txt

bash scripts/module_parallel.sh \
  Desingularization.SemistableReductionEveryDiscreteValuationRing \
  --decl Desingularization.semistableReductionTheorem

bash scripts/check_kernel.sh Desingularization.Main
```

## 8. Evidence index

`reports/Main.md`, `reports/StableChartsInAllAmbients.md`,
`reports/ResolutionOverPerfectField.md`, `reports/ComponentLogResolutionMixedChar.md`,
`reports/Kernel.md`, `reports/Statements.md`, `audit/main_decls.txt`,
`audit/kernel_verification.jsonl`, `logs/modulep-*/`, `logs/kernel-*/`,
`state/module.json`, `state/kernel.json`, `STATUS.md`, `HANDOFF.md`.

## 9. Final verdict

| Check | Status | Coverage |
|---|---|---|
| Input integrity | PASS (local fingerprints) | 8 archives / 38,409 Lean files |
| Core build | PASS | 8 original modules / 36,145-module closure |
| Transitive axioms | PASS | 58 declarations |
| Bundled kernel replay | PASS | 8 core modules |
| Independent kernel implementation | NOT DONE | lean4lean/Nanoda untested |
| Mathematical semantics | PARTIAL | preliminary review done; expert review required |
| PDF comparison | PARTIAL | 467 pages extracted; main theorem table mapped; expert review pending |
| Full 38,409-file build | NOT DONE | core chain only |

**Overall: the core chain passes build, axiom and bundled-kernel checks; full-project and semantic verification remain incomplete.**
