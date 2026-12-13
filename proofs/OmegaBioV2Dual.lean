/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  Mechanically emitted from canonical .espec by evidentia_frontend.
  0 sorry, 0 native_decide, zero Mathlib.
-/

namespace OmegaBioV2Dual

def logicGatedAction (drugPresent : Bool) (tumorMarker : Bool) : Bool := (drugPresent && tumorMarker)
def smallMolExposure (drugPresent : Bool) (tumorMarker : Bool) : Bool := (drugPresent && (tumorMarker || (!tumorMarker)))
def netHillFlux (growth : Int) (leak : Int) (kill : Int) : Int := ((growth + leak) - kill)

theorem and_gate_spares_healthy (drugPresent : Bool) : ((logicGatedAction drugPresent false) = false) := by cases drugPresent <;> rfl
theorem small_mol_exposes_healthy : ((smallMolExposure true false) = true) := rfl
theorem empirical_selectivity_margin (cohLfc : Int) (refLfc : Int) (margin : Int) (h1 : ((refLfc - cohLfc) >= margin)) (h2 : (margin >= 2)) : (refLfc >= cohLfc) := by let _ := h1; let _ := h2; omega
theorem neg_pan_essential_sparing (refKillPct : Int) (h1 : (refKillPct >= 7500)) (h2 : (refKillPct < 7500)) : False := by let _ := h1; let _ := h2; omega
theorem open_world_bypass_incomplete (wTot : Int) (wMod : Int) (wRem : Int) (h1 : (wMod >= 0)) (h2 : (wRem >= 1)) (h3 : ((wMod + wRem) <= wTot)) : (wMod < wTot) := by let _ := h1; let _ := h2; let _ := h3; omega
theorem open_world_module_reduces_res (wTot : Int) (wMod : Int) (wNew : Int) (h1 : (wNew >= 1)) : (((wTot - wMod) - wNew) < (wTot - wMod)) := by let _ := h1; omega
theorem neg_closed_world_refuted (wRem : Int) (h1 : (wRem >= 1)) (h2 : (wRem <= 0)) : False := by let _ := h1; let _ := h2; omega
theorem hill_flux_contraction_margin (fluxLo : Int) (fluxHi : Int) (killLo : Int) (killHi : Int) (g : Int) (h1 : (fluxLo <= fluxHi)) (h2 : (killLo <= killHi)) (h3 : (g <= (fluxHi - killLo))) (h4 : ((fluxHi - killLo) <= (-1))) : (g < 0) := by let _ := h1; let _ := h2; let _ := h3; let _ := h4; omega
theorem hill_leak_flux_margin (growth : Int) (leak : Int) (kill : Int) (h1 : ((growth + leak) < kill)) : ((netHillFlux growth leak kill) < 0) := by let _ := h1; dsimp [netHillFlux]; omega
theorem interval_crossing_inconclusive (netLo : Int) (netHi : Int) (h1 : (netLo <= 0)) (h2 : (0 <= netHi)) : ((netLo <= 0) /\ (0 <= netHi)) := ⟨h1, h2⟩
theorem neg_interval_cross_refutes (netLo : Int) (netHi : Int) (h1 : (netLo <= 0)) (h2 : (netHi >= 0)) (h3 : ((netLo + netHi) <= (-1))) (h4 : (netHi <= (-1))) : False := by let _ := h1; let _ := h2; let _ := h3; let _ := h4; omega
theorem adaptive_bounded_mutation (gHi : Int) (muHi : Int) (kLo : Int) (margin : Int) (h1 : (muHi >= 0)) (h2 : (margin >= 1)) (h3 : (kLo >= ((gHi + muHi) + margin))) : (((gHi + muHi) - kLo) <= (-1)) := by let _ := h1; let _ := h2; let _ := h3; omega
theorem neg_unbounded_mutation_esc (gHi : Int) (muHi : Int) (kLo : Int) (h1 : (muHi >= ((kLo - gHi) + 1))) : (((gHi + muHi) - kLo) > 0) := by let _ := h1; omega
theorem hypoxic_pk_antagonism_floor (cVasc : Int) (decay : Int) (antag : Int) (cMin : Int) (h1 : (decay >= 0)) (h2 : (antag >= 0)) (h3 : (((cVasc - decay) - antag) >= (cMin + 2))) : (((cVasc - decay) - antag) >= cMin) := by let _ := h1; let _ := h2; let _ := h3; omega
theorem neg_hypoxic_underdose_refuted (cHypox : Int) (cMin : Int) (h1 : (cHypox < cMin)) (h2 : (cHypox >= cMin)) : False := by let _ := h1; let _ := h2; omega

end OmegaBioV2Dual

#print axioms OmegaBioV2Dual.and_gate_spares_healthy
#print axioms OmegaBioV2Dual.small_mol_exposes_healthy
#print axioms OmegaBioV2Dual.empirical_selectivity_margin
#print axioms OmegaBioV2Dual.neg_pan_essential_sparing
#print axioms OmegaBioV2Dual.open_world_bypass_incomplete
#print axioms OmegaBioV2Dual.open_world_module_reduces_res
#print axioms OmegaBioV2Dual.neg_closed_world_refuted
#print axioms OmegaBioV2Dual.hill_flux_contraction_margin
#print axioms OmegaBioV2Dual.hill_leak_flux_margin
#print axioms OmegaBioV2Dual.interval_crossing_inconclusive
#print axioms OmegaBioV2Dual.neg_interval_cross_refutes
#print axioms OmegaBioV2Dual.adaptive_bounded_mutation
#print axioms OmegaBioV2Dual.neg_unbounded_mutation_esc
#print axioms OmegaBioV2Dual.hypoxic_pk_antagonism_floor
#print axioms OmegaBioV2Dual.neg_hypoxic_underdose_refuted
