import 'dart:math' as math;
import 'package:flutter/material.dart';

class Bowl extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 280, s.height / 210);
    void oval(
      double x,
      double y,
      double w,
      double h,
      int color, [
      double angle = 0,
    ]) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        Paint()..color = Color(color),
      );
      c.restore();
    }

    void line(double x, double y, double u, double v, double w, int color) =>
        c.drawLine(
          Offset(x, y),
          Offset(u, v),
          Paint()
            ..color = Color(color)
            ..strokeWidth = w
            ..strokeCap = StrokeCap.round,
        );
    oval(144, 174, 201, 27, 0x20356539);
    for (int i = 0; i < 2; i++) {
      line(190, 107 + i * 13, 260, 20 + i * 11, 5, 0xffa05d3b);
    }
    for (final point in [
      const Offset(31, 61),
      const Offset(54, 28),
      const Offset(241, 151),
    ]) {
      oval(point.dx, point.dy, 25, 12, 0xff6ba775, .7);
      line(
        point.dx - 11,
        point.dy - 5,
        point.dx + 3,
        point.dy + 1,
        1,
        0xff296448,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(39, 104)
        ..quadraticBezierTo(50, 194, 147, 183)
        ..quadraticBezierTo(218, 180, 232, 103)
        ..close(),
      Paint()..color = const Color(0xff287356),
    );
    oval(135, 102, 198, 121, 0xfffafaf2);
    oval(135, 102, 180, 105, 0xffe1dec5);
    for (int i = 0; i < 11; i++) {
      oval(
        100 + math.sin(i * 2) * 31,
        93 + math.cos(i * 3) * 28,
        64,
        34,
        [0xff4a9956, 0xff90bd50, 0xffbddb66][i % 3],
        i * .84,
      );
    }
    for (int i = 0; i < 5; i++) {
      oval(165 + i * 9, 79 + i * 5, 32, 60, 0xffea825b, .55);
      line(159 + i * 9, 62 + i * 5, 173 + i * 9, 92 + i * 5, 3, 0xffffc497);
    }
    for (final p in [
      const Offset(74, 109),
      const Offset(98, 118),
      const Offset(81, 85),
    ]) {
      oval(p.dx, p.dy, 27, 26, 0xffe64b37);
      oval(p.dx - 5, p.dy - 5, 8, 5, 0xffffb59c, -.6);
    }
    for (int i = 0; i < 5; i++) {
      oval(150 + i * 10, 135 - i * 4, 24, 38, 0xff507741, -.4);
      oval(151 + i * 10, 133 - i * 4, 21, 34, 0xffcbe575, -.4);
    }
    oval(126, 88, 67, 59, 0xfffffbea, .3);
    oval(126, 88, 35, 35, 0xffffb32e);
    oval(119, 81, 10, 6, 0xffffda7e, -.7);
    oval(135, 107, 198, 121, 0x00000000);
    for (int i = 0; i < 18; i++) {
      oval(
        100 + math.cos(i * 2.6) * 25,
        133 + math.sin(i * 7) * 8,
        6,
        3,
        0xfffff3ca,
        i * .6,
      );
    }
    for (final p in [
      const Offset(80, 21),
      const Offset(254, 96),
      const Offset(27, 130),
    ]) {
      line(p.dx - 5, p.dy, p.dx + 5, p.dy, 2, 0xff4d9869);
      line(p.dx, p.dy - 5, p.dx, p.dy + 5, 2, 0xff4d9869);
    }
  }

  @override
  bool shouldRepaint(Bowl oldDelegate) => false;
}
