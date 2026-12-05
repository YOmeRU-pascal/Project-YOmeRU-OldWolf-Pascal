# Project YOmeRU — Pascal (GTX 10 Serisi — SM 6.1) Notları (Old Wolf v0.3.2 üzerine inşa edildi)

**Pascal / GTX 10 Series Fork by:** YOmeRU  
**Upstream:** [bymsec/victory-rx580 v0.3.2](https://github.com/bymsec/victory-rx580/releases/tag/v0.3.2) (Old Wolf — [Releases](https://github.com/bymsec/victory-rx580/releases)), Simo (`@nharzallah`) ve [VIctory (Marvisak)](https://github.com/Marvisak/VIctory)  
**Lisans:** `GPL-3.0-or-later`

---

## `v0.3.2-pascal` Neleri Birleştirir

1. **Upstream `v0.3.2` yenilikleri:**
   - **Same-Card Frame Generation (`2X` / `3X`):** `VICTORY_IGPU_FG=2|3`, `VICTORY_IGPU_FG_DEVICE=same` ve `VICTORY_IGPU_FG_MIN_FPS=0` ile ara kareler ikinci bir iGPU gerekmeden doğrudan GTX 10 GPU üzerinde üretilir (yaklaşık 2 ms akış + warp maliyeti).
   - **Smooth Motion (`smooth=1`) ve Düşük FPS Oyun Hızı (`125`):** Takılma sonrası hızlı sarmayı engeller, düşük FPS'te ağır çekimi önler (eşik yaklaşık 8 FPS'e indirilmiştir).
   - **GPU Hang Guard (`hang_guard.rs` / `VICTORY_HANG_GUARD=1`):** Aygıt kaybı / watchdog sıfırlamasından sonra sorunlu shader hash'lerini `hang_guard.txt` dosyasına yazar.
   - **BC7 Index Düzeltmesi (`VICTORY_BC7_INDEX_FIX=1`), tamponlu pipeline kütüphanesi (`VICTORY_LIBRARY_MAP`) ve `6 GB / 4 GB` VRAM payı yönetimi (`VRAM_MARGIN_MB=300`).**

2. **`v0.2.9.1-pascal`'dan taşınan GTX 10 / Pascal optimizasyonları:**
   - **Hedefli Wave64->32 Katlama (`W32_FORCE_FOLD=02384a60fda6f2d0,22338086ea4c5364`):** Konteyner başına shader önbellek yalıtımı; `CS_DefragHeap_ComputeRelocations` en ağır 40 listesinden `19.5 ms` düşer.
   - **Kart Tamponu Aktarımı (`CARD_BUFFERS_MIN_KB=64`, `CARD_BUFFERS_MB=1024`/`768`/`512`):** `1 MiB` altı küçük tamponları paylaşılan PCIe sistem RAM'inden yerel VRAM'e taşır.
   - **CPU Hazırlık Azaltma (`FRAME_VIEW_CACHE=1`, `TABLE_CONTENT_DEDUP=1`, `SYNC_FINE=1`):** Descriptor/liste kaydı boşta bekleme duraklamalarını azaltır (%65 GPU yükünde ölçülen yaklaşık `29.8 ms` GPU boşluğu).
   - **720p Netlik ve Hız:** `RenderScale=0.40` (seçilebilir `0.35`, `0.45`, `0.50`), `UPSCALER=6` (title upscaler) ve 9 örnekli AMD FidelityFX CAS `SHARPEN=0.75` (Ultra'da `0.85`).
   - **Pascal Güvenliği:** `RELAY=0`, `LATE_WAIT=0`, `ASYNC_SUBMIT=0`, `SYNC_CHUNK_LISTS=32`, `$DisableWatchdog=$true`, `LOW_LATENCY=1` (FG kapalıyken Direct modda etkin), `RECT_GS=1` (`rect_gs_blocked`), `PASCAL_SKIP=1` ve Dünya Probları + 1-LSB IGN dither.

---

## Açık Dünyada Kara Güneş / Işık Sütunu: Kök Neden ve Çözüm

Resmi `v0.3.2`, `52928b81` commit'inde iki tek seferlik ModMenü geçişi getirdi:
1. `sptrace_sprays_on_032`, yazılım **Screen probes: ray trace + ray setup** özelliğini yeniden açarak GTX 1080 temel kare süresini şişirdi (`141–180 ms/kare`).
2. `risky_off_032`, `cloudbake` (`Cloud data + sky light`), `fogvol` ve `rt` (`%0`) özelliklerini kapattı; bu da açık dünyada gökyüzü saçılımı / güneş geçirgenliğinin bayatlamasına ve Güneş çevresinde kara disk / dikey sütun görünmesine yol açtı.

`v0.3.2-pascal`, `modmenu.json` dosyasını `Done` geçiş işaretleriyle ilkler; böylece ModMenü Pascal ön ayarına uyar: `sptrace`/`sprays` KAPALI kalır, `fogvol`/`rt`/`spfilter`/`spinject`/`probes`/`probegather` AÇIK kalır ve `cloudbake` `%4` aralıkla çalışır (düşük maliyetle temiz gökyüzü ve güneş).

---

## GTX 10 Serisi Profilleri (`-GpuTier`)

| Profil | Hedef Kartlar | `CARD_BUFFERS_MB` | `L0_MAX_MB` | `TEXTURE_MAX` | `WINDOW_CAP_MB` | `VRAM_MARGIN_MB` |
|---|---|---|---|---|---|---|
| `GTX1080_8GB` | GTX 1080 / 1070 (8 GB) | `1024` | `1536` (Ultra'da `1024`) | `512` (Ultra'da `256`) | `768` (Ultra'da `512`) | `256` |
| `GTX1060_6GB` | GTX 1060 (6 GB) | `768` | `1024` | `256` | `512` | `300` |
| `GTX1050Ti_4GB` | GTX 1050 Ti (4 GB) | `512` | `768` | `256` | `384` | `300` |
