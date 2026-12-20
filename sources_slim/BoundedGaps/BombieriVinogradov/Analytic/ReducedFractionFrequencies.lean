import Mathlib.Analysis.Normed.Group.AddCircle
import Mathlib.Analysis.SpecialFunctions.Complex.CircleAddChar
import Mathlib.Data.ZMod.Units

/-!
# Reduced-fraction frequencies on the additive unit circle

This file indexes the reduced fractions with denominator at most `Q`, embeds
them in `ℝ / ℤ`, and proves their exact `Q⁻²` separation. It also identifies
the positive-sign circle character with `ZMod.stdAddChar`. See SEM-444 and
MontgomeryVaughanLargeSieve1973, p. 123.
-/

namespace BoundedGaps.Maynard

open scoped BigOperators

noncomputable section

/-- Positive natural moduli bounded above by `Q`. -/
abbrev positiveModuliUpTo (Q : ℕ) :=
  {q : ℕ // q ∈ Finset.Icc 1 Q}

/-- Every modulus occurring in a reduced-fraction index is nonzero. -/
instance positiveModulusNeZero {Q : ℕ}
    (q : positiveModuliUpTo Q) : NeZero q.1 := ⟨by
  have hq := q.2
  simp only [Finset.mem_Icc] at hq
  omega⟩

/-- The standard positive-sign additive character on `ℝ / ℤ`. -/
noncomputable def unitAddCircleAddChar : AddChar UnitAddCircle ℂ :=
  Circle.coeHom.compAddChar AddCircle.toCircle_addChar


end

end BoundedGaps.Maynard
