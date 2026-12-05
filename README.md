# Project YOmeRU (Old Wolf v0.3.2 üzerine inşa edildi)

> [!NOTE]
> **Project YOmeRU (`v0.3.2-pascal`) — Pascal / GTX 10 Series Fork by YOmeRU**  
> Resmi **Old Wolf (`bymsec/victory-rx580` [v0.3.2](https://github.com/bymsec/victory-rx580/releases/tag/v0.3.2))** sürümünü (**Same-Card Frame Gen 2X/3X**, **Smooth Motion**, **Game Speed 125**, **GPU Hang Guard**, **BC7 index düzeltmesi**, **6 GB / 4 GB VRAM profilleri**) GTX 10 (Pascal SM 6.1) optimizasyonlarımızla birleştirir: `W32_FORCE_FOLD`, `CARD_BUFFERS_MIN_KB=64`, `FRAME_VIEW_CACHE`, `TABLE_CONTENT_DEDUP`, `SYNC_FINE`, `RenderScale=0.40`, 9 örnekli FidelityFX CAS `SHARPEN=0.75`, `RELAY=0` / `LATE_WAIT=0` TDR koruması, taşınabilir başlatıcı yolları ve açık dünyadaki kara güneş / gökyüzü ışığı düzeltmesi.  
> **Simo'nun ([@nharzallah](https://x.com/Nharzallah))** **[VIctory](https://github.com/Marvisak/VIctory)** (**VIctory (Marvisak)**) çatalı üzerine kuruludur (`GPL-3.0-or-later`). Resmi sürümler: **[bymsec/victory-rx580/releases](https://github.com/bymsec/victory-rx580/releases)**. Ayrıntılı teknik notlar için **[PASCAL_NOTES.md](PASCAL_NOTES.md)** dosyasına bakın.

**Old Wolf**, Xbox Series sürümü GTA VI'yı (kendi yasal kopyanızla) eski ekran kartlarında, örneğin **AMD Radeon RX 580 8 GB** üzerinde çalıştıran ücretsiz bir Windows başlatıcısıdır. **Oyna**'ya basarsınız, oyun doğru ayarlarla açılır.

Altyapı, Marvisak ve katkıcıların Xbox Series çalışma zamanı olan **Simo'nun [VIctory](https://github.com/Marvisak/VIctory) çatalıdır**.

> [!WARNING]
> **Deneyseldir.** Düşük FPS (yaklaşık 10-18), yavaş ilk dakikalar, eksik dokular ve olası GPU donmaları beklenir. **Oynamadan önce çalışmanızı kaydedin.**

> [!IMPORTANT]
> **Oyun dosyaları pakete dahil değildir ve asla olmayacaktır.** Oyun dosyalarının yasal, kendi kopyanıza sahip olmanız gerekir.

---

## 1. Gerekenler

| | |
|---|---|
| **Oyun dosyaları** | Xbox Series oyun klasörünüzün kendi kopyası. İçinde `game_scarlett_master.exe` bulunmalıdır. |
| **Windows** | Windows 10 veya 11, 64 bit |
| **RAM** | Upstream **32 GB** önerir (oyun 20-23 GB kullanır). Bu çatalda 16 GB RAM + en az 24 GB sayfa dosyası ile test edilmiştir. |
| **Sayfa dosyası** | **Açık ve SSD üzerinde.** Oyun yaklaşık 32 GB commit eder; RAM + sayfa dosyası toplamı en az 40 GB olmalıdır. *Sistem yönetimli* bırakın veya 16-24 GB RAM'de sabit 24 GB veya üzeri ayarlayın. Çok küçük sayfa dosyası oyunu bellek yetersizliği hatasıyla kapatır. |
| **Ekran kartı** | Upstream yalnızca AMD Radeon RX 580 8 GB'ı test etmiştir. Bu çatal NVIDIA GTX 1080 8 GB (Pascal) üzerinde test edilmiştir; diğer DirectX 12 kartlar için söz verilmez. Sürücünüzü güncel tutun. |
| **Disk alanı** | C: sürücüsünde yaklaşık 2 GB boş alan (shader önbelleği + kayıtlar) |
| **.NET 8 Desktop Runtime** | Microsoft'tan ücretsiz, bkz. 2. adım |

---

## 2. Adım adım kurulum

**Adım 1: Old Wolf'u indirin**

**[Releases](https://github.com/bymsec/victory-rx580/releases)** sayfasına gidin, en üstteki en yeni sürümü seçin ve (*Assets* altındaki) `OldWolf-rx580-simo.zip` dosyasını indirin.

**Adım 2: .NET 8 Desktop Runtime'ı kurun** (bir kez)

[dotnet.microsoft.com/download/dotnet/8.0](https://dotnet.microsoft.com/download/dotnet/8.0) adresini açın. **.NET Desktop Runtime** satırında *Windows* altındaki **x64**'e tıklayıp yükleyiciyi çalıştırın. Zaten kuruluysa atlayın; eksikse Old Wolf size söyler.

**Adım 3: Zip'i açın**

Zip dosyasına sağ tıklayıp **Tümünü ayıkla...** seçin ve `C:\Games\OldWolf` gibi normal bir klasör belirleyin.
Zip'in içinden **çalıştırmayın** ve `Program Files` içine koymayın.

**Adım 4: `OldWolf.exe` dosyasını başlatın**

Ayıkladığınız klasördeki `OldWolf.exe` dosyasına çift tıklayın.
- Windows **"Windows bilgisayarınızı korudu"** uyarısı gösterirse **Ek bilgi**'ye, ardından **Yine de çalıştır**'a tıklayın. Başlatıcı imzalı olmadığı için bu uyarı çıkar.
- **Yönetici olarak çalıştırmayın.**

> [!TIP]
> **Pascal / GTX 10 başlatıcısı:** Bu çatalda ayrıca `GTA6_Pascal_Baslat.bat` dosyası bulunur. Çift tıklayınca `rx580\GTA6_Launcher_UI.ps1` arayüzü açılır (GPU profili, FG, çözünürlük, render ölçeği, sync parçası, bellek bekçisi ve shader prewarm seçenekleri). Arayüzdeki **Güncellemeleri Kontrol Et** düğmesi yalnızca resmi sürüm sayfasını tarayıcıda açar, hiçbir dosyayı değiştirmez.

**Adım 5: Oyun klasörünüzü seçin**

**Seç**'e (Gelişmiş görünümde: **Gözat**) tıklayın ve içinde `game_scarlett_master.exe` olan klasörü seçin. **"Oyun dosyaları doğrulandı"** yazısını görmelisiniz. Düğme daha sonra **Değiştir** olur; başka klasör seçmek isterseniz kullanın.

**Adım 6: Hazırla'ya tıklayın** (yalnızca ilk seferde)

Bu işlem oyunun shader'larını bilgisayarınız için çevirir. Uzun sürer (upstream testinde yalnızca 1. adım yaklaşık 6,5 dakika sürdü) ve düşük öncelikle çalışır. İki adım da bitene kadar bekleyin.

**Adım 7: Oyna'ya tıklayın**

Oyun penceresi açılır. İlk açılış sonrakilerden uzun sürer.

> [!NOTE]
> **İlk 10-20 dakika yavaştır** (yaklaşık 3 FPS, saçlar veya nesneler eksik olabilir). Oyun hâlâ grafik pipeline'larını oluşturuyordur. Sonraki açılışlarda düzelir ve düzelmiş kalır.

---

## 3. Oyun içinde: ModMenü

ModMenü oyunla birlikte açılır. **Oynarken** efektleri açıp kapatarak görüntü kalitesi ile FPS arasında denge kurarsınız.

Sayısal tuş takımı olsa da olmasa da çalışır:

| Tuş takımı yok | Sayısal tuş takımı | İşlevi |
|---|---|---|
| **0** (üst sıra) veya **F8** | **Numpad 0** (veya **Insert**) | Menüyü göster / gizle |
| **Yukarı / aşağı ok** | **Numpad 8 / 2** | Yukarı / aşağı git |
| **Sol / sağ ok** | **Numpad 4 / 6** | Değeri değiştir |
| **Enter** | **Numpad 5** | Seç |
| **Tab** (sonraki) veya **Page Up / Page Down** | **Numpad 7 / 9** | Önceki / sonraki sayfa |

**Fare** (oyun fareyi tutmuyorken; F1 veya orta tuş fareyi serbest bırakır): sayfayı değiştirmek için sekmeye tıklayın, ON/OFF'u değiştirmek için üzerine tıklayın, değeri artırmak için sol, azaltmak için sağ tıklayın veya satır üzerinde kaydırın. Menüye yapılan tıklamalar oyuna geçmez.

Menü açıkken bu tuşlar oyuna değil menüye gider (oyunda ok tuşlarını ve Enter'ı yeniden kullanmak için menüyü kapatın).

Menüyü göremiyorsanız oyun penceresine bir kez tıklayın ve başka bir mod menünün açık olmadığından emin olun. Menü, Araçlar sayfasından Türkçeye çevrilebilir.

Pascal çatalında ayrıca **F9** tuşu, tek kare shader/GPU süre dökümünü `%LOCALAPPDATA%\victory\logs\draw_map.txt` dosyasına yazar.

---

## 4. Başlatıcı ayarları

**Temel** görünüm (varsayılan): **Kalite**'yi **Dengeli** (varsayılan) veya **Performans** (daha küçük pencere, daha çok FPS) yapın ve Oyna'ya basın. Çoğu kullanıcı için yeterlidir.

**Gelişmiş** görünümde (üstteki düğme) daha fazla seçenek vardır. Bunlar oyun başlarken uygulanır, oyun çalışırken değil:

| Ayar | Ne yapar |
|---|---|
| **Güneş gölgeleri** | Varsayılan olarak açık. Kapatmak dışarıda biraz daha FPS verebilir ama oyun düz görünür. |
| **Çıkış çözünürlüğü** | Pencere boyutu: 1280x720 (varsayılan), 1664x936, 1920x1080 |
| **Upscaler: Title 2/3 (Varsayılan)** | Oyunun kendi upscaler'ı, 2/3 boyutta. En hızlısı, bunu kullanın. |
| **Upscaler: Title Native (1.0x)** | Tam boyut, daha keskin, daha yavaş |
| **Upscaler: FSR Quality (0.67x)** | AMD FSR. Her zaman 1920x1080'de çalışır (oyunun FSR'ının kabul ettiği tek boyut). RX 580'de çok daha yavaştır. |
| **Bellek bekçisi (watchdog)** | Upstream'de varsayılan olarak açık: RAM bitmeden oyunu kapatır, böylece Windows donmaz. Kapatabilirsiniz (önce uyarı sorulur) ama bu durumda tüm bilgisayar donup sert yeniden başlatma gerektirebilir. Yalnızca 32 GB+ RAM'de ve önemli hiçbir şey açık değilken kullanın. Hazırla her zaman açık tutar. **Pascal başlatıcısında** (`$DisableWatchdog = $true`) sayfa dosyası kaynaklı yanlış kapanmaları önlemek için varsayılan olarak kapalıdır; arayüzden **Bellek Bekçisi: Açık** seçilebilir. |

---

## 5. Sorunlar ve çözümler

| Sorun | Çözüm |
|---|---|
| "Windows bilgisayarınızı korudu" | **Ek bilgi** -> **Yine de çalıştır** |
| .NET isteniyor / açılmıyor | **.NET 8 Desktop Runtime x64**'ü kurun (2. adım) |
| Oyun dosyaları doğrulanmadı | 5. adımda dosyayı **doğrudan** içeren klasörü seçin, üst klasörünü değil |
| Başlangıçta çok düşük FPS, eksik saç | İlk 10-20 dakika için normaldir, 7. adımdaki nota bakın |
| Oyun bir süre sonra kendiliğinden kapanıyor | Old Wolf'un bellek koruması, Windows donmasın diye kapatmıştır (27 GB üzeri kullanım veya 1,5 GB altı boş RAM). Tarayıcıyı ve diğer büyük programları kapatın. Çok RAM'iniz varsa Gelişmiş görünümde bekçiyi kendi sorumluluğunuzda kapatabilirsiniz. |
| Siyah ekran / görüntü donuyor / ekran titriyor ve oyun kapanıyor | GPU takılması (sürücü sıfırlanır). Oyunu yeniden başlatın. Tekrar tekrar olursa bilgisayarı yeniden başlatın. Pascal çatalında `0x887A0005` / `0x887A0006` düzeltmeleri ve `RELAY=0` / `LATE_WAIT=0` koruması uygulanmıştır; `SYNC_CHUNK_LISTS` değerini 16'ya indirmek de yardımcı olabilir. |
| **New Game** hapishane sahnesinde donma | RX 580'de bilinen sorun. Sık kaydedin; mevcut kaydı yüklemek bu sahneyi atlar. |
| FSR ile yüklerken çökme | Upscaler'ı tekrar **Title 2/3 (Varsayılan)** yapın |
| ModMenü görünmüyor | Num Lock açık olsun, oyun penceresine tıklayın, başka mod menüleri kapatın |

**Hâlâ takıldınız mı?** Başlatıcıda **Logs**'a tıklayın, en yeni `run.log` dosyasını alın ve ekran kartınız, RAM'iniz ve olanlarla birlikte bir [issue](https://github.com/bymsec/victory-rx580/issues) açın. Bu bir hobi projesidir: düzeltme sözü verilmez.

---

## 6. Dosyalarınız nerede / kaldırma

Oyun klasörünüze hiçbir şey yazılmaz.

| Ne | Nerede |
|---|---|
| Kayıtlar | `%LOCALAPPDATA%\OldWolf\data-simo` |
| Shader önbelleği | `%LOCALAPPDATA%\OldWolf\cache-simo` |
| Başlatıcı ayarları ve loglar | `%LOCALAPPDATA%\OldWolf` |
| ModMenü ayarları | `%LOCALAPPDATA%\victory-rx580` |
| Pascal başlatıcısı (oyun klasörü yolu) | `%LOCALAPPDATA%\victory-rx580\game_dir.txt` |
| Pascal çatalı önbelleği ve F9 dökümü | `%LOCALAPPDATA%\victory\cache`, `%LOCALAPPDATA%\victory\logs` |

Bunları açmak için **Win + R**'ye basın, `%LOCALAPPDATA%` yazıp Enter'a basın.
**Kaldırma:** Old Wolf klasörünü silin, ardından `%LOCALAPPDATA%\OldWolf` (kayıtlarınız da silinir) ve `%LOCALAPPDATA%\victory-rx580` klasörlerini silin.

---

## Teşekkürler ve atıflar

- **Project YOmeRU (Pascal / GTX 10 Series Fork by YOmeRU)**: Pascal optimizasyonları ve Pascal başlatıcı arayüzü
- **bymsec/victory-rx580**: RX 580 ayarları, ModMenü ve Old Wolf başlatıcısı (upstream)
- **Simo (@nharzallah)**: çalışma zamanı Simo'nun VIctory çatalıdır; ana emek Simo'nundur
- **[VIctory (Marvisak)](https://github.com/Marvisak/VIctory)**: Marvisak ve katkıcıların Xbox Series çalışma zamanı
- **[Biskwit/VIctory-reloaded](https://github.com/Biskwit/VIctory-reloaded)**: submit-thread hızlandırmaları
- **[ToLIManl/VIctory-Hydra](https://github.com/ToLIManl/VIctory-Hydra)**: kalite yaması fikirleri ve adresleri
- Atlama (skip) listelerinin bir kısmı Dathinel/victory-4gb ve vix0e0e/VIctory-LITE projelerinden

## Linux

Old Wolf yalnızca Windows içindir. Linux (Proton) için topluluk rehberi: **[LINUX_GUIDE.md](LINUX_GUIDE.md)** (bizim tarafımızdan test edilmemiştir).

## Geliştiriciler için

Teknik notlar, ölçümler ve tüm `VICTORY_*` anahtarları: **[rx580/NOTES.md](rx580/NOTES.md)**. `cargo build --release -p victory` ile derleyin, `rx580/run_rx580.ps1` ile çalıştırın.

## Lisans

**GPL-3.0-or-later**, bkz. [LICENSE](LICENSE). Yayımlanan her `victory.exe` dosyasının kaynak kodu bu depodadır (her sürüm kendi commit'ini belirtir).
