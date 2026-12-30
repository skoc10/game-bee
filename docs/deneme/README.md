# Plan denemeleri

Bunlar oyunun kodu değil. [Oyun planındaki](../oyun-plani.md) görüntünün, hız ölçümünün ve sayıların nereden geldiğini gösterir. Godot 4.7 ve Blender 5.3 ile çalıştırıldı. Komutlar deponun ana klasöründen başlar.

Görüntü denemesi artık oyunun kendisidir; kaynağı `blender/`, `golgelendirici/` ve `malzeme/` klasörlerinde.

**Pusula denemesi** (`pusula/`): Türkçe harfleri ve yazım hatalarını sınar.

```bash
godot --headless --path docs/deneme/pusula -s pusula.gd
```

**Denge hesabı** (`denge.py`): plandaki seviye, para ve boss sayılarını hesaplar.

```bash
python3 docs/deneme/denge.py
```
