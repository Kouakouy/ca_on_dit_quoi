import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

class ModeArtwork extends StatelessWidget {
  const ModeArtwork({super.key, required this.artworkKey, required this.color});

  final String artworkKey;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    width: double.infinity,
    child: CustomPaint(
      painter: _ModePainter(artworkKey: artworkKey, color: color),
    ),
  );
}

class _ModePainter extends CustomPainter {
  const _ModePainter({required this.artworkKey, required this.color});

  final String artworkKey;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = color.withValues(alpha: .10));
    switch (artworkKey) {
      case 'culture':
        _paintCountry(canvas, size);
        break;
      case 'expressions':
        _paintSpeech(canvas, size);
        break;
      case 'proverb':
        _paintWeave(canvas, size);
        break;
      case 'portrait':
        _paintPortrait(canvas, size);
        break;
      case 'dish':
        _paintDish(canvas, size);
        break;
      case 'express':
      case 'generic':
      default:
        _paintRace(canvas, size);
    }
  }

  void _paintCountry(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final map = Path()
      ..moveTo(size.width * .47, size.height * .20)
      ..lineTo(size.width * .68, size.height * .26)
      ..lineTo(size.width * .73, size.height * .41)
      ..lineTo(size.width * .67, size.height * .56)
      ..lineTo(size.width * .64, size.height * .83)
      ..lineTo(size.width * .49, size.height * .77)
      ..lineTo(size.width * .40, size.height * .59)
      ..lineTo(size.width * .42, size.height * .34)
      ..close();
    canvas.drawPath(map, paint);
    canvas.drawCircle(
      Offset(size.width * .56, size.height * .47),
      9,
      Paint()..color = Palette.orange,
    );
    _drawWord(
      canvas,
      'CI',
      Offset(size.width * .77, size.height * .34),
      37,
      color.withValues(alpha: .18),
    );
    for (var index = 0; index < 6; index++) {
      canvas.drawCircle(
        Offset(size.width * (.18 + index * .065), size.height * .70),
        2.5,
        Paint()..color = color.withValues(alpha: .5),
      );
    }
  }

  void _paintSpeech(Canvas canvas, Size size) {
    _bubble(
      canvas,
      Rect.fromLTWH(size.width * .43, size.height * .28, 106, 48),
      color,
    );
    _bubble(
      canvas,
      Rect.fromLTWH(size.width * .65, size.height * .55, 74, 34),
      Palette.orange,
    );
    _drawWord(
      canvas,
      'WÔYÔ',
      Offset(size.width * .47, size.height * .37),
      18,
      Colors.white,
    );
    _drawWord(
      canvas,
      'EH !',
      Offset(size.width * .69, size.height * .61),
      15,
      Palette.ink,
    );
    canvas.drawCircle(
      Offset(size.width * .28, size.height * .60),
      19,
      Paint()..color = color.withValues(alpha: .14),
    );
  }

  void _paintWeave(Canvas canvas, Size size) {
    final bounds = Rect.fromLTWH(size.width * .42, size.height * .19, 146, 70);
    canvas.save();
    canvas.rotate(-.08);
    for (var i = 0; i < 8; i++) {
      final y = bounds.top + i * 10;
      canvas.drawRect(
        Rect.fromLTWH(bounds.left, y, bounds.width, 5),
        Paint()..color = i.isEven ? color : Palette.orange,
      );
    }
    for (var i = 0; i < 13; i++) {
      final x = bounds.left + i * 12;
      canvas.drawRect(
        Rect.fromLTWH(x, bounds.top, 5, bounds.height),
        Paint()
          ..color = i.isEven
              ? Colors.white.withValues(alpha: .66)
              : Palette.plum.withValues(alpha: .28),
      );
    }
    canvas.restore();
    _drawWord(
      canvas,
      '«',
      Offset(size.width * .20, size.height * .13),
      64,
      color.withValues(alpha: .45),
    );
    _drawWord(
      canvas,
      '… »',
      Offset(size.width * .22, size.height * .60),
      30,
      color,
    );
  }

  void _paintPortrait(Canvas canvas, Size size) {
    final center = Offset(size.width * .59, size.height * .56);
    canvas.drawCircle(center, 40, Paint()..color = Palette.orange);
    final head = Path()
      ..moveTo(center.dx - 16, center.dy - 22)
      ..cubicTo(
        center.dx + 11,
        center.dy - 34,
        center.dx + 22,
        center.dy - 4,
        center.dx + 9,
        center.dy + 4,
      )
      ..lineTo(center.dx + 19, center.dy + 16)
      ..lineTo(center.dx + 2, center.dy + 19)
      ..cubicTo(
        center.dx - 6,
        center.dy + 34,
        center.dx - 25,
        center.dy + 19,
        center.dx - 22,
        center.dy + 3,
      )
      ..close();
    canvas.drawPath(head, Paint()..color = color);
    canvas.drawCircle(
      Offset(center.dx + 6, center.dy - 3),
      2.5,
      Paint()..color = Colors.white,
    );
    _drawWord(
      canvas,
      '?',
      Offset(size.width * .78, size.height * .17),
      46,
      color,
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(size.width * (.23 + i * .07), size.height * .32),
        4,
        Paint()..color = color.withValues(alpha: .3),
      );
    }
  }

  void _paintDish(Canvas canvas, Size size) {
    final center = Offset(size.width * .60, size.height * .57);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 140, height: 52),
      Paint()..color = Colors.white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 124, height: 37),
      Paint()..color = Palette.orange,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 102, height: 24),
      Paint()..color = const Color(0xFFF5D88C),
    );
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      final point = Offset(
        center.dx + math.cos(angle) * 43,
        center.dy + math.sin(angle) * 8,
      );
      canvas.drawCircle(point, 3.2, Paint()..color = color);
    }
    _drawWord(
      canvas,
      'Miam !',
      Offset(size.width * .20, size.height * .35),
      21,
      color,
    );
  }

  void _paintRace(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final rect = Rect.fromLTWH(
        size.width * (.39 + i * .07),
        size.height * (.20 + i * .10),
        116,
        57,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(29)),
        Paint()..color = i.isEven ? color : Palette.orange,
      );
    }
    _drawWord(
      canvas,
      'TOP !',
      Offset(size.width * .52, size.height * .44),
      26,
      Colors.white,
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(size.width * .12, size.height * (.31 + i * .11)),
        Offset(size.width * (.24 + i * .02), size.height * (.31 + i * .11)),
        Paint()
          ..color = color.withValues(alpha: .28)
          ..strokeWidth = 2,
      );
    }
  }

  void _bubble(Canvas canvas, Rect rect, Color fill) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(17)))
      ..moveTo(rect.left + 20, rect.bottom - 2)
      ..lineTo(rect.left + 11, rect.bottom + 12)
      ..lineTo(rect.left + 37, rect.bottom - 2)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
  }

  void _drawWord(
    Canvas canvas,
    String text,
    Offset point,
    double fontSize,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
          letterSpacing: -1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, point);
  }

  @override
  bool shouldRepaint(covariant _ModePainter oldDelegate) =>
      oldDelegate.artworkKey != artworkKey || oldDelegate.color != color;
}
