shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
stencil_mode read, write, compare_not_equal, 3;
// Bal duvarın arkasında dolaşan gölge: duvarın yüzüne bir kez koyu leke vurur (üst üste binen parçalar koyulaşmaz).
uniform vec3 renk : source_color = vec3(0.40, 0.42, 0.50);
void fragment(){ ALBEDO = renk; }
