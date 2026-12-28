# Joune Turkish Dispatch

GTA VI'daki İngilizce polis telsizini **Türkçe** yapan VISE modu. Aranırken merkezi, sahadaki ekipleri ve polis helikopterini Türkçe duyarsın. Aranma seviyesini ve polisin davranışını değiştirmez, yalnızca okur.

![Joune Turkish Dispatch kurulum programı](resimler/kurulum.png)

[English below](#english)

## Özellikler

- 1176 farklı cümle, 5 ayrı ses, telsiz efekti
- Anonslar oyunda olanlara göre seçilir: polis yoldaysa yola çıktığını, seni görünce gördüğünü, izini kaybedince aradığını söyler
- Ateş ettiğin silahı, aracını, hızını, yüzmeni ve bir binaya girip girmediğini dikkate alır
- Merkez, ekipler ve helikopter birbiriyle konuşur. Çağrı adları Amerikan tarzıdır: Adam 12, Lincoln 7, Mary 4, Queen 1, Air 1
- Bir durumun bütün cümleleri bitmeden aynısı tekrar gelmez
- Tek tuşla Türkçe ve orijinal telsiz arasında geçilir

Bütün cümleler: [Telsiz-Cumleleri.txt](Telsiz-Cumleleri.txt)

## Kurulum

**Gereken:** [VISE](https://github.com/letilav0/VISE)

### Otomatik

1. [Releases](../../releases/latest) bölümünden `Joune_Turkish_Dispatch-1.0.0.zip` dosyasını indir ve bir klasöre çıkar.
2. Oyunu kapat ve `Joune_Turkish_Dispatch-Kurulum.exe` dosyasını aç. Portunu kendisi bulur; bulamazsa **Seç** ile portun `.exe` dosyasını göster.
3. VISE yoksa ya da eskiyse program sorar. Onaylarsan son sürümünü indirip kurar.
4. **KUR** düğmesine bas.

Program yönetici izni istemez. İnternete yalnızca VISE sürümüne bakmak ve sen istersen VISE'ı indirmek için bağlanır. İndirdiği VISE'ı kurmadan önce yapımcısının imzasıyla ve SHA-256 özetiyle doğrular. Program imzalı olmadığı için Windows uyarı gösterebilir; istemezsen elle kurabilirsin.

### Elle

`scripts` klasörünü VISE'ın kurulu olduğu klasöre, yani portun `.exe` dosyasının yanına kopyala:

```
scripts/Joune_Telsiz.luau
scripts/Joune_Telsiz/   (2091 ses dosyası)
```

### Portlar

VODKA, Vodka Continued, Larp More Better, Tequila, LarpCity / CNF-Larp, VIctory, Darner, Kelvaroq ve VISE destekli diğer portlar listede. Mod **VODKA** üzerinde oynanarak denendi. Diğer portlarda yalnızca kurulum sahte klasörlerle denendi, oyun denenmedi. Kelvaroq ve Coroq'ta VISE'ı önce portun kendi **Mods** sayfasından ekle.

## Kullanım

| Tuş | İş |
|---|---|
| `Delete` | Türkçe / orijinal telsiz |

Ses düzeyi, tuş ve anons sıklığı `scripts/Joune_Telsiz.luau` dosyasının başındaki `AYAR` bölümünde. Telsiz kısık gelirse `ses` değerini yükselt (en çok 10).

## Kaldırma

Kurulum programında **Kaldır** düğmesine bas ya da `scripts/Joune_Telsiz.luau` dosyasını ve `scripts/Joune_Telsiz` klasörünü sil.

## Bilinenler

- Mod zeminin toprak mı taş mı olduğunu göremez, yola uzaklığına bakar. Havaalanı pisti gibi yoldan uzak düz yerlerde "arazi" diyebilir.
- Yanlış bir anons duyarsan [Issues](../../issues) bölümüne ne dediğini ve o sırada ne yaptığını yaz. `vise.log` dosyasındaki `[Joune_Telsiz]` satırlarını da eklersen sebebini bulmak kolaylaşır.

Sesler ElevenLabs'in hazır sesleriyle yapay zekâ kullanılarak üretildi. Oyunun ses kayıtları kullanılmadı.

## Derleme ve testler

Kurulum programı Windows'un içindeki C# derleyicisiyle derlenir:

```powershell
powershell -ExecutionPolicy Bypass -File kurulum\derle.ps1 -Mod . -Ad "Joune Turkish Dispatch" -Cikti Joune_Turkish_Dispatch-Kurulum.exe
```

Betik oyunsuz, sahte bir VISE ile denenir (Python gerekir):

```powershell
pip install lupa
python testler\test_telsiz.py
```

Hayran yapımıdır. Rockstar Games ile bağlantısı yoktur.

---

## English

A VISE mod for GTA VI that replaces the English police scanner with a **Turkish** one. While you are wanted you hear dispatch, ground units and the police helicopter in Turkish. It does not change your wanted level or how the police behave.

- 1176 different lines, 5 voices, radio effect
- Lines follow what happens in the game: whether the police have arrived, see you or lost you, your weapon, vehicle, speed, swimming, and whether you are inside a building
- `Delete` switches between the Turkish and the original radio

**Install:** download `Joune_Turkish_Dispatch-1.0.0.zip` from [Releases](../../releases/latest), extract it, close the game, open `Joune_Turkish_Dispatch-Kurulum.exe` and click **KUR** (install). The installer is in Turkish and can download [VISE](https://github.com/letilav0/VISE) for you. To install by hand, copy the `scripts` folder next to your port's `.exe`.

Played on VODKA. On other ports only the installation was tested, not the game. The voices were made with ElevenLabs (AI); no recordings from the game are used.

Fan-made. Not affiliated with Rockstar Games.
