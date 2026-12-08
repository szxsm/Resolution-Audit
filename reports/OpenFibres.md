# OpenFibres — 2026-12-07T05:51:48.670680+00:00
Lean 4.33.1 direct compilation, 1/38409 original files. 919 dependencies built from pinned source. First attempt lacked NoetherianSpace.olean; incremental build and retry exited 0. Second run reused outputs and imported both declarations, exit 0.
source/Resolution/Desingularization/LogResolution/ExistenceOfResolution/FunctorialResolution/SliceMaximalPoints/OpenFibres.lean SHA256 e0eca9bea7d827939f764fd30f714f1ffd5156e423243bed58881c9a21ee6403
Build: logs/pilot-20261207T053901Z/stdout.log and stderr.log. Axioms: logs/pilot-20261207T055122Z/stdout.log
Recheck from ~/Resolution-Audit: bash scripts/pilot.sh
No independent replay, full Lake build, semantic or PDF verdict. Official distribution comparison separate.
Desingularization.LogResolution.ExistenceOfResolution.FunctorialResolution.SliceMaximalPoints.exists_isOpen_fiber_specializes.{u_1,
    u_2}
  {Y : Type u_1} {V : Type u_2} [TopologicalSpace Y] [TopologicalSpace V] [TopologicalSpace.NoetherianSpace Y]
  [QuasiSober Y] [T0Space V] (a : Y → V) (ha : Continuous a) (ξ : V) (y : Y) (hy : a y = ξ)
  (hmax : ∀ (z : Y), a z = ξ → z ⤳ y → z = y) : ∃ W, IsOpen W ∧ y ∈ W ∧ ∀ z ∈ W, a z = ξ → y ⤳ z
'Desingularization.LogResolution.ExistenceOfResolution.FunctorialResolution.SliceMaximalPoints.exists_isOpen_fiber_specializes' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
Desingularization.LogResolution.ExistenceOfResolution.FunctorialResolution.SliceMaximalPoints.exists_minimal_generalization_mem.{u_1}
  {Y : Type u_1} [TopologicalSpace Y] [QuasiSober Y] [T0Space Y] (C : Set Y) (hC : IsClosed C) (t0 : Y) (ht0 : t0 ∈ C) :
  ∃ t ∈ C, t ⤳ t0 ∧ ∀ z ∈ C, z ⤳ t → z = t
'Desingularization.LogResolution.ExistenceOfResolution.FunctorialResolution.SliceMaximalPoints.exists_minimal_generalization_mem' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
