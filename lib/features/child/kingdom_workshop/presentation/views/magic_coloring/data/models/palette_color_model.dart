import 'package:flutter/material.dart';

class PaletteColor {
  final String id;
  final Color color;
  final bool isGlitter;

  const PaletteColor({required this.id, required this.color, this.isGlitter = false});

  Map<String, dynamic> toJson() => {'id': id, 'color': color.value, 'isGlitter': isGlitter};

  factory PaletteColor.fromJson(Map<String, dynamic> json) => PaletteColor(
        id: json['id'] as String,
        color: Color(json['color'] as int),
        isGlitter: json['isGlitter'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is PaletteColor && other.id == id && other.color.value == color.value && other.isGlitter == isGlitter;

  @override
  int get hashCode => Object.hash(id, color.value, isGlitter);
}

// ── Palettes ──
// NOTE: id kabhi mat badalna — saved drawings ki css_style_json (region_colors /
// background_palette) mein yahi ids jati hain. Naye colors bas neeche add karo.
// Pehle 7 "Classic" colors jaisi tarah rakhe hain (default / tool-switch inhi par).
class ColoringPalettes {
  static const List<PaletteColor> normal = [
    // ── Classic (pehle wale, same ids) ──
    PaletteColor(id: 'blue', color: Color(0xff4A90D9)),
    PaletteColor(id: 'yellow', color: Color(0xffF5E642)),
    PaletteColor(id: 'green', color: Color(0xff1B7A4A)),
    PaletteColor(id: 'red', color: Color(0xffD94040)),
    PaletteColor(id: 'purple', color: Color(0xffB06ED4)),
    PaletteColor(id: 'teal', color: Color(0xff4FD1C5)),
    PaletteColor(id: 'lime', color: Color(0xff5AAD2E)),
    // ── Pinks & reds ──
    PaletteColor(id: 'blush', color: Color(0xffEECCC5)),
    PaletteColor(id: 'pink', color: Color(0xffE0959D)),
    PaletteColor(id: 'rose', color: Color(0xffD88685)),
    PaletteColor(id: 'berry', color: Color(0xffC46887)),
    PaletteColor(id: 'raspberry', color: Color(0xffC94C5F)),
    PaletteColor(id: 'brick', color: Color(0xffC15240)),
    // ── Oranges & yellows ──
    PaletteColor(id: 'peach', color: Color(0xffFC9D81)),
    PaletteColor(id: 'tangerine', color: Color(0xffD76035)),
    PaletteColor(id: 'orange', color: Color(0xffEC984B)),
    PaletteColor(id: 'gold', color: Color(0xffE4AA50)),
    PaletteColor(id: 'sun', color: Color(0xffF5C122)),
    PaletteColor(id: 'lemon', color: Color(0xffEDE651)),
    PaletteColor(id: 'cream', color: Color(0xffF2E2AB)),
    // ── Greens ──
    PaletteColor(id: 'olive', color: Color(0xffB4BF58)),
    PaletteColor(id: 'grass', color: Color(0xff92BC50)),
    PaletteColor(id: 'leaf', color: Color(0xff68AC39)),
    PaletteColor(id: 'apple', color: Color(0xff56BA6B)),
    PaletteColor(id: 'soft_green', color: Color(0xffAFCF8A)),
    PaletteColor(id: 'mint', color: Color(0xffA6DEC3)),
    PaletteColor(id: 'sage', color: Color(0xffB0C7AB)),
    // ── Teals & blues ──
    PaletteColor(id: 'aqua', color: Color(0xffBBE5E5)),
    PaletteColor(id: 'ocean', color: Color(0xff45A2B1)),
    PaletteColor(id: 'deep_teal', color: Color(0xff3C8797)),
    PaletteColor(id: 'dark_teal', color: Color(0xff098986)),
    PaletteColor(id: 'sky', color: Color(0xff51A1D4)),
    PaletteColor(id: 'steel', color: Color(0xff7AABC0)),
    PaletteColor(id: 'navy', color: Color(0xff2F6391)),
    PaletteColor(id: 'slate', color: Color(0xff55636E)),
    // ── Purples ──
    PaletteColor(id: 'lavender', color: Color(0xffBFB4D2)),
    PaletteColor(id: 'periwinkle', color: Color(0xff938BB4)),
    PaletteColor(id: 'violet', color: Color(0xffA884D2)),
    PaletteColor(id: 'indigo', color: Color(0xff64598D)),
    PaletteColor(id: 'plum', color: Color(0xff704F65)),
    // ── Skin, browns & neutrals ──
    PaletteColor(id: 'skin_light', color: Color(0xffFDE3C1)),
    PaletteColor(id: 'skin', color: Color(0xffC49481)),
    PaletteColor(id: 'skin_dark', color: Color(0xff8D5B3F)),
    PaletteColor(id: 'sand', color: Color(0xffD9B26F)),
    PaletteColor(id: 'tan', color: Color(0xffC5B38D)),
    PaletteColor(id: 'brown', color: Color(0xff7A533C)),
    PaletteColor(id: 'dark_brown', color: Color(0xff5E4534)),
    PaletteColor(id: 'burgundy', color: Color(0xff672A35)),
    PaletteColor(id: 'light_gray', color: Color(0xffD5D3D6)),
    PaletteColor(id: 'gray', color: Color(0xffACACAB)),
    PaletteColor(id: 'black', color: Color(0xff2A2A2E)),
  ];

  // normal ke wahi colors, glitter texture ke sath (ids: glitter_<id>)
  static const List<PaletteColor> glitter = [
    // ── Classic (pehle wale, same ids) ──
    PaletteColor(id: 'glitter_blue', color: Color(0xff4A90D9), isGlitter: true),
    PaletteColor(id: 'glitter_yellow', color: Color(0xffF5E642), isGlitter: true),
    PaletteColor(id: 'glitter_green', color: Color(0xff1B7A4A), isGlitter: true),
    PaletteColor(id: 'glitter_red', color: Color(0xffD94040), isGlitter: true),
    PaletteColor(id: 'glitter_purple', color: Color(0xffB06ED4), isGlitter: true),
    PaletteColor(id: 'glitter_teal', color: Color(0xff4FD1C5), isGlitter: true),
    PaletteColor(id: 'glitter_lime', color: Color(0xff5AAD2E), isGlitter: true),
    // ── Pinks & reds ──
    PaletteColor(id: 'glitter_blush', color: Color(0xffEECCC5), isGlitter: true),
    PaletteColor(id: 'glitter_pink', color: Color(0xffE0959D), isGlitter: true),
    PaletteColor(id: 'glitter_rose', color: Color(0xffD88685), isGlitter: true),
    PaletteColor(id: 'glitter_berry', color: Color(0xffC46887), isGlitter: true),
    PaletteColor(id: 'glitter_raspberry', color: Color(0xffC94C5F), isGlitter: true),
    PaletteColor(id: 'glitter_brick', color: Color(0xffC15240), isGlitter: true),
    // ── Oranges & yellows ──
    PaletteColor(id: 'glitter_peach', color: Color(0xffFC9D81), isGlitter: true),
    PaletteColor(id: 'glitter_tangerine', color: Color(0xffD76035), isGlitter: true),
    PaletteColor(id: 'glitter_orange', color: Color(0xffEC984B), isGlitter: true),
    PaletteColor(id: 'glitter_gold', color: Color(0xffE4AA50), isGlitter: true),
    PaletteColor(id: 'glitter_sun', color: Color(0xffF5C122), isGlitter: true),
    PaletteColor(id: 'glitter_lemon', color: Color(0xffEDE651), isGlitter: true),
    PaletteColor(id: 'glitter_cream', color: Color(0xffF2E2AB), isGlitter: true),
    // ── Greens ──
    PaletteColor(id: 'glitter_olive', color: Color(0xffB4BF58), isGlitter: true),
    PaletteColor(id: 'glitter_grass', color: Color(0xff92BC50), isGlitter: true),
    PaletteColor(id: 'glitter_leaf', color: Color(0xff68AC39), isGlitter: true),
    PaletteColor(id: 'glitter_apple', color: Color(0xff56BA6B), isGlitter: true),
    PaletteColor(id: 'glitter_soft_green', color: Color(0xffAFCF8A), isGlitter: true),
    PaletteColor(id: 'glitter_mint', color: Color(0xffA6DEC3), isGlitter: true),
    PaletteColor(id: 'glitter_sage', color: Color(0xffB0C7AB), isGlitter: true),
    // ── Teals & blues ──
    PaletteColor(id: 'glitter_aqua', color: Color(0xffBBE5E5), isGlitter: true),
    PaletteColor(id: 'glitter_ocean', color: Color(0xff45A2B1), isGlitter: true),
    PaletteColor(id: 'glitter_deep_teal', color: Color(0xff3C8797), isGlitter: true),
    PaletteColor(id: 'glitter_dark_teal', color: Color(0xff098986), isGlitter: true),
    PaletteColor(id: 'glitter_sky', color: Color(0xff51A1D4), isGlitter: true),
    PaletteColor(id: 'glitter_steel', color: Color(0xff7AABC0), isGlitter: true),
    PaletteColor(id: 'glitter_navy', color: Color(0xff2F6391), isGlitter: true),
    PaletteColor(id: 'glitter_slate', color: Color(0xff55636E), isGlitter: true),
    // ── Purples ──
    PaletteColor(id: 'glitter_lavender', color: Color(0xffBFB4D2), isGlitter: true),
    PaletteColor(id: 'glitter_periwinkle', color: Color(0xff938BB4), isGlitter: true),
    PaletteColor(id: 'glitter_violet', color: Color(0xffA884D2), isGlitter: true),
    PaletteColor(id: 'glitter_indigo', color: Color(0xff64598D), isGlitter: true),
    PaletteColor(id: 'glitter_plum', color: Color(0xff704F65), isGlitter: true),
    // ── Skin, browns & neutrals ──
    PaletteColor(id: 'glitter_skin_light', color: Color(0xffFDE3C1), isGlitter: true),
    PaletteColor(id: 'glitter_skin', color: Color(0xffC49481), isGlitter: true),
    PaletteColor(id: 'glitter_skin_dark', color: Color(0xff8D5B3F), isGlitter: true),
    PaletteColor(id: 'glitter_sand', color: Color(0xffD9B26F), isGlitter: true),
    PaletteColor(id: 'glitter_tan', color: Color(0xffC5B38D), isGlitter: true),
    PaletteColor(id: 'glitter_brown', color: Color(0xff7A533C), isGlitter: true),
    PaletteColor(id: 'glitter_dark_brown', color: Color(0xff5E4534), isGlitter: true),
    PaletteColor(id: 'glitter_burgundy', color: Color(0xff672A35), isGlitter: true),
    PaletteColor(id: 'glitter_light_gray', color: Color(0xffD5D3D6), isGlitter: true),
    PaletteColor(id: 'glitter_gray', color: Color(0xffACACAB), isGlitter: true),
    PaletteColor(id: 'glitter_black', color: Color(0xff2A2A2E), isGlitter: true),
  ];
}