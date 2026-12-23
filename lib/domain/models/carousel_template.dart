import 'package:flutter/painting.dart';

import 'canvas_aspect_ratio.dart';
import 'canvas_layer.dart';

/// Curated starter carousel template with preset slides, background, and text layers.
class CarouselTemplate {
  const CarouselTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.aspectRatio,
    required this.slideCount,
    required this.backgroundColorValue,
    required this.accentColorValue,
    required this.layers,
  });

  final String id;
  final String name;
  final String description;
  final CanvasAspectRatio aspectRatio;
  final int slideCount;
  final int backgroundColorValue;
  final int accentColorValue;
  final List<CanvasLayer> layers;

  /// Human-friendly category tag used by Home Explore filters.
  String get category {
    return switch (id) {
      'recap-2026' || 'birthday-scrapbook' => 'Recap',
      'photo-dump-aesthetic' || 'coffee-diary' || 'warm-scrapbook' => 'Scrapbook',
      'travel-journal' || 'ocean-story' => 'Travel',
      'lookbook-katalog' || 'minimal-editorial' => 'Editorial',
      'dark-cinema-gallery' || 'bold-dark-promo' => 'Dark',
      _ => 'Scrapbook',
    };
  }

  int get photoCount => layers.where((l) => l.isPhoto).length;

  static final List<CarouselTemplate> presets = [
    CarouselTemplate(
      id: 'recap-2026',
      name: '2026 Recap Polaroid',
      description: '5 slide · 19 slot foto scrapbook',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 5,
      backgroundColorValue: 0xFFF3F2EE,
      accentColorValue: 0xFF4A4A4F,
      layers: [
        // --- Slide 1 ---
        _polaroidSlot('rc-p1', x: 82, y: 158, w: 122, h: 148, rot: -0.03),
        _polaroidSlot('rc-p2', x: 244, y: 126, w: 132, h: 170, rot: 0.045),
        _polaroidSlot('rc-p3', x: 118, y: 314, w: 186, h: 126, rot: -0.02),
        // Crosses Slide 1 -> Slide 2
        _polaroidSlot('rc-p4', x: 312, y: 320, w: 122, h: 148, rot: 0.055),
        _caption(
          'rc-t1',
          label: 'Judul 2026',
          text: '2026 recap',
          x: 96,
          y: 52,
          w: 160,
          h: 44,
          size: 26,
          align: TextAlign.left,
        ),
        _caption(
          'rc-t2',
          label: 'Caption 1',
          text: 'adventures with my favorite people',
          x: 248,
          y: 230,
          w: 168,
          h: 34,
          size: 10.5,
          align: TextAlign.center,
        ),
        _caption(
          'rc-t3',
          label: 'Caption 2',
          text: 'the night we all laughed',
          x: 112,
          y: 396,
          w: 170,
          h: 30,
          size: 10.5,
          align: TextAlign.center,
        ),

        // --- Slide 2 ---
        _polaroidSlot('rc-p5', x: 432, y: 128, w: 126, h: 164, rot: -0.04),
        _polaroidSlot('rc-p6', x: 564, y: 148, w: 166, h: 120, rot: 0.02),
        _polaroidSlot('rc-p7', x: 444, y: 318, w: 114, h: 134, rot: -0.035),
        _polaroidSlot('rc-p8', x: 558, y: 306, w: 108, h: 108, rot: 0.03),
        // Crosses Slide 2 -> Slide 3
        _polaroidSlot('rc-p9', x: 702, y: 302, w: 162, h: 118, rot: -0.025),
        _caption(
          'rc-t4',
          label: 'Caption 3',
          text: 'good vibes & tiny moments',
          x: 560,
          y: 232,
          w: 168,
          h: 30,
          size: 10.5,
          align: TextAlign.center,
        ),

        // --- Slide 3 ---
        _polaroidSlot('rc-p10', x: 752, y: 138, w: 120, h: 152, rot: 0.02),
        _polaroidSlot('rc-p11', x: 912, y: 126, w: 158, h: 112, rot: -0.035),
        _polaroidSlot('rc-p12', x: 890, y: 310, w: 122, h: 148, rot: 0.04),
        _caption(
          'rc-t5',
          label: 'Caption 4',
          text: 'best days',
          x: 752,
          y: 44,
          w: 120,
          h: 30,
          size: 14,
          align: TextAlign.left,
        ),
        _caption(
          'rc-t6',
          label: 'Caption 5',
          text: 'summer memories',
          x: 904,
          y: 210,
          w: 140,
          h: 28,
          size: 10.5,
          align: TextAlign.center,
        ),

        // --- Slide 4 ---
        // Slightly crosses Slide 3 -> Slide 4
        _polaroidSlot('rc-p13', x: 1080, y: 128, w: 156, h: 114, rot: -0.03),
        _polaroidSlot('rc-p14', x: 1260, y: 164, w: 126, h: 162, rot: 0.045),
        _polaroidSlot('rc-p15', x: 1094, y: 304, w: 126, h: 152, rot: -0.02),
        // Crosses Slide 4 -> Slide 5
        _polaroidSlot('rc-p16', x: 1296, y: 326, w: 144, h: 112, rot: 0.03),
        _caption(
          'rc-t7',
          label: 'Caption 6',
          text: "here's to next year",
          x: 1086,
          y: 46,
          w: 160,
          h: 30,
          size: 13.5,
          align: TextAlign.left,
        ),

        // --- Slide 5 ---
        _polaroidSlot('rc-p17', x: 1438, y: 132, w: 128, h: 162, rot: -0.04),
        _polaroidSlot('rc-p18', x: 1586, y: 160, w: 120, h: 124, rot: 0.035),
        _polaroidSlot('rc-p19', x: 1524, y: 316, w: 184, h: 122, rot: -0.02),
        _caption(
          'rc-t8',
          label: 'Caption 7',
          text: 'grateful for every moment',
          x: 1524,
          y: 240,
          w: 180,
          h: 28,
          size: 10.5,
          align: TextAlign.center,
        ),
        _caption(
          'rc-t9',
          label: 'Penutup',
          text: 'see you in 2027 ✨',
          x: 1546,
          y: 396,
          w: 160,
          h: 30,
          size: 13.5,
          align: TextAlign.center,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'photo-dump-aesthetic',
      name: 'Photo Dump Aesthetic',
      description: '5 slide · 14 foto santai',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 5,
      backgroundColorValue: 0xFFF5F1EB,
      accentColorValue: 0xFF7D6B5D,
      layers: [
        // Slide 1
        _caption(
          'pd-t1',
          label: 'Judul Dump',
          text: 'lately.',
          x: 92,
          y: 62,
          w: 140,
          h: 48,
          size: 32,
          color: 0xFF3A322C,
          align: TextAlign.left,
        ),
        _polaroidSlot('pd-p1', x: 112, y: 205, w: 156, h: 204, rot: -0.02),
        // Crosses 1 -> 2
        _polaroidSlot('pd-p2', x: 298, y: 185, w: 146, h: 176, rot: 0.03),
        _polaroidSlot('pd-p3', x: 210, y: 344, w: 120, h: 110, rot: -0.04),
        // Slide 2
        _polaroidSlot('pd-p4', x: 488, y: 138, w: 156, h: 156, rot: -0.025),
        _polaroidSlot('pd-p5', x: 526, y: 318, w: 188, h: 136, rot: 0.02),
        _caption(
          'pd-t2',
          label: 'Catatan',
          text: 'a quiet collection of happy days',
          x: 470,
          y: 230,
          w: 180,
          h: 28,
          size: 10.5,
          color: 0xFF7D6B5D,
        ),
        // Slide 3 (spans 2 -> 3 slightly)
        _polaroidSlot('pd-p6', x: 696, y: 176, w: 138, h: 180, rot: 0.035),
        _polaroidSlot('pd-p7', x: 874, y: 146, w: 162, h: 126, rot: -0.02),
        _polaroidSlot('pd-p8', x: 866, y: 308, w: 144, h: 154, rot: 0.025),
        // Slide 4
        _polaroidSlot('pd-p9', x: 1084, y: 166, w: 170, h: 204, rot: -0.03),
        _polaroidSlot('pd-p10', x: 1252, y: 136, w: 128, h: 132, rot: 0.04),
        // Crosses 4 -> 5
        _polaroidSlot('pd-p11', x: 1330, y: 318, w: 178, h: 134, rot: -0.02),
        // Slide 5
        _polaroidSlot('pd-p12', x: 1492, y: 144, w: 146, h: 168, rot: 0.03),
        _polaroidSlot('pd-p13', x: 1602, y: 266, w: 112, h: 128, rot: -0.045),
        _polaroidSlot('pd-p14', x: 1490, y: 338, w: 126, h: 110, rot: 0.015),
        _caption(
          'pd-t3',
          label: 'Outro',
          text: 'more to come ♡',
          x: 1510,
          y: 44,
          w: 160,
          h: 30,
          size: 13,
          color: 0xFF7D6B5D,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'travel-journal',
      name: 'Travel Journal',
      description: '5 slide · 11 foto liburan',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 5,
      backgroundColorValue: 0xFFEDE6DB,
      accentColorValue: 0xFF3F5447,
      layers: [
        // Wide hero photo crossing Slide 1 -> Slide 2
        _photoSlot('tr-p1', x: 330, y: 210, w: 340, h: 256, hasFrame: true),
        _caption(
          'tr-t1',
          label: 'Cover Title',
          text: 'ESCAPE\nTO PARADISE',
          x: 140,
          y: 52,
          w: 220,
          h: 64,
          size: 24,
          color: 0xFF2F3E35,
          bold: true,
          italic: false,
          align: TextAlign.left,
        ),
        _caption(
          'tr-t2',
          label: 'Subjudul',
          text: 'vol. 01 · island journal',
          x: 120,
          y: 378,
          w: 180,
          h: 28,
          size: 11.5,
          color: 0xFF5A655D,
          align: TextAlign.left,
        ),
        // Slide 2 right
        _polaroidSlot('tr-p2', x: 586, y: 122, w: 128, h: 156, rot: 0.04),
        _polaroidSlot('tr-p3', x: 590, y: 312, w: 132, h: 132, rot: -0.03),
        // Slide 3
        _polaroidSlot('tr-p4', x: 786, y: 170, w: 162, h: 210, rot: -0.02),
        _polaroidSlot('tr-p5', x: 924, y: 294, w: 138, h: 154, rot: 0.035),
        _caption(
          'tr-t3',
          label: 'Quote',
          text: 'chasing sunsets & ocean breeze',
          x: 882,
          y: 80,
          w: 180,
          h: 40,
          size: 13,
          color: 0xFF3F5447,
        ),
        // Slide 4 (panoramic crossing 3 -> 4)
        _photoSlot('tr-p6', x: 1126, y: 146, w: 220, h: 152, hasFrame: true),
        _polaroidSlot('tr-p7', x: 1094, y: 316, w: 128, h: 142, rot: -0.03),
        _polaroidSlot('tr-p8', x: 1262, y: 314, w: 138, h: 142, rot: 0.025),
        // Slide 5
        _polaroidSlot('tr-p9', x: 1438, y: 138, w: 142, h: 170, rot: -0.025),
        _polaroidSlot('tr-p10', x: 1594, y: 166, w: 124, h: 156, rot: 0.04),
        _photoSlot('tr-p11', x: 1516, y: 332, w: 236, h: 118, hasFrame: true),
        _caption(
          'tr-t4',
          label: 'Ending',
          text: 'until the next adventure ✈',
          x: 1516,
          y: 44,
          w: 220,
          h: 28,
          size: 12,
          color: 0xFF3F5447,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'lookbook-katalog',
      name: 'Lookbook & Katalog',
      description: '4 slide · 8 foto bersih editorial',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 4,
      backgroundColorValue: 0xFFFAFAFA,
      accentColorValue: 0xFF18181B,
      layers: [
        // Slide 1: Full editorial cover
        _photoSlot('lb-p1', x: 168, y: 198, w: 268, h: 296, hasFrame: false),
        _caption(
          'lb-t1',
          label: 'Koleksi',
          text: 'NEW COLLECTION',
          x: 168,
          y: 374,
          w: 268,
          h: 34,
          size: 18,
          color: 0xFF18181B,
          bold: true,
          italic: false,
        ),
        // Slide 2: Split grid crossing 1 -> 2
        _photoSlot('lb-p2', x: 432, y: 134, w: 160, h: 198, hasFrame: false),
        _photoSlot('lb-p3', x: 604, y: 268, w: 160, h: 212, hasFrame: false),
        _caption(
          'lb-t2',
          label: 'Item 01',
          text: '01 / Essential Fit\nTimeless silhouette.',
          x: 604,
          y: 96,
          w: 146,
          h: 52,
          size: 12,
          color: 0xFF3F3F46,
          italic: false,
          align: TextAlign.left,
        ),
        // Slide 3: Wide product spread
        _photoSlot('lb-p4', x: 840, y: 166, w: 276, h: 204, hasFrame: false),
        _photoSlot('lb-p5', x: 770, y: 344, w: 130, h: 108, hasFrame: false),
        _photoSlot('lb-p6', x: 912, y: 344, w: 130, h: 108, hasFrame: false),
        // Slide 4: Closing pair
        _photoSlot('lb-p7', x: 1110, y: 168, w: 156, h: 214, hasFrame: false),
        _photoSlot('lb-p8', x: 1254, y: 264, w: 136, h: 184, hasFrame: false),
        _caption(
          'lb-t3',
          label: 'CTA',
          text: 'SHOP NOW →',
          x: 1126,
          y: 356,
          w: 160,
          h: 36,
          size: 15,
          color: 0xFF18181B,
          bold: true,
          italic: false,
          align: TextAlign.left,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'dark-cinema-gallery',
      name: 'Dark Cinema Gallery',
      description: '4 slide · 9 foto galeri elegan',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 4,
      backgroundColorValue: 0xFF121214,
      accentColorValue: 0xFFE6B87D,
      layers: [
        // Slide 1
        _caption(
          'dc-t1',
          label: 'Judul',
          text: 'AFTER HOURS',
          x: 168,
          y: 54,
          w: 240,
          h: 38,
          size: 22,
          color: 0xFFE6B87D,
          bold: true,
          italic: false,
        ),
        _polaroidSlot(
          'dc-p1',
          x: 168,
          y: 226,
          w: 224,
          h: 268,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 6,
        ),
        // Slide 2
        _polaroidSlot(
          'dc-p2',
          x: 438,
          y: 146,
          w: 154,
          h: 196,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 5,
        ),
        // Crosses 2 -> 3
        _polaroidSlot(
          'dc-p3',
          x: 642,
          y: 242,
          w: 212,
          h: 162,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 6,
        ),
        _polaroidSlot(
          'dc-p4',
          x: 468,
          y: 344,
          w: 186,
          h: 112,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 5,
        ),
        // Slide 3
        _polaroidSlot(
          'dc-p5',
          x: 840,
          y: 118,
          w: 218,
          h: 142,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 5,
        ),
        _polaroidSlot(
          'dc-p6',
          x: 868,
          y: 322,
          w: 156,
          h: 158,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 5,
        ),
        // Slide 4
        _polaroidSlot(
          'dc-p7',
          x: 1110,
          y: 152,
          w: 164,
          h: 204,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 6,
        ),
        _polaroidSlot(
          'dc-p8',
          x: 1258,
          y: 188,
          w: 120,
          h: 148,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 5,
        ),
        _polaroidSlot(
          'dc-p9',
          x: 1188,
          y: 344,
          w: 224,
          h: 114,
          rot: 0.0,
          frameColor: 0xFF23242A,
          framePad: 5,
        ),
        _caption(
          'dc-t2',
          label: 'Subtitle',
          text: 'shot on phone · night series',
          x: 1176,
          y: 44,
          w: 220,
          h: 26,
          size: 11,
          color: 0xFF9A9CA6,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'birthday-scrapbook',
      name: 'Birthday & Love',
      description: '4 slide · 10 polaroid manis',
      aspectRatio: CanvasAspectRatio.square1x1,
      slideCount: 4,
      backgroundColorValue: 0xFFF6ECEE,
      accentColorValue: 0xFF9E5A68,
      layers: [
        // Slide 1
        _caption(
          'bd-t1',
          label: 'Judul',
          text: 'Happy\nMoments ♡',
          x: 132,
          y: 86,
          w: 220,
          h: 82,
          size: 32,
          color: 0xFF7A3F4D,
          align: TextAlign.left,
        ),
        _polaroidSlot('bd-p1', x: 140, y: 274, w: 184, h: 204, rot: -0.04),
        // Crosses 1 -> 2
        _polaroidSlot('bd-p2', x: 378, y: 186, w: 180, h: 196, rot: 0.05),
        // Slide 2
        _polaroidSlot('bd-p3', x: 604, y: 142, w: 162, h: 182, rot: -0.03),
        _polaroidSlot('bd-p4', x: 590, y: 322, w: 196, h: 136, rot: 0.025),
        _caption(
          'bd-t2',
          label: 'Catatan',
          text: 'celebrating you today',
          x: 740,
          y: 356,
          w: 180,
          h: 30,
          size: 12.5,
          color: 0xFF9E5A68,
        ),
        // Slide 3
        _polaroidSlot('bd-p5', x: 958, y: 148, w: 172, h: 196, rot: 0.03),
        _polaroidSlot('bd-p6', x: 1122, y: 268, w: 178, h: 186, rot: -0.04),
        _polaroidSlot('bd-p7', x: 944, y: 322, w: 132, h: 134, rot: 0.045),
        // Slide 4
        _polaroidSlot('bd-p8', x: 1396, y: 138, w: 168, h: 176, rot: -0.03),
        _polaroidSlot('bd-p9', x: 1564, y: 176, w: 154, h: 194, rot: 0.035),
        _polaroidSlot('bd-p10', x: 1456, y: 324, w: 204, h: 136, rot: -0.015),
        _caption(
          'bd-t3',
          label: 'Penutup',
          text: 'always grateful for us',
          x: 1564,
          y: 52,
          w: 180,
          h: 28,
          size: 12,
          color: 0xFF9E5A68,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'coffee-diary',
      name: 'Cafe & Coffee Diary',
      description: '3 slide · 7 foto hangat',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 3,
      backgroundColorValue: 0xFFEAE3D9,
      accentColorValue: 0xFF5A4032,
      layers: [
        // Slide 1
        _caption(
          'cf-t1',
          label: 'Header',
          text: 'COFFEE\nNOTES',
          x: 108,
          y: 66,
          w: 160,
          h: 72,
          size: 28,
          color: 0xFF4A3327,
          bold: true,
          italic: false,
          align: TextAlign.left,
        ),
        _polaroidSlot('cf-p1', x: 178, y: 266, w: 220, h: 244, rot: -0.025),
        // Crosses 1 -> 2
        _polaroidSlot('cf-p2', x: 356, y: 126, w: 148, h: 164, rot: 0.04),
        // Slide 2
        _polaroidSlot('cf-p3', x: 526, y: 146, w: 152, h: 184, rot: -0.03),
        _polaroidSlot('cf-p4', x: 504, y: 332, w: 204, h: 132, rot: 0.02),
        _caption(
          'cf-t2',
          label: 'Menu Note',
          text: 'iced oat latte & slow mornings',
          x: 504,
          y: 252,
          w: 200,
          h: 26,
          size: 11,
          color: 0xFF6B4F3F,
        ),
        // Slide 3
        _polaroidSlot('cf-p5', x: 778, y: 138, w: 146, h: 174, rot: 0.035),
        _polaroidSlot('cf-p6', x: 912, y: 196, w: 132, h: 156, rot: -0.03),
        _polaroidSlot('cf-p7', x: 834, y: 338, w: 196, h: 126, rot: 0.015),
        _caption(
          'cf-t3',
          label: 'Lokasi',
          text: 'favorite corner spot ☕',
          x: 840,
          y: 44,
          w: 180,
          h: 26,
          size: 12,
          color: 0xFF5A4032,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'minimal-editorial',
      name: 'Minimal Editorial',
      description: '4 slide · Bersih & elegan',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 4,
      backgroundColorValue: 0xFFF7F4EF,
      accentColorValue: 0xFF1A1B1E,
      layers: [
        CanvasLayer(
          id: 'tpl-ed-1',
          type: CanvasLayerType.text,
          label: 'Judul Utama',
          text: 'CERITA BARU\nHARI INI',
          x: 336 * 0.5,
          y: 160,
          width: 260,
          height: 110,
          fontSize: 34,
          textColorValue: 0xFF1A1B1E,
          isBold: true,
          textAlign: TextAlign.left,
        ),
        CanvasLayer(
          id: 'tpl-ed-2',
          type: CanvasLayerType.text,
          label: 'Subjudul',
          text: 'Geser untuk lihat detail →',
          x: 336 * 0.5,
          y: 260,
          width: 260,
          height: 44,
          fontSize: 16,
          textColorValue: 0xFF6B6E76,
          isBold: false,
          textAlign: TextAlign.left,
        ),
        CanvasLayer(
          id: 'tpl-ed-3',
          type: CanvasLayerType.text,
          label: 'Bridge Text',
          text: 'SEAMLESS FLOW',
          x: 336 * 1.5,
          y: 210,
          width: 300,
          height: 64,
          fontSize: 32,
          textColorValue: 0xFFB86B4B,
          isBold: true,
          textAlign: TextAlign.center,
        ),
        CanvasLayer(
          id: 'tpl-ed-4',
          type: CanvasLayerType.text,
          label: 'Penutup',
          text: 'Simpan & bagikan\nke temanmu ✨',
          x: 336 * 3.5,
          y: 210,
          width: 260,
          height: 90,
          fontSize: 26,
          textColorValue: 0xFF1A1B1E,
          isBold: true,
          textAlign: TextAlign.center,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'bold-dark-promo',
      name: 'Bold Dark Promo',
      description: '3 slide · Kontras tinggi',
      aspectRatio: CanvasAspectRatio.portrait4x5,
      slideCount: 3,
      backgroundColorValue: 0xFF1A1B1E,
      accentColorValue: 0xFFE6B87D,
      layers: [
        CanvasLayer(
          id: 'tpl-dk-1',
          type: CanvasLayerType.text,
          label: 'Headline Promo',
          text: 'FLASH\nSALE 50%',
          x: 336 * 0.5,
          y: 195,
          width: 280,
          height: 120,
          fontSize: 42,
          textColorValue: 0xFFE6B87D,
          isBold: true,
          textAlign: TextAlign.center,
        ),
        CanvasLayer(
          id: 'tpl-dk-2',
          type: CanvasLayerType.text,
          label: 'Cross Slide Callout',
          text: 'LIMITED EDITION',
          x: 336 * 1.0,
          y: 345,
          width: 300,
          height: 50,
          fontSize: 20,
          textColorValue: 0xFF181410,
          textBackgroundValue: 0xFFE6B87D,
          isBold: true,
          textAlign: TextAlign.center,
        ),
        CanvasLayer(
          id: 'tpl-dk-3',
          type: CanvasLayerType.text,
          label: 'CTA',
          text: 'Cek link di bio\nsekarang',
          x: 336 * 2.5,
          y: 210,
          width: 260,
          height: 90,
          fontSize: 28,
          textColorValue: 0xFFFFFFFF,
          isBold: true,
          textAlign: TextAlign.center,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'warm-scrapbook',
      name: 'Warm Scrapbook',
      description: '4 slide · Nuansa jurnal',
      aspectRatio: CanvasAspectRatio.square1x1,
      slideCount: 4,
      backgroundColorValue: 0xFFEBE4D8,
      accentColorValue: 0xFF3F5447,
      layers: [
        CanvasLayer(
          id: 'tpl-sc-1',
          type: CanvasLayerType.text,
          label: 'Title Jurnal',
          text: 'Weekend\nMemories',
          x: 420 * 0.5,
          y: 195,
          width: 310,
          height: 125,
          fontSize: 42,
          textColorValue: 0xFF3F5447,
          isBold: true,
          isItalic: true,
          textAlign: TextAlign.center,
        ),
        CanvasLayer(
          id: 'tpl-sc-2',
          type: CanvasLayerType.text,
          label: 'Catatan Tengah',
          text: '“Momen kecil yang paling diingat.”',
          x: 420 * 2.0,
          y: 340,
          width: 360,
          height: 60,
          fontSize: 20,
          textColorValue: 0xFF1A1B1E,
          isBold: false,
          isItalic: true,
          textAlign: TextAlign.center,
        ),
      ],
    ),
    CarouselTemplate(
      id: 'ocean-story',
      name: 'Midnight Story',
      description: '3 slide · Format 9:16',
      aspectRatio: CanvasAspectRatio.story9x16,
      slideCount: 3,
      backgroundColorValue: 0xFF1F2B3D,
      accentColorValue: 0xFFE5ECF4,
      layers: [
        CanvasLayer(
          id: 'tpl-st-1',
          type: CanvasLayerType.text,
          label: 'Story Intro',
          text: '3 TIPS\nFOTO RAPI',
          x: 236.25 * 0.5,
          y: 170,
          width: 210,
          height: 100,
          fontSize: 30,
          textColorValue: 0xFFE5ECF4,
          isBold: true,
          textAlign: TextAlign.center,
        ),
        CanvasLayer(
          id: 'tpl-st-2',
          type: CanvasLayerType.text,
          label: 'Story End',
          text: 'Follow untuk\ntips lainnya',
          x: 236.25 * 2.5,
          y: 210,
          width: 200,
          height: 75,
          fontSize: 22,
          textColorValue: 0xFFE6B87D,
          isBold: true,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  ];

  static const String _beach = 'asset:assets/samples/beach.jpg';
  static const String _coffee = 'asset:assets/samples/coffee.jpg';
  static const String _friends = 'asset:assets/samples/friends.jpg';
  static const String _cityNight = 'asset:assets/samples/city_night.jpg';
  static const String _interior = 'asset:assets/samples/interior.jpg';
  static const String _sunset = 'asset:assets/samples/sunset.jpg';

  static String _pickSample(String id) {
    final hash = id.codeUnits.fold<int>(0, (acc, c) => acc + c * 7);
    if (id.startsWith('tr-')) {
      const pool = [_beach, _sunset, _coffee, _friends, _beach, _sunset];
      return pool[hash % pool.length];
    }
    if (id.startsWith('lb-')) {
      const pool = [_interior, _coffee, _beach, _interior, _sunset];
      return pool[hash % pool.length];
    }
    if (id.startsWith('dc-')) {
      const pool = [_cityNight, _sunset, _cityNight, _coffee, _friends];
      return pool[hash % pool.length];
    }
    if (id.startsWith('cf-')) {
      const pool = [_coffee, _interior, _coffee, _friends, _sunset];
      return pool[hash % pool.length];
    }
    if (id.startsWith('bd-')) {
      const pool = [_friends, _sunset, _coffee, _friends, _interior];
      return pool[hash % pool.length];
    }
    const pool = [_friends, _beach, _coffee, _cityNight, _sunset, _interior];
    return pool[hash % pool.length];
  }

  static CanvasLayer _polaroidSlot(
    String id, {
    required double x,
    required double y,
    required double w,
    required double h,
    double rot = 0.0,
    int frameColor = 0xFFFCFBF7,
    double framePad = 7.0,
  }) {
    return CanvasLayer(
      id: id,
      type: CanvasLayerType.photo,
      label: 'Slot Foto',
      imagePath: _pickSample(id),
      x: x,
      y: y,
      width: w,
      height: h,
      rotation: rot,
      hasFrame: true,
      frameColorValue: frameColor,
      framePadding: framePad,
    );
  }

  static CanvasLayer _photoSlot(
    String id, {
    required double x,
    required double y,
    required double w,
    required double h,
    bool hasFrame = false,
  }) {
    return CanvasLayer(
      id: id,
      type: CanvasLayerType.photo,
      label: 'Slot Foto',
      imagePath: _pickSample(id),
      x: x,
      y: y,
      width: w,
      height: h,
      hasFrame: hasFrame,
      frameColorValue: 0xFFFCFBF7,
      framePadding: 7.0,
    );
  }

  static CanvasLayer _caption(
    String id, {
    required String label,
    required String text,
    required double x,
    required double y,
    required double w,
    required double h,
    required double size,
    int color = 0xFF3E3E42,
    bool bold = false,
    bool italic = true,
    String? fontFamily,
    TextAlign align = TextAlign.center,
  }) {
    final resolvedFont = fontFamily ??
        (bold && !italic
            ? 'display'
            : italic
            ? 'script'
            : 'serif');
    return CanvasLayer(
      id: id,
      type: CanvasLayerType.text,
      label: label,
      text: text,
      x: x,
      y: y,
      width: w,
      height: h,
      fontSize: size,
      fontFamily: resolvedFont,
      textColorValue: color,
      isBold: bold,
      isItalic: italic && resolvedFont != 'script' && resolvedFont != 'cursive',
      textAlign: align,
    );
  }
}
