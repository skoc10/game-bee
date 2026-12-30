"""Model betiklerinin ortak yardımcıları. Çalıştırmak için uret.sh dosyasına bak.

Yön kuralı: Blender'da -Y öne, +Z yukarı bakar. Godot'ya geçince ön +Z olur.
Malzemelerin yalnızca adı önemlidir; gerçek görünüşleri Godot'daki malzeme/ klasöründedir.
"""
import bpy, bmesh, math, random
from collections import defaultdict
from mathutils import Vector, Matrix, noise

_malzemeler = {}
_parcalar = {}      # ad -> (üst parça, üst parçaya göre yeri, geometrideki eklem noktası)
_simdiki = [None]


def sifirla():
    _malzemeler.clear(); _parcalar.clear(); _simdiki[0] = None
    bpy.ops.wm.read_factory_settings(use_empty=True)


def malzeme(ad):
    if ad not in _malzemeler:
        _malzemeler[ad] = bpy.data.materials.new(ad)
    return _malzemeler[ad]


# --- matematik -------------------------------------------------------------

def yum(a, b, x):
    """a'dan b'ye yumuşak geçiş (smoothstep)."""
    t = max(0, min(1, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def ara(degerler, t):
    """Değer listesini 0..1 aralığında yumuşak okur."""
    x = t * (len(degerler) - 1); k = min(int(x), len(degerler) - 2); u = x - k; u = u * u * (3 - 2 * u)
    return degerler[k] * (1 - u) + degerler[k + 1] * u


def catmull(noktalar, n):
    """Verilen noktalardan geçen eğriyi n+1 noktaya böler."""
    P = [Vector(p) for p in noktalar]; P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]
    cikti = []; s = len(P) - 3
    for i in range(n + 1):
        t = i / n * s; k = min(int(t), s - 1); u = t - k; a, b, c, d = P[k:k + 4]
        cikti.append(.5 * ((2 * b) + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return cikti


# --- parçalar: eklemlerinden oynayan modeller için -------------------------

def parca(ad, ust=None, yer=(0, 0, 0), eklem=(0, 0, 0)):
    """Bundan sonra üretilen nesneler bu parçaya girer. eklem, parçanın döneceği noktadır."""
    _parcalar[ad] = (ust, Vector(yer), Vector(eklem)); _simdiki[0] = ad


def parca_don(ad):
    """Daha önce açılmış bir parçaya geri döner."""
    _simdiki[0] = ad


def parcalari_kur():
    """Her parçayı tek nesnede birleştirir, merkezini eklemine alır ve üst parçasına bağlar."""
    grup = defaultdict(list)
    for o in list(bpy.context.scene.objects):
        if o.type == "MESH":
            uygula(o); grup[o["parca"]].append(o)
    kurulan = {}
    for ad, (_, yer, eklem) in _parcalar.items():
        if ad in grup:
            o = donustur(birlestir(ad, grup[ad]), Matrix.Translation(-eklem))
        else:
            o = bpy.data.objects.new(ad, None); bpy.context.collection.objects.link(o)
        o.location = yer; kurulan[ad] = o
    for ad, (ust, _, _) in _parcalar.items():
        if ust: kurulan[ad].parent = kurulan[ust]


def bagla(o, eklem, ust=None):
    """Nesnenin merkezini eklem noktasına alır ve istenirse başka bir nesneye bağlar."""
    donustur(o, Matrix.Translation(-Vector(eklem))); o.location = eklem
    if ust:
        bpy.context.view_layer.update(); dunya = o.matrix_world.copy()
        o.parent = ust; o.matrix_world = dunya
    return o


# --- geometri --------------------------------------------------------------

def _kaydet(o, mat):
    if mat: o.data.materials.append(malzeme(mat))
    if _simdiki[0]: o["parca"] = _simdiki[0]
    return o


def nesne(ad, v, f, uv=None, renk=None, mat=None, kaynak=True):
    me = bpy.data.meshes.new(ad); me.from_pydata([tuple(p) for p in v], [], f); me.validate(); me.update()
    if uv:
        k = me.uv_layers.new(name="UVMap")
        for l in me.loops: k.data[l.index].uv = uv[l.vertex_index]
    if renk:
        c = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
        for i, r in enumerate(renk): c.data[i].color = r
        me.color_attributes.active_color = c
    if kaynak:
        b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=2e-5)
        bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new(ad, me); bpy.context.collection.objects.link(o)
    return _kaydet(o, mat)


def boru(ad, merkez, yaricap, seg=24, mat=None, renkf=None, yukari=(0, 0, 1), kapak=True, sekil=None, uvy=(0, 1)):
    """Merkez çizgisi boyunca boru. yaricap: her nokta için sayı ya da (yan, dik) ikilisi.

    yukari, borunun gidiş yönüne paralel olmamalı; dikey borularda (0, 1, 0) ver."""
    n = len(merkez); M = [Vector(p) for p in merkez]
    T = [(M[min(i + 1, n - 1)] - M[max(i - 1, 0)]).normalized() for i in range(n)]
    U = Vector(yukari); U = U - T[0] * U.dot(T[0])
    assert U.length > 1e-3, f"{ad}: yukari yönü boruya paralel"
    U.normalize(); v = []; uv = []; col = []; f = []
    for i in range(n):
        if i: U = (U - T[i] * U.dot(T[i])).normalized()
        yan = T[i].cross(U); r = yaricap[i]; rx, rz = r if isinstance(r, tuple) else (r, r)
        for j in range(seg + 1):
            a = 2 * math.pi * j / seg; q = sekil(i / (n - 1), a) if sekil else 1.0
            v.append(M[i] + yan * math.cos(a) * rx * q + U * math.sin(a) * rz * q)
            uv.append((j / seg, uvy[0] + (uvy[1] - uvy[0]) * i / (n - 1)))
            if renkf: col.append(renkf(i / (n - 1), a, v[-1]))
    for i in range(n - 1):
        for j in range(seg):
            k = i * (seg + 1) + j; f.append((k, k + 1, k + seg + 2, k + seg + 1))
    if kapak:
        for i, ters in ((0, True), (n - 1, False)):
            r = yaricap[i]; r = max(r) if isinstance(r, tuple) else r
            if r > 1e-3:
                c = len(v); v.append(M[i]); uv.append((.5, uvy[0] if ters else uvy[1]))
                if renkf: col.append(renkf(i / (n - 1), 0, M[i]))
                for j in range(seg):
                    k = i * (seg + 1) + j; f.append((c, k + 1, k) if ters else (c, k, k + 1))
    return nesne(ad, v, f, uv, col or None, mat)


def elips(ad, c, r, seg=40, hal=28, mat=None, renkf=None, eksen="Y", don=None):
    """Kutupları verilen eksende olan elipsoit."""
    v = []; uv = []; col = []; f = []; c = Vector(c)
    for i in range(hal + 1):
        b = math.pi * i / hal
        for j in range(seg + 1):
            a = 2 * math.pi * j / seg
            if eksen == "Y": p = Vector((math.cos(a) * math.sin(b), -math.cos(b), math.sin(a) * math.sin(b)))
            else:            p = Vector((math.cos(a) * math.sin(b), math.sin(a) * math.sin(b), math.cos(b)))
            q = Vector((p.x * r[0], p.y * r[1], p.z * r[2]))
            if don: q = don @ q
            v.append(c + q); uv.append((j / seg, i / hal))
            if renkf: col.append(renkf(i / hal, a, p))
    for i in range(hal):
        for j in range(seg):
            k = i * (seg + 1) + j; q = (k, k + 1, k + seg + 2, k + seg + 1)
            f.append(q if eksen == "Y" else q[::-1])
    return nesne(ad, v, f, uv, col or None, mat)


def kes(o, nokta, yon):
    """Nesnenin, düzlemin yön tarafında kalan kısmını siler."""
    b = bmesh.new(); b.from_mesh(o.data)
    bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], plane_co=Vector(nokta), plane_no=Vector(yon), clear_outer=True)
    b.to_mesh(o.data); b.free(); return o


def egri(ad, disari, delikler=(), kalin=.02, pah=.006, mat=None, pahcoz=2):
    """2B çizgiden (x, y) kalınlıklı levha; delikler nokta listeleridir."""
    cu = bpy.data.curves.new(ad, "CURVE"); cu.dimensions = "2D"; cu.fill_mode = "BOTH"
    cu.extrude = kalin / 2; cu.bevel_depth = pah; cu.bevel_resolution = pahcoz
    for pts in [disari, *delikler]:
        s = cu.splines.new("POLY"); s.points.add(len(pts) - 1); s.use_cyclic_u = True
        for i, p in enumerate(pts): s.points[i].co = (p[0], p[1], 0, 1)
    o = bpy.data.objects.new(ad, cu); bpy.context.collection.objects.link(o)
    d = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(d))
    bpy.data.objects.remove(o); o = bpy.data.objects.new(ad, me); bpy.context.collection.objects.link(o)
    me.materials.clear()
    return _kaydet(o, mat)


def kanat(ad, L, W, kok, yon, s, mat="kanat"):
    """Zar kanat. kok: gövdeye bağlandığı nokta, s: +1 sol, -1 sağ."""
    A, B = 34, 14; v = []; uv = []; f = []
    R = Matrix.Rotation(math.radians(yon[0]) * s, 3, "Z") @ Matrix.Rotation(math.radians(-yon[1]) * s, 3, "Y") @ Matrix.Rotation(math.radians(yon[2]), 3, "X")
    for i in range(A + 1):
        u = i / A
        on = .30 * math.sin(min(1, u * 1.05) * math.pi * .5) ** .55 * (1 - max(0, (u - .80) / .20) ** 2.2) ** .5 if u < 1 else 0
        ark = .70 * math.sin(math.pi * min(1, (u + .04)) ** .80) ** .75 if u < .985 else 0
        for j in range(B + 1):
            w = j / B; y = (-on * (1 - w) + ark * w) * W
            v.append(Vector(kok) + R @ Vector((s * u * L, y, .035 * math.sin(math.pi * w) * L * .4 * u + .05 * u * u * L))); uv.append((u, w))
    for i in range(A):
        for j in range(B): k = i * (B + 1) + j; f.append((k, k + 1, k + B + 2, k + B + 1))
    return nesne(ad, v, f, uv, mat=mat, kaynak=False)


def tas(ad, c, r, mat, kirik=.35, bol=3, ez=(1, 1, 1)):
    """Kırık yüzlü taş ya da kömür parçası."""
    b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=bol, radius=1); kay = Vector((random.random() * 50, random.random() * 50, random.random() * 50))
    yuzler = [Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 1))).normalized() for _ in range(13)]
    for v in b.verts:
        d = v.co.normalized(); m = 1.0
        for y in yuzler:  # düzlemlerle kesilmiş gibi köşeli
            q = d.dot(y)
            if q > .55: m = min(m, (.80 + .10 * math.sin(y.x * 9)) / q)
        m *= 1 + kirik * .22 * noise.noise(d * 2.3 + kay); v.co = Vector((d.x * r * m * ez[0], d.y * r * m * ez[1], d.z * r * m * ez[2])) + Vector(c)
    me = bpy.data.meshes.new(ad); b.to_mesh(me); b.free(); o = bpy.data.objects.new(ad, me); bpy.context.collection.objects.link(o)
    yumusat_aci(o, 22); return _kaydet(o, mat)


def altigen(r, cx=0, cy=0, don=0, ters=False):
    return [(cx + r * math.cos(k * math.pi / 3 + don), cy + r * math.sin(k * math.pi / 3 + don)) for k in range(6)][::(-1 if ters else 1)]


def daire(r, n, cx=0, cy=0, ters=False):
    return [(cx + r * math.cos(2 * math.pi * i / n), cy + r * math.sin(2 * math.pi * i / n)) for i in range(n)][::(-1 if ters else 1)]


# --- nesne işlemleri -------------------------------------------------------

def yumusat_aci(o, derece=40):
    """Bu açıdan keskin kenarları keskin bırakır, gerisini yumuşatır."""
    for p in o.data.polygons: p.use_smooth = True
    o.data.set_sharp_from_angle(angle=math.radians(derece)); return o


def kalinlastir(o, kalin, kayma=0.0):
    m = o.modifiers.new("kalin", "SOLIDIFY"); m.thickness = kalin; m.offset = kayma; return o


def uygula(o):
    bpy.context.view_layer.objects.active = o
    for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
    return o


def donustur(o, m):
    o.data.transform(m); o.data.update(); return o


def birlestir(ad, liste):
    for x in bpy.context.selected_objects: x.select_set(False)
    for x in liste: uygula(x); x.select_set(True)
    bpy.context.view_layer.objects.active = liste[0]
    if len(liste) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = ad; o.data.name = ad; o.select_set(False); return o


def disa(yol):
    bpy.ops.export_scene.gltf(filepath=yol, export_format="GLB", export_yup=True, export_apply=True,
        export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True, export_animations=False)
    ucgen = sum(len(p.vertices) - 2 for o in bpy.context.scene.objects if o.type == "MESH" for p in o.data.polygons)
    print(f"MODEL {yol.split('/')[-1]}: {len(bpy.context.scene.objects)} parça, {ucgen} üçgen")
