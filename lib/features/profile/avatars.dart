import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

const avatarKeys = [
  'avatar-01',
  'avatar-02',
  'avatar-03',
  'avatar-04',
  'avatar-05',
  'avatar-06',
];

const _avatars = [
  (Palette.paleOrange, Color(0xFF803D20), 'Pattes'),
  (Color(0xFFFFEDB5), Color(0xFF735007), 'Soleil'),
  (Palette.paleGreen, Palette.forest, 'Forêt'),
  (Palette.palePlum, Palette.plum, 'Musique'),
  (Color(0xFFDDEAF5), Color(0xFF2F526B), 'Lagune'),
  (Color(0xFFF6DFD5), Color(0xFF8A4635), 'Football'),
];

(int, String) _avatarIndex(String avatarKey) {
  final index = avatarKeys.indexOf(avatarKey);
  final position = index < 0 ? 0 : index;
  return (position, _avatars[position].$3);
}

String avatarName(String key) => _avatarIndex(key).$2;

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.avatarKey, this.size = 44});

  final String avatarKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final index = _avatarIndex(avatarKey).$1;
    final (background, foreground, _) = _avatars[index];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: CustomPaint(painter: _AvatarPainter(index, foreground)),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  const _AvatarPainter(this.index, this.color);
  final int index;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final p = Paint()..color = color;
    switch (index) {
      case 0:
        for (final point in [
          const Offset(-8, -7),
          const Offset(0, -9),
          const Offset(8, -7),
          const Offset(-5, 1),
          const Offset(5, 1),
        ]) {
          canvas.drawCircle(
            c + point * (size.width / 44),
            size.width * .065,
            p,
          );
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(0, size.height * .18),
            width: size.width * .23,
            height: size.height * .19,
          ),
          p,
        );
        break;
      case 1:
        canvas.drawCircle(c, size.width * .21, p);
        for (var i = 0; i < 8; i++) {
          final a = i * 3.14159 / 4;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * size.width * .26,
            c + Offset(math.cos(a), math.sin(a)) * size.width * .38,
            Paint()
              ..color = color
              ..strokeWidth = size.width * .06
              ..strokeCap = StrokeCap.round,
          );
        }
        break;
      case 2:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, size.height * .13)
            ..quadraticBezierTo(
              size.width * .13,
              size.height * .45,
              c.dx,
              size.height * .76,
            )
            ..quadraticBezierTo(
              size.width * .87,
              size.height * .43,
              c.dx,
              size.height * .13,
            ),
          p,
        );
        canvas.drawLine(
          Offset(c.dx, size.height * .29),
          Offset(c.dx, size.height * .69),
          Paint()
            ..color = Colors.white.withValues(alpha: .8)
            ..strokeWidth = size.width * .035,
        );
        break;
      case 3:
        final painter = TextPainter(
          text: TextSpan(
            text: 'SON',
            style: TextStyle(
              color: color,
              fontSize: size.width * .24,
              letterSpacing: .5,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(
          canvas,
          Offset(c.dx - painter.width / 2, c.dy - painter.height / 2),
        );
        break;
      case 4:
        final path = Path()
          ..moveTo(size.width * .14, size.height * .43)
          ..quadraticBezierTo(
            c.dx,
            size.height * .78,
            size.width * .86,
            size.height * .43,
          );
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * .1
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: c,
            width: size.width * .56,
            height: size.height * .45,
          ),
          0,
          3.14159,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * .07,
        );
        break;
      default:
        canvas.drawCircle(
          c,
          size.width * .29,
          Paint()..color = color.withValues(alpha: .22),
        );
        canvas.drawCircle(c, size.width * .18, p);
        canvas.drawCircle(c, size.width * .07, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter old) =>
      old.index != index || old.color != color;
}
