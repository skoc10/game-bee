"""Poly Haven'dan (CC0) alınan hazır modelleri oyunun ölçüsüne getirip model/hazir/ klasörüne yazar.

Ham dosyalar depoda durmaz; hangileri olduğu docs/kaynaklar.md'de yazar. Yeniden üretmek için:
  blender --background --factory-startup --python blender/hazir.py -- <ham klasör> model/hazir
"""
import bpy, os, sys
from mathutils import Matrix, Vector

ham, cikis = sys.argv[sys.argv.index("--") + 1:][:2]
os.makedirs(cikis, exist_ok=True)

# çıkış adı: (kaynak, ölçek, en çok üçgen, alınacak nesneler ya da None, tabanı yere otursun mu)
TEK = {
    "makine": ("Camera_01", 75, 24000, ["Camera_01"], True),
    "cuce": ("garden_gnome", 43, 24000, None, True),
    "kosteklisaat": ("vintage_pocket_watch", 80, 16000, None, False),
    "teneke": ("can_rusted", 60, 0, None, True),
    "yagdanlik": ("oil_tin", 60, 0, None, True),
    "konserve": ("russian_food_cans_01", 110, 0, ["russian_food_cans_01_can_cond"], True),
    "balikkutusu": ("russian_food_cans_01", 130, 0, ["russian_food_cans_01_can_fish"], True),
    "sulama_kabi": ("watering_can_metal_01", 58, 0, None, True),
    "kaya_1": ("rock_07", 10, 6000, None, True),
    "kaya_2": ("rock_09", 25, 6000, None, True),
    "kaya_3": ("moon_rock_02", 12, 0, None, True),
    "kok": ("single_root", 11, 14000, None, False),
    "cicek_1": ("flower_gazania", 26, 0, ["flower_gazania_h_LOD0"], True),
    "cicek_2": ("flower_gazania", 26, 0, ["flower_gazania_f_LOD0"], True),
    "cicek_3": ("flower_empodium", 36, 0, ["flower_empodium_a_LOD0"], True),
    "cicek_4": ("flower_empodium", 36, 0, ["flower_empodium_c_LOD0"], True),
    "karahindiba": ("dandelion_01", 62, 16000, ["dandelion_01_a_LOD0"], True),
    "ordek": ("rubber_duck_toy", 34, 0, None, True),
    "kasik": ("wooden_spoon", 80, 0, None, True),
    "saksi": ("planter_pot_clay", 25, 0, None, True),
    "ampul": ("lightbulb_01", 50, 0, None, False),
    "tornavida": ("screwdriver", 70, 0, None, False),
    "anahtar": ("combination_wrench", 62, 0, None, False),
    "cekic": ("cross_pein_hammer", 66, 0, None, False),
    "metre": ("measuring_tape_01", 60, 0, None, True),
    "calarsaat": ("alarm_clock_01", 72, 0, None, True),
    "beyzbol": ("baseball_01", 95, 0, None, True),
    "dal": ("dead_quiver_branch_01", 34, 0, None, True),
    "egrelti": ("fern_02", 13, 0, ["fern_02_b"], True),
}
# hareketli parçası olanlar: çıkış adı -> (kaynak, ölçek, {parça: (nesneler, menteşe, en çok üçgen)})
PARCALI = {
    "sandik": ("treasure_chest", 2.35, {
        "govde": (["treasure_chest_bottom", "treasure_chest_handle_left", "treasure_chest_handle_right", "treasure_chest_lock"], (0, 0, 0), 16000),
        "kapak": (["treasure_chest_lid"], (0, .255, .418), 11000)}),
    "pusula": ("seadogs_compass", 15, {
        "govde": (["seadogs_compass"], (0, 0, 0), 0),
        "kapak": (["seadogs_compass_lid"], (0, .044, .016), 0),
        "igne": (["seadogs_compass_needle"], (-.0005, .0005, .0075), 0)}),
}


def ac(kaynak):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ham, kaynak, kaynak + ".gltf"))
    bpy.context.view_layer.update()


def topla(ad, adlar, eklem=None, ucgen=0, olcek=1.0, otur=False):
    """Adı verilen nesneleri tek nesnede birleştirir, seyreltir, ölçekler ve merkezini yerleştirir."""
    secilen = [o for o in bpy.context.scene.objects if o.type == "MESH" and (adlar is None or o.name in adlar)]
    assert secilen, ad
    bpy.ops.object.select_all(action="DESELECT")
    for o in secilen:
        m = o.matrix_world.copy(); o.parent = None; o.matrix_world = Matrix(); o.data = o.data.copy(); o.data.transform(m); o.select_set(True)
    bpy.context.view_layer.objects.active = secilen[0]
    if len(secilen) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = o.data.name = ad
    sayi = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if ucgen and sayi > ucgen:
        d = o.modifiers.new("d", "DECIMATE"); d.ratio = ucgen / sayi; bpy.ops.object.modifier_apply(modifier="d")
    if eklem is None:
        P = [v.co for v in o.data.vertices]; mn = Vector([min(p[i] for p in P) for i in range(3)]); mx = Vector([max(p[i] for p in P) for i in range(3)])
        eklem = (mn + mx) / 2
        if otur: eklem.z = mn.z
    eklem = Vector(eklem)
    o.data.transform(Matrix.Scale(olcek, 4) @ Matrix.Translation(-eklem)); o.location = eklem * olcek if not otur and ad in ("govde", "kapak", "igne") else (0, 0, 0)
    return o


def yaz(ad):
    kalan = [o for o in bpy.context.scene.objects if not o.get("kal")]
    for o in kalan: bpy.data.objects.remove(o)
    bpy.ops.export_scene.gltf(filepath=os.path.join(cikis, ad + ".gltf"), export_format="GLTF_SEPARATE", export_texture_dir="doku", export_yup=True, export_apply=True, export_animations=False)
    print("HAZIR", ad, sum(len(p.vertices) - 2 for o in bpy.context.scene.objects for p in o.data.polygons), "üçgen")


for ad, (kaynak, olcek, ucgen, adlar, otur) in TEK.items():
    ac(kaynak); topla(ad, adlar, None, ucgen, olcek, otur)["kal"] = 1; yaz(ad)
for ad, (kaynak, olcek, parcalar) in PARCALI.items():
    ac(kaynak)
    for p, (adlar, eklem, ucgen) in parcalar.items():
        topla(p, adlar, eklem, ucgen, olcek)["kal"] = 1
    yaz(ad)
