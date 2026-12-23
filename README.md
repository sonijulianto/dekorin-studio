# dekorin-studio

Aplikasi mobile Flutter (**iOS & Android**) untuk membuat **seamless Instagram carousel**, kolase foto, dan scrapbook multi-slide ala SCRL.

## Fitur Utama
- **Home & Explore Templates** dengan filter kategori (*Recap*, *Scrapbook*, *Travel*, *Editorial*, *Dark*) dan tab **Draft Saya**
- **UI Dark Studio Floating Ala SCRL** — palet matte-black, floating glass top pills & bottom dock
- **Seamless Multi-Slide Canvas** — rasio `4:5`, `1:1`, `9:16`, 1–10 slide, pan & pinch-to-zoom halus
- **11 Template Siap Pakai** (termasuk *2026 Recap Polaroid*, *Photo Dump*, *Travel Journal*, *Lookbook*, *Dark Cinema Gallery*) lengkap dengan contoh foto bawaan
- **Photo Layers & Polaroid Frames** — import dari galeri, drag/pinch/rotate bebas lintas batas slide, filter warna analog (*Asli*, *Warm*, *Film*, *B&W*, *Moody*), *corner radius*, & *opacity*
- **Text Layers & 6 Custom Font Aesthetic** (`google_fonts`): *DM Sans*, *Playfair Display*, *Caveat*, *Homemade Apple*, *Bebas Neue*, *Space Mono*
- **Stiker & Washi Tape Vektor** — 10 elemen scrapbook tajam untuk export HD
- **Undo / Redo**, **Magnetic Snap Guides**, & **Lock / Hide Layer**
- **Preview Swipe Instagram** sebelum export
- **Auto-Save Drafts** lokal (`path_provider`) & **Export Auto-Slice HD** (`1080px` PNG ke galeri via `gal`)

## Menjalankan Project
```bash
flutter pub get
flutter run
```

## Pengujian
```bash
flutter analyze
flutter test
```
