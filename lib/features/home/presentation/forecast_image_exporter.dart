import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../materials/domain/material_models.dart';
import '../../materials/domain/material_utils.dart';

enum ForecastExportMode { single, both }

class ForecastImageExporter {
  static Future<ui.Image?> _loadAssetImage(String assetPath) async {
    if (assetPath.isEmpty) return null;
    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      if (assetPath.startsWith('assets/materials/')) {
        final fallback =
            'assets/codex/materials/${assetPath.substring('assets/materials/'.length)}';
        try {
          final data = await rootBundle.load(fallback);
          final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
          final frame = await codec.getNextFrame();
          return frame.image;
        } catch (_) {
          return null;
        }
      }
      return null;
    }
  }

  /// Generates high-res PNG matching `home.page.html`:
  /// - `single`: 1 centered column (Today)
  /// - `both`: 2 side-by-side columns (Today on left, Tomorrow on right)
  static Future<Uint8List> generatePngBytes({
    required DayForecast today,
    DayForecast? tomorrow,
    required ForecastExportMode mode,
    required bool isEs,
  }) async {
    final isDual = mode == ForecastExportMode.both && tomorrow != null && tomorrow.guilds.isNotEmpty;
    final columns = <({String tag, DayForecast forecast})>[
      (tag: isEs ? 'HOY' : 'TODAY', forecast: today),
      if (isDual) (tag: isEs ? 'MAÑANA' : 'TOMORROW', forecast: tomorrow),
    ];

    final spriteCache = <String, ui.Image?>{};
    final pathsToLoad = <String>{'assets/icon/last_codex.png'};
    for (final col in columns) {
      for (final g in col.forecast.guilds) {
        pathsToLoad.add(getGuildIcon(g.guildName));
        for (final m in g.materials) {
          pathsToLoad.add(getMaterialIcon(m));
        }
      }
    }
    await Future.wait(
      pathsToLoad.where((p) => p.isNotEmpty).map((p) async {
        spriteCache[p] = await _loadAssetImage(p);
      }),
    );

    const double outerPad = 24;
    const double colGap = 18;
    const double cardPad = 18;
    const double colWidth = 760;
    final double totalWidth = isDual
        ? (outerPad * 2 + colWidth * 2 + colGap)
        : (outerPad * 2 + 860);
    final double effectiveColW = isDual ? colWidth : 860;

    const double guildColW = 175;
    const double pillH = 26;
    const double pillGapX = 6;
    const double pillGapY = 5;
    const double rowPadY = 9;
    final double pillsAreaW = effectiveColW - cardPad * 2 - guildColW - 10;

    double measureTextWidth(String text, TextStyle style) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      return tp.width;
    }

    const pillTextStyle = TextStyle(
      fontFamily: 'MerriweatherSans',
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      color: Color(0xFFF9E8DB),
    );

    final laidOutCols = <({
      String tag,
      String title,
      double height,
      List<({
        GuildStock guild,
        double rowHeight,
        List<({String label, String icon, double x, double y, double w})> pills,
      })> rows,
    })>[];

    double maxColHeight = 0;

    for (final col in columns) {
      double secH = 52;
      final rows = <({
        GuildStock guild,
        double rowHeight,
        List<({String label, String icon, double x, double y, double w})> pills,
      })>[];

      for (final g in col.forecast.guilds) {
        double curX = 0;
        double curY = 0;
        final pills = <({String label, String icon, double x, double y, double w})>[];

        for (final m in g.materials) {
          final label = MaterialTranslator.instance.translate(m, isEs: isEs);
          final textW = measureTextWidth(label, pillTextStyle);
          final pillW = 6 + 18 + 6 + textW + 8;
          if (curX > 0 && curX + pillW > pillsAreaW) {
            curX = 0;
            curY += pillH + pillGapY;
          }
          pills.add((label: label, icon: getMaterialIcon(m), x: curX, y: curY, w: pillW));
          curX += pillW + pillGapX;
        }

        final pillsBlockH = curY + pillH;
        final rowH = (pillsBlockH < 32 ? 32 : pillsBlockH) + rowPadY * 2;
        rows.add((guild: g, rowHeight: rowH, pills: pills));
        secH += rowH;
      }

      secH += 14;
      if (secH > maxColHeight) maxColHeight = secH;
      laidOutCols.add((
        tag: col.tag,
        title: col.forecast.dateTitle.toUpperCase(),
        height: secH,
        rows: rows,
      ));
    }

    final double totalHeight = outerPad + 66 + maxColHeight + 44;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, totalWidth, totalHeight));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, totalWidth, totalHeight),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          Offset(0, totalHeight),
          [const Color(0xFF1F1F1F), const Color(0xFF141414)],
        ),
    );

    final logo = spriteCache['assets/icon/last_codex.png'];
    if (logo != null) {
      canvas.drawImageRect(
        logo,
        Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
        const Rect.fromLTWH(outerPad, outerPad, 40, 40),
        Paint()..filterQuality = FilterQuality.high,
      );
    }

    void drawText(String text, Offset offset, TextStyle style, {double? maxWidth}) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
      )..layout(maxWidth: maxWidth ?? double.infinity);
      tp.paint(canvas, offset);
    }

    drawText(
      'LASTRESOURCES',
      const Offset(outerPad + 50, outerPad + 2),
      const TextStyle(
        fontFamily: 'Cinzel',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: Color(0xFFBDA545),
        letterSpacing: 1.2,
      ),
    );
    drawText(
      isEs ? 'Pronóstico Completo de Tiendas de Gremio — Orna RPG' : 'Orna Guild Material Forecast',
      const Offset(outerPad + 50, outerPad + 28),
      const TextStyle(
        fontFamily: 'MerriweatherSans',
        fontSize: 12,
        color: Color(0xFFBBACA0),
      ),
    );

    final pixelPaint = Paint()..filterQuality = FilterQuality.none;
    const double cardsTopY = outerPad + 60;

    for (var colIdx = 0; colIdx < laidOutCols.length; colIdx++) {
      final sec = laidOutCols[colIdx];
      final double colX = outerPad + colIdx * (effectiveColW + colGap);

      final cardRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(colX, cardsTopY, effectiveColW, maxColHeight),
        const Radius.circular(10),
      );
      canvas.drawRRect(cardRect, Paint()..color = const Color(0xFF2A2826));
      canvas.drawRRect(
        cardRect,
        Paint()
          ..color = const Color(0x4DBDA545)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      final tagRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(colX + cardPad, cardsTopY + 13, 76, 24),
        const Radius.circular(6),
      );
      canvas.drawRRect(tagRect, Paint()..color = const Color(0x2EBDA545));
      canvas.drawRRect(
        tagRect,
        Paint()
          ..color = const Color(0x66BDA545)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      drawText(
        sec.tag,
        Offset(colX + cardPad + 12, cardsTopY + 18),
        const TextStyle(
          fontFamily: 'Cinzel',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFFF0A500),
        ),
      );
      drawText(
        sec.title,
        Offset(colX + cardPad + 86, cardsTopY + 16),
        const TextStyle(
          fontFamily: 'Cinzel',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFFF9E8DB),
        ),
        maxWidth: effectiveColW - cardPad * 2 - 90,
      );

      double rowY = cardsTopY + 48;
      for (final row in sec.rows) {
        canvas.drawLine(
          Offset(colX + cardPad, rowY),
          Offset(colX + effectiveColW - cardPad, rowY),
          Paint()..color = const Color(0x22BDA545),
        );

        final gImg = spriteCache[getGuildIcon(row.guild.guildName)];
        if (gImg != null) {
          canvas.drawImageRect(
            gImg,
            Rect.fromLTWH(0, 0, gImg.width.toDouble(), gImg.height.toDouble()),
            Rect.fromLTWH(colX + cardPad, rowY + (row.rowHeight - 22) / 2, 22, 22),
            pixelPaint,
          );
        }

        drawText(
          row.guild.guildName,
          Offset(colX + cardPad + 28, rowY + (row.rowHeight - 15) / 2),
          const TextStyle(
            fontFamily: 'MerriweatherSans',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF9E8DB),
          ),
          maxWidth: guildColW - 32,
        );

        final pillsOriginX = colX + cardPad + guildColW + 10;
        final pillsOriginY = rowY + rowPadY;

        for (final p in row.pills) {
          final pr = RRect.fromRectAndRadius(
            Rect.fromLTWH(pillsOriginX + p.x, pillsOriginY + p.y, p.w, pillH),
            const Radius.circular(6),
          );
          canvas.drawRRect(pr, Paint()..color = const Color(0xFF1C1B1A));
          canvas.drawRRect(
            pr,
            Paint()
              ..color = const Color(0x38BDA545)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );

          final mImg = spriteCache[p.icon];
          if (mImg != null) {
            canvas.drawImageRect(
              mImg,
              Rect.fromLTWH(0, 0, mImg.width.toDouble(), mImg.height.toDouble()),
              Rect.fromLTWH(pillsOriginX + p.x + 5, pillsOriginY + p.y + 4, 18, 18),
              pixelPaint,
            );
          }

          drawText(
            p.label,
            Offset(pillsOriginX + p.x + 28, pillsOriginY + p.y + 4),
            pillTextStyle,
          );
        }

        rowY += row.rowHeight;
      }
    }

    drawText(
      'Generado por LastResources Native · Orna Community Tools',
      Offset(outerPad, totalHeight - 28),
      const TextStyle(
        fontFamily: 'Cinzel',
        fontSize: 11,
        color: Color(0x99BDA545),
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(totalWidth.toInt(), totalHeight.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static Future<String?> saveOrShare({
    required Uint8List pngBytes,
    required bool share,
    required String fileName,
  }) async {
    if (share) {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(pngBytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: 'LastResources — Orna Guild Forecast',
        ),
      );
      return file.path;
    }

    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      final outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Guardar pronóstico PNG',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: const ['png'],
      );
      if (outputPath == null) return null;
      final file = File(outputPath);
      await file.writeAsBytes(pngBytes, flush: true);
      return outputPath;
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(pngBytes, flush: true);
    return file.path;
  }
}
