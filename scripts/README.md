# Scripts

These scripts are audit tooling, not a redistributable copy of the original project.
They assume:

- Lean 4.33.1 at `$HOME/.elan/toolchains/leanprover--lean4---v4.33.1`
- original source at `source/Resolution`
- pinned dependencies at `source/dependencies`
- build cache at `workspace/pilot`

Entry points:

- `module_parallel.sh` — plan and build one original module with 6 workers
- `check_kernel.sh` — replay one module with bundled `leanchecker`
- `deepseek_progress2.sh` — print the newest run status
