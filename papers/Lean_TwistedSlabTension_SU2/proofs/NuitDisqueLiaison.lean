import NuitDisquePont

/-!
Insert the radial interpolation in the physical site gauge. A
transition matrix v joins the short directions, r is the centred
ray, and s is the sign from the unwrapped torus.
-/
set_option autoImplicit false
noncomputable section
namespace Disk.Quat
set_option maxHeartbeats 650000

def bond (t : ℝ) (r g v u : U) :=
  g * interpolate t (r * g⁻¹ * v * u * v⁻¹) * v * u⁻¹

lemma bond_one (r g v u : U) (hc : ∀ a, r*a = a*r) : bond 1 r g v u = r * v := by
  rw [bond,interpolate_one]
  calc
    _ = g * r * (g⁻¹ * v * u * v⁻¹ * v * u⁻¹) := by group
    _ = _ := by rw [← hc]; group

lemma bond_zero (r g v u h k s : U) (hs : h*v = s*k) :
    bond 0 r g v u = (h*g⁻¹)⁻¹ * 1 * s * (k*u⁻¹) := by
  rw [bond,interpolate_zero]
  calc
    _ = g * h⁻¹ * (h*v) * u⁻¹ := by group
    _ = _ := by rw [hs]; group

lemma conj_central (h s k u : U) (hs : ∀ a, s*a = a*s) (he : h = s*k) :
    h*u*h⁻¹ = k*u*k⁻¹ := by
  rw [he]
  calc
    _ = s * (k*u*k⁻¹) * s⁻¹ := by group
    _ = _ := by rw [hs]; group

lemma change_background (r g v u h k s a b : U) (hs : h*v = s*k)
    (hc : ∀ z, s*z = z*s) (ha : ∀ z, a*z = z*a) (hb : ∀ z, b*z = z*b)
    (hr : a⁻¹*b = r) :
    h * (r*g⁻¹*v*u*v⁻¹) * h⁻¹ =
      (a * (h*g*h⁻¹))⁻¹ * (b * (k*u*k⁻¹)) := by
  have he (z : U) : r*z = z*r := by
    rw [← hr,mul_assoc,hb z,← mul_assoc]
    have hw : a⁻¹*z = z*a⁻¹ := by
      calc
        _ = a⁻¹*(z*a)*a⁻¹ := by group
        _ = _ := by rw [← ha]; group
    rw [hw,mul_assoc]
  calc
    _ = h*r*g⁻¹*h⁻¹ * ((h*v)*u*(h*v)⁻¹) := by group
    _ = r*h*g⁻¹*h⁻¹ * (k*u*k⁻¹) := by rw [← he,conj_central _ s k _ hc hs]
    _ = r*(h*g⁻¹*h⁻¹) * (k*u*k⁻¹) := by group
    _ = _ := by rw [he,← hr]; group

lemma bond_chart (t : ℝ) (r g v u h k s a b : U) (hs : h*v = s*k)
    (hc : ∀ z, s*z = z*s) (ha : ∀ z, a*z = z*a) (hb : ∀ z, b*z = z*b)
    (hr : a⁻¹*b = r) :
    bond t r g v u = (h*g⁻¹)⁻¹ *
      interpolate t ((a * (h*g*h⁻¹))⁻¹ * (b * (k*u*k⁻¹))) * s * (k*u⁻¹) := by
  rw [← change_background _ _ _ _ _ _ _ _ _ hs hc ha hb hr,interpolate_equivariant]
  unfold bond
  calc
    _ = g*interpolate t (r*g⁻¹*v*u*v⁻¹) * h⁻¹ * (h*v) * u⁻¹ := by group
    _ = _ := by rw [hs]; group

#print axioms bond_chart
end Disk.Quat
