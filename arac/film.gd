extends Node
## Bot oynarken belli aralıklarla küçük kareler çekip levhalara dizer: bütün oyun birkaç resimde görülür.
## Çekim yaklaşmıyorken hiçbir şey çizilmez, bu yüzden oyun neredeyse görüntüsüz çalışıyormuş kadar hızlı akar.
##
##   godot --path . --fixed-fps 30 res://arac/bot.tscn -- bas=tepe bit=kralice izle=1 film=cikti/film aralik=2.5 sutun=8 satir=5 en=320

const ISINMA := 12                   ## her çekimden önce çizilen kare sayısı; ışık ve kenarlar otursun

var bot: Bot

var _levha: Image
var _no := 0
var _kare := 0
var _siradaki := 0.5
var _basi := 0.0
var _cekiyor := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var pencere := get_window()
	pencere.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	pencere.content_scale_size = Vector2i(1920, 1080)
	get_viewport().scaling_3d_scale = 0.4


func _process(dt: float) -> void:
	if _cekiyor:
		return
	var kalan := _siradaki - bot.sure
	RenderingServer.render_loop_enabled = kalan < ISINMA * dt / Engine.time_scale
	if kalan <= 0.0:
		_cek()


func _cek() -> void:
	_cekiyor = true
	await RenderingServer.frame_post_draw
	var sutun := int(bot.arg.get("sutun", "8"))
	var satir := int(bot.arg.get("satir", "5"))
	var en := int(bot.arg.get("en", "320"))
	var boy := Vector2i(en, en * 9 / 16)
	if _levha == null:
		_levha = Image.create(boy.x * sutun, boy.y * satir, false, Image.FORMAT_RGB8)
		_basi = bot.sure
	var resim := get_viewport().get_texture().get_image()
	resim.convert(Image.FORMAT_RGB8)
	resim.resize(boy.x, boy.y, Image.INTERPOLATE_LANCZOS)
	_levha.blit_rect(resim, Rect2i(Vector2i.ZERO, boy), Vector2i(_kare % sutun, _kare / sutun) * boy)
	_kare += 1
	_siradaki = bot.sure + float(bot.arg.get("aralik", "2.5"))
	if _kare >= sutun * satir:
		yaz()
	_cekiyor = false


## Yarım da olsa levhayı kaydeder.
func yaz() -> void:
	if _levha == null:
		return
	_no += 1
	_levha.save_png("%s_%02d.png" % [bot.arg.film, _no])
	print("levha %02d  %.0f-%.0f sn  %s %s" % [_no, _basi, bot.sure, Mekan.simdiki.kimlik if Mekan.simdiki else "-", Oyun.hedef().kimlik])
	_levha = null
	_kare = 0
