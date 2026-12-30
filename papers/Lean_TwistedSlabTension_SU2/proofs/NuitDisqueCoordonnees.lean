import NuitDisquePente
set_option autoImplicit false
noncomputable section
namespace Disk.Quat

abbrev Space := (ℝ × ℝ) × ℂ

def direction : Fin 4 → Space :=
  ![((1,0),0),((0,1),0),((0,0),Complex.I),((0,0),1)]

end Disk.Quat
