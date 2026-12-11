// Renders the drawn model and every garment template to PNG contact sheets,
// to check new or changed templates by eye.
//
//   flutter test tool/model_preview/preview_test.dart
//
// Writes build/model_preview/*.png (or the folder in MODEL_PREVIEW_OUT).
// See docs/model-garments.md.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onepress/data/models/garment.dart';
import 'package:onepress/ui/model/figure/figure.dart';

/// One figure, dressed.
class Look {
  const Look(this.figure, this.pieces,
      {this.tone = SkinTone.medium,
      this.hair = HairStyle.signature,
      this.hairColour = HairColour.brunette,
      this.hijab = false,
      this.sunglasses = false,
      this.jewellery = false,
      this.blink = 0});
  final ModelFigure figure;
  final List<(GarmentType, Color, GarmentPattern)> pieces;
  final SkinTone tone;
  final HairStyle hair;
  final HairColour hairColour;
  final bool hijab;
  final bool sunglasses;
  final bool jewellery;
  final double blink;
}

void paintLook(Canvas canvas, Look l) {
  final a = Anatomy.of(l.figure);
  final skin = l.tone.color;
  final hair = l.hairColour.color;
  GarmentType? inSlot(GarmentSlot s) =>
      l.pieces.where((p) => p.$1.slot == s).map((p) => p.$1).firstOrNull;
  final full = l.pieces.any((p) => p.$1.fullLength);
  if (!l.hijab) paintHairBack(canvas, a, l.hair, hair);
  paintBody(canvas, a, skin);
  paintHead(canvas, a, skin, hair);
  paintEyelids(canvas, a, skin, l.blink);
  void piece(GarmentSlot s, {bool over = false}) {
    for (final p in l.pieces.where((p) =>
        p.$1.slot == s && (s != GarmentSlot.accessory || overHair(p.$1) == over))) {
      paintGarment(canvas, p.$1, p.$2,
          pattern: p.$3, figure: l.figure, skin: skin);
    }
  }

  if (inSlot(GarmentSlot.bottom) == null && !full) {
    paintBaseBottom(canvas, l.figure);
  }
  piece(GarmentSlot.bottom);
  piece(GarmentSlot.shoes);
  if (inSlot(GarmentSlot.top) == null) paintBaseTop(canvas, l.figure);
  piece(GarmentSlot.top);
  piece(GarmentSlot.outerwear);
  piece(GarmentSlot.accessory);
  if (l.hijab) {
    paintHijab(canvas, a, HijabColour.sand.color);
  } else {
    paintHairFront(canvas, a, l.hair, hair);
  }
  piece(GarmentSlot.accessory, over: true);
  if (l.sunglasses) paintSunglasses(canvas, a);
  if (l.jewellery) {
    paintJewellery(canvas, a, hijab: l.hijab, earsShow: l.hair != HairStyle.signature);
  }
}

Future<void> sheet(String name, List<Look> looks,
    {double scale = 1.2, int perRow = 6, Rect? crop}) async {
  final src = crop ?? const Rect.fromLTWH(0, 0, 300, 800);
  final cellW = src.width * scale;
  final cellH = src.height * scale;
  final rows = (looks.length / perRow).ceil();
  final w = (cellW * perRow).ceil();
  final h = (cellH * rows).ceil();
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
      Paint()..color = const Color(0xFFF3EFE8));
  for (var i = 0; i < looks.length; i++) {
    canvas.save();
    canvas.translate((i % perRow) * cellW, (i ~/ perRow) * cellH);
    canvas.scale(scale);
    canvas.translate(-src.left, -src.top);
    canvas.clipRect(src);
    paintLook(canvas, looks[i]);
    canvas.restore();
  }
  final img = await rec.endRecording().toImage(w, h);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final dir = Directory(
      Platform.environment['MODEL_PREVIEW_OUT'] ?? 'build/model_preview');
  dir.createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

const _p = GarmentPattern.plain;

void main() {
  testWidgets('model preview', (tester) async {
    await tester.runAsync(() async {
      // Base clothes, both figures, every tone and haircut.
      await sheet('base', [
        for (final f in ModelFigure.values)
          for (final h in HairStyle.values)
            Look(f, const [], hair: h, tone: f == ModelFigure.woman ? SkinTone.lightMedium : SkinTone.mediumDeep),
        const Look(ModelFigure.woman, [], hijab: true, tone: SkinTone.deep),
        const Look(ModelFigure.man, [], tone: SkinTone.light, hairColour: HairColour.blonde, sunglasses: true, jewellery: true),
      ], perRow: 6, scale: 1.0);
      await sheet('faces', [
        for (final t in SkinTone.values) Look(ModelFigure.woman, const [], tone: t, hairColour: HairColour.values[t.index]),
        for (final t in SkinTone.values) Look(ModelFigure.man, const [], tone: t, hair: HairStyle.values[t.index % 2], hairColour: HairColour.values[(t.index + 2) % 5]),
        const Look(ModelFigure.woman, [], blink: 1),
        const Look(ModelFigure.woman, [], hijab: true, jewellery: true),
      ], perRow: 6, scale: 2.6, crop: const Rect.fromLTWH(70, 10, 160, 200));
      // Every template on the woman, then on the man.
      for (final f in ModelFigure.values) {
        await sheet('templates-${f.name}', [
          for (final t in GarmentType.values)
            Look(f, [
              (t, switch (t.slot) {
                GarmentSlot.top => const Color(0xFFB3563B),
                GarmentSlot.outerwear => const Color(0xFF2E3B53),
                GarmentSlot.bottom => const Color(0xFF5E7491),
                GarmentSlot.shoes => const Color(0xFF6A4A3A),
                GarmentSlot.accessory => const Color(0xFFB7895D),
              }, t.name.contains('denim') || t.name.contains('Jeans') ? GarmentPattern.denim : _p),
            ], hair: HairStyle.alternate),
        ], perRow: 10, scale: 0.75);
      }
      await sheet('patterns', [
        for (final p in GarmentPattern.values)
          Look(ModelFigure.woman, [(GarmentType.midiDress, const Color(0xFFE6C0B3), p), (GarmentType.heels, const Color(0xFF262626), _p)]),
        for (final p in GarmentPattern.values)
          Look(ModelFigure.man, [(GarmentType.shirt, const Color(0xFF9AA58B), p), (GarmentType.straightJeans, const Color(0xFF2E3B53), GarmentPattern.denim), (GarmentType.sneakers, const Color(0xFFF7F5F0), _p)]),
      ], perRow: 5, scale: 1.0);
    });
  });
}
