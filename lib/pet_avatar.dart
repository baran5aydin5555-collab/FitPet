import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Kodla çizilen, çevrimdışı çalışan 2D yol arkadaşı. Dokununca zıplar.
class PetAvatar extends StatefulWidget {
  const PetAvatar({super.key, required this.pet, this.outfit = const {}, this.animate = true});
  final String pet;
  final Set<String> outfit;
  final bool animate;

  @override
  State<PetAvatar> createState() => _PetAvatarState();
}

class _PetAvatarState extends State<PetAvatar> with TickerProviderStateMixin {
  late final _idle = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  late final _jump = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _idle.repeat();
  }

  @override
  void dispose() {
    _idle.dispose();
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Yol arkadaşın ${widget.pet}',
        child: GestureDetector(
          onTap: () => _jump.forward(from: 0),
          child: SizedBox(
            width: 220,
            height: 220,
            child: AnimatedBuilder(
              animation: Listenable.merge([_idle, _jump]),
              builder: (_, __) => CustomPaint(painter: _PetPainter(widget.pet, Set.of(widget.outfit), _idle.value, _jump.value)),
            ),
          ),
        ),
      );
}

class _PetPainter extends CustomPainter {
  _PetPainter(this.pet, this.outfit, this.t, this.jump);
  final String pet;
  final Set<String> outfit;
  final double t, jump;

  static const _ink = Color(0xFF2B2033);
  // ana renk, açık renk, kulak/kuyruk rengi
  static const _colors = <String, List<int>>{
    '🦊': [0xFFF28C38, 0xFFFFF1E0, 0xFF7A3B1D],
    '🐱': [0xFFA9A4B8, 0xFFF4F1F8, 0xFF77718A],
    '🐶': [0xFFD9A066, 0xFFFBE8CF, 0xFF8A5A36],
    '🐼': [0xFFF7F5F2, 0xFFFFFFFF, 0xFF2F2A35],
    '🐰': [0xFFEDE3F2, 0xFFFFFFFF, 0xFFF4A9C4],
    '🦁': [0xFFF2B84B, 0xFFFFEBC2, 0xFFB5651D],
    '🐯': [0xFFF59B2F, 0xFFFFF0D6, 0xFF3A2A22],
    '🦌': [0xFFC68B59, 0xFFF8E3CB, 0xFF7C5134],
    '🐻': [0xFF9C6B48, 0xFFE9C9A6, 0xFF6B452D],
    '🐨': [0xFFA7B0BC, 0xFFEEF1F5, 0xFF6F7885],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 200;
    canvas.translate((size.width - 200 * s) / 2, (size.height - 200 * s) / 2);
    canvas.scale(s);

    final c = (_colors[pet] ?? _colors['🦊']!).map(Color.new).toList();
    final main = c[0], light = c[1], dark = c[2];
    Paint f(Color color) => Paint()..color = color;
    Paint line(Color color, double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    void oval(double x, double y, double w, double h, Color color) =>
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h), f(color));
    void shape(List<double> p, Color color) {
      final path = Path()..moveTo(p[0], p[1]);
      for (var i = 2; i < p.length; i += 4) {
        path.quadraticBezierTo(p[i], p[i + 1], p[i + 2], p[i + 3]);
      }
      canvas.drawPath(path..close(), f(color));
    }
    bool has(String id) => outfit.contains(id);

    final lift = math.sin(jump * math.pi) * 14;
    final breath = math.sin(t * math.pi * 2) * 2;
    oval(100, 188, 100 - lift * 2, 12, const Color(0x33000000));
    canvas.translate(0, -lift);

    if (has('wings')) {
      for (final d in [-1.0, 1.0]) {
        shape([100, 130, 100 + d * 70, 60, 100 + d * 92, 105, 100 + d * 80, 150, 100, 150], const Color(0xFF9BE7FF));
      }
    }

    // kuyruk
    final wag = math.sin(t * math.pi * 6) * 8;
    if (pet == '🦊' || pet == '🐱' || pet == '🦁' || pet == '🐯' || pet == '🐶') {
      final tail = Path()
        ..moveTo(130, 168)
        ..quadraticBezierTo(178, 170, 166 + wag, 122);
      canvas.drawPath(tail, line(main, pet == '🦊' ? 26 : 13));
      oval(166 + wag, 122, pet == '🦊' ? 25 : 17, pet == '🦊' ? 25 : 17, pet == '🦊' ? light : dark);
    }

    oval(100, 153, 82, 66, main);
    oval(100, 162, 48, 44, light);
    oval(76, 182, 30, 16, pet == '🐼' ? dark : main);
    oval(124, 182, 30, 16, pet == '🐼' ? dark : main);

    final top = has('hoodie_purple') ? 0xFF8B5CF6
        : has('hoodie_pink') ? 0xFFFF7EB6
        : has('jersey_cyan') ? 0xFF22C7E8
        : has('sweater') ? 0xFFEBD9B4
        : null;
    if (top != null) {
      shape([66, 132, 100, 122, 134, 132, 146, 165, 134, 178, 100, 186, 66, 178, 54, 165, 66, 132], Color(top));
      canvas.drawLine(const Offset(72, 172), const Offset(128, 172), line(const Color(0x33000000), 4));
    }
    if (has('backpack')) {
      for (final x in [72.0, 128.0]) {
        canvas.drawLine(Offset(x, 130), Offset(x, 165), line(const Color(0xFF2FA37A), 9));
      }
    }

    canvas.save();
    canvas.translate(0, breath);

    // kulaklar
    for (final d in [-1.0, 1.0]) {
      final x = 100 + d * 40;
      switch (pet) {
        case '🦊' || '🐱' || '🐯':
          shape([x - 22, 68, x + d * 8, 2, x + 22, 62, x, 80, x - 22, 68], main);
          shape([x - 10, 58, x + d * 5, 24, x + 11, 55, x, 66, x - 10, 58], pet == '🐱' ? const Color(0xFFF4A9C4) : dark);
        case '🐰':
          oval(100 + d * 22, 32, 25, 66, main);
          oval(100 + d * 22, 34, 11, 46, dark);
        case '🐶':
          oval(100 + d * 54, 82, 30, 58, dark);
        case '🦌':
          final horn = line(dark, 7);
          canvas.drawLine(Offset(100 + d * 20, 52), Offset(100 + d * 34, 14), horn);
          canvas.drawLine(Offset(100 + d * 28, 32), Offset(100 + d * 48, 24), horn);
          oval(100 + d * 56, 66, 38, 20, main);
        case '🐨':
          oval(100 + d * 52, 60, 48, 48, main);
          oval(100 + d * 52, 60, 26, 26, light);
        default:
          oval(x, 50, 34, 34, pet == '🐼' ? dark : main);
      }
    }
    if (pet == '🦁') {
      for (var i = 0; i < 14; i++) {
        final a = i * math.pi / 7;
        oval(100 + math.cos(a) * 52, 90 + math.sin(a) * 46, 38, 38, dark);
      }
    }

    oval(100, 90, 108, 94, main);
    if (pet == '🦊') shape([48, 96, 80, 90, 100, 108, 120, 90, 152, 96, 140, 138, 100, 137, 60, 138, 48, 96], light);
    oval(100, 112, 52, 36, light);
    if (pet == '🐼') {
      oval(79, 88, 29, 34, dark);
      oval(121, 88, 29, 34, dark);
    }
    if (pet == '🐯') {
      for (final d in [-1.0, 1.0]) {
        for (final y in [82.0, 98.0]) {
          canvas.drawLine(Offset(100 + d * 52, y), Offset(100 + d * 38, y + 3), line(dark, 5));
        }
      }
      canvas.drawLine(const Offset(100, 46), const Offset(100, 62), line(dark, 6));
    }

    // gözler (ara sıra kırpar)
    final blink = t > .93 && t < .97;
    for (final x in [79.0, 121.0]) {
      if (blink) {
        canvas.drawLine(Offset(x - 7, 89), Offset(x + 7, 89), line(_ink, 3.5));
      } else {
        if (pet == '🐼') oval(x, 89, 18, 20, Colors.white);
        oval(x, 89, 13, 16, _ink);
        oval(x + 2.5, 85, 5, 5, Colors.white);
      }
      oval(x + (x < 100 ? -11 : 11), 106, 16, 9, const Color(0x55FF5C8A));
    }
    oval(100, 104, pet == '🐨' ? 22 : 15, pet == '🐨' ? 28 : 10, _ink);
    final mouth = Path()
      ..moveTo(88, 117)
      ..quadraticBezierTo(94, 125, 100, 116)
      ..quadraticBezierTo(106, 125, 112, 117);
    canvas.drawPath(mouth, line(_ink, 3));

    // gözlükler
    if (has('glasses_round') || has('glasses_star') || has('glasses_pixel')) {
      final frame = has('glasses_star') ? const Color(0xFFFFC42E) : _ink;
      for (final x in [79.0, 121.0]) {
        if (has('glasses_pixel')) {
          canvas.drawRect(Rect.fromLTWH(x - 17, 80, 34, 17), f(_ink));
          canvas.drawRect(Rect.fromLTWH(x - 11, 83, 6, 5), f(Colors.white));
        } else {
          canvas.drawCircle(Offset(x, 89), 16, f(frame.withValues(alpha: .18)));
          canvas.drawCircle(Offset(x, 89), 16, line(frame, 4));
        }
      }
      canvas.drawLine(const Offset(94, 87), const Offset(106, 87), line(frame, 4));
    }

    // şapkalar ve baş süsleri
    if (has('cap_basic')) {
      shape([62, 58, 68, 24, 100, 24, 132, 24, 138, 58, 100, 48, 62, 58], const Color(0xFF3B82F6));
      oval(128, 55, 48, 11, const Color(0xFF1D4ED8));
    }
    if (has('beanie_pink')) {
      shape([58, 60, 62, 16, 100, 16, 138, 16, 142, 60, 100, 46, 58, 60], const Color(0xFFFF4FA3));
      oval(100, 18, 20, 20, Colors.white);
    }
    if (has('bucket_lilac')) {
      shape([68, 54, 72, 24, 100, 24, 128, 24, 132, 54, 100, 46, 68, 54], const Color(0xFFB9A2F5));
      oval(100, 53, 100, 15, const Color(0xFF9F85E8));
    }
    if (has('crown_gold')) {
      shape([70, 52, 68, 36, 66, 18, 76, 26, 86, 34, 93, 22, 100, 10, 107, 22, 114, 34, 124, 26, 134, 18, 132, 36, 130, 52, 100, 44, 70, 52], const Color(0xFFFFC42E));
    }
    if (has('halo')) {
      canvas.drawOval(const Rect.fromLTWH(70, 8, 60, 15), line(const Color(0xFFFFE066), 6));
    }
    if (has('flower')) {
      for (var i = 0; i < 5; i++) {
        final x = 64.0 + i * 18, y = 52.0 - math.sin(i * math.pi / 4) * 10;
        oval(x, y, 17, 17, Colors.white);
        oval(x, y, 7, 7, const Color(0xFFFFC42E));
      }
    }
    if (has('bow')) {
      shape([134, 52, 112, 30, 112, 52, 112, 74, 134, 52, 156, 30, 156, 52, 156, 74, 134, 52], const Color(0xFFE11D62));
      oval(134, 52, 11, 11, const Color(0xFFFF6B9D));
    }
    canvas.restore();

    if (has('scarf_red')) {
      final red = line(const Color(0xFFDC2F45), 13);
      canvas.drawPath(Path()..moveTo(68, 130)..quadraticBezierTo(100, 148, 132, 130), red);
      canvas.drawLine(const Offset(118, 140), const Offset(124, 166), red);
    }
    if (has('necklace')) {
      canvas.drawPath(Path()..moveTo(74, 130)..quadraticBezierTo(100, 166, 126, 130), line(const Color(0xFFFFC42E), 4));
      oval(100, 149, 14, 14, const Color(0xFFFFC42E));
    }

    if (jump > 0 && jump < 1) {
      for (final x in [34.0, 166.0]) {
        final y = 80 - jump * 50;
        final heart = const Color(0xFFFF5C8A).withValues(alpha: 1 - jump);
        oval(x - 4, y, 10, 10, heart);
        oval(x + 4, y, 10, 10, heart);
        shape([x - 9, y + 2, x, y + 2, x + 9, y + 2, x + 5, y + 8, x, y + 13, x - 5, y + 8, x - 9, y + 2], heart);
      }
    }
  }

  @override
  bool shouldRepaint(_PetPainter old) =>
      old.t != t || old.jump != jump || old.pet != pet || old.outfit.length != outfit.length || !old.outfit.containsAll(outfit);
}
