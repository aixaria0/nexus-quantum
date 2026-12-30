import QLF_Axioms
import QLF_Spectral
import Mathlib.Data.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.Hermitian

namespace QLF

open Matrix

/-- The geometric condition for sitting on the null cone. -/
def is_null_spectral (s : TopoString) : Prop :=
  ∃ c : ℂ,
    toSpectralMode s = c • (1 : Matrix (Fin 2) (Fin 2) ℂ)

/--
The (0,0) entry of the spectral mode equals the positive-phase count.
-/
lemma toSpectralMode_zero_zero (s : TopoString) :
    (toSpectralMode s) 0 0 = (count_pos s : ℂ) := by
  induction s with
  | nil =>
      simp [toSpectralMode, count_pos]
  | cons hd tl ih =>
      simp only [toSpectralMode, List.map_cons, List.sum_cons]
      rw [show (List.map elementMatrix tl).sum = toSpectralMode tl from rfl,
        Matrix.add_apply, ih, count_pos_cons, Int.cast_add]
      cases hd with
      | gauge => simp [elementMatrix, val_pos]
      | phase p =>
          cases p <;>
            simp [elementMatrix, phaseMatrix, val_pos,
              Matrix.cons_val_zero, Matrix.head_cons, Matrix.head_fin_const]

-- The upstream phase counts have type Int, so their nonnegativity is
-- a theorem, not an implicit fact available to arithmetic solvers.
private lemma nullcone_count_pos_nonneg (s : TopoString) : 0 ≤ count_pos s := by
  induction s with
  | nil => simp [count_pos]
  | cons hd tl ih =>
      rw [count_pos_cons]
      cases hd with
      | gauge => simpa [val_pos] using ih
      | phase p => cases p <;> simp [val_pos] <;> omega

private lemma nullcone_count_neg_nonneg (s : TopoString) : 0 ≤ count_neg s := by
  induction s with
  | nil => simp [count_neg]
  | cons hd tl ih =>
      rw [count_neg_cons]
      cases hd with
      | gauge => simpa [val_neg] using ih
      | phase p => cases p <;> simp [val_neg] <;> omega

/--
A pure-phase string with zero positive and negative counts is empty.
-/
lemma pure_zero_count_implies_empty (s : TopoString)
    (h_pure : ∀ e ∈ s, ∃ p, e = TopoElement.phase p)
    (h_pos_zero : count_pos s = 0)
    (h_neg_zero : count_neg s = 0) :
    s = [] := by
  cases s with
  | nil =>
      rfl
  | cons hd tl =>
      obtain ⟨p, rfl⟩ := h_pure hd (List.Mem.head _)
      cases p with
      | pos =>
        have h_nonneg := nullcone_count_pos_nonneg tl
        rw [count_pos_cons, val_pos] at h_pos_zero
        omega
      | neg =>
        have h_nonneg := nullcone_count_neg_nonneg tl
        rw [count_neg_cons, val_neg] at h_neg_zero
        omega

/--
ZFA implies a nontrivial null-spectral state for every
nonempty pure-phase QLF string.
-/
theorem zfa_implies_null_spectral (s : TopoString)
    (h_not_empty : s ≠ [])
    (h_pure : ∀ e ∈ s, ∃ p, e = TopoElement.phase p)
    (h_zfa : achieves_ZFA s) :
    ∃ c : ℂ,
      c ≠ 0 ∧
      toSpectralMode s =
        c • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by

  have h_sym : is_symmetric s :=
    zfa_implies_critical_line s h_zfa

  have h_scalar :=
    spectral_symmetric_eq_scalar_id s h_pure h_sym

  rcases h_scalar with ⟨c, hc_eq⟩

  use c
  constructor

  · intro hc_zero

    have h_eval :
        (toSpectralMode s) 0 0 =
          (c • (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0 := by
      rw [hc_eq]

    rw [toSpectralMode_zero_zero s, hc_zero] at h_eval

    simp only [zero_smul, Matrix.zero_apply] at h_eval

    have h_pos_zero : count_pos s = 0 := by
      exact_mod_cast h_eval

    have h_neg_zero : count_neg s = 0 := by
      unfold is_symmetric at h_sym
      omega

    have h_empty :=
      pure_zero_count_implies_empty
        s h_pure h_pos_zero h_neg_zero

    exact h_not_empty h_empty

  · exact hc_eq

end QLF

#print axioms QLF.zfa_implies_null_spectral
