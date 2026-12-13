import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 홈 상단 배너용 따뜻한 한 끼 밥그릇 일러스트
class WarmMealIllustration extends StatelessWidget {
  final double size;

  const WarmMealIllustration({super.key, this.size = 86});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _WarmMealPainter()),
    );
  }
}

/// 집밥 카드용 뚜껑 있는 냄비와 따뜻한 김 일러스트
class HomeCookIllustration extends StatelessWidget {
  final double width;
  final double height;

  const HomeCookIllustration({super.key, this.width = 96, this.height = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _HomeCookPainter()),
    );
  }
}

/// 배달 카드용 크라프트 포장 가방과 음식 용기 일러스트
class DeliveryBagIllustration extends StatelessWidget {
  final double width;
  final double height;

  const DeliveryBagIllustration({super.key, this.width = 96, this.height = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _DeliveryBagPainter()),
    );
  }
}

class _WarmMealPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 배경과 자연스럽게 어우러지는 은은한 원형 오라
    final auraPaint = Paint()
      ..color = AppTheme.accentGold.withValues(alpha: 0.16);
    canvas.drawCircle(Offset(w * 0.52, h * 0.54), w * 0.43, auraPaint);

    // 은은한 김 (3가닥)
    final steamPaint = Paint()
      ..color = AppTheme.primaryOlive.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (final dx in [0.36, 0.50, 0.64]) {
      final path = Path()
        ..moveTo(w * dx, h * 0.34)
        ..quadraticBezierTo(
          w * (dx - 0.04),
          h * 0.25,
          w * (dx + 0.02),
          h * 0.18,
        )
        ..quadraticBezierTo(w * (dx + 0.05), h * 0.12, w * dx, h * 0.07);
      canvas.drawPath(path, steamPaint);
    }

    // 그릇 아래 은은한 그림자
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.85),
        width: w * 0.56,
        height: h * 0.10,
      ),
      Paint()..color = AppTheme.primaryOliveDark.withValues(alpha: 0.12),
    );

    // 따뜻한 밥과 반찬 토핑 (머스타드/올리브/베이지)
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.55),
        width: w * 0.54,
        height: h * 0.28,
      ),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFFAF6EC),
    );

    // 반찬 포인트 (머스타드 달걀/올리브 채소)
    canvas.drawCircle(
      Offset(w * 0.40, h * 0.49),
      w * 0.075,
      Paint()..color = AppTheme.accentGold,
    );
    canvas.drawCircle(
      Offset(w * 0.57, h * 0.48),
      w * 0.065,
      Paint()..color = AppTheme.primaryOlive,
    );
    canvas.drawCircle(
      Offset(w * 0.48, h * 0.45),
      w * 0.045,
      Paint()..color = const Color(0xFF8FA676),
    );

    // 둥근 도자기 밥그릇 몸통
    final bowlPath = Path()
      ..moveTo(w * 0.19, h * 0.54)
      ..quadraticBezierTo(w * 0.20, h * 0.82, w * 0.50, h * 0.82)
      ..quadraticBezierTo(w * 0.80, h * 0.82, w * 0.81, h * 0.54)
      ..close();
    canvas.drawPath(bowlPath, Paint()..color = AppTheme.primaryOlive);

    // 그릇 림(입구) 라인과 은은한 하이라이트
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.17, h * 0.51, w * 0.66, h * 0.07),
        const Radius.circular(6),
      ),
      Paint()..color = AppTheme.primaryOliveDark,
    );

    // 그릇 받침 굽
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.37, h * 0.80, w * 0.26, h * 0.055),
        const Radius.circular(4),
      ),
      Paint()..color = AppTheme.primaryOliveDark,
    );

    // 우측 대각선 젓가락 포인트
    final chopstickPaint = Paint()
      ..color = AppTheme.accentGold
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.64, h * 0.43),
      Offset(w * 0.86, h * 0.28),
      chopstickPaint,
    );
    canvas.drawLine(
      Offset(w * 0.67, h * 0.47),
      Offset(w * 0.89, h * 0.33),
      chopstickPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HomeCookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 은은한 배경 원
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.56),
      h * 0.42,
      Paint()..color = AppTheme.selectedSurface.withValues(alpha: 0.9),
    );

    // 바닥 그림자
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.86),
        width: w * 0.58,
        height: h * 0.11,
      ),
      Paint()..color = AppTheme.primaryOliveDark.withValues(alpha: 0.13),
    );

    // 따뜻한 김
    final steamPaint = Paint()
      ..color = AppTheme.primaryOlive.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (final dx in [0.40, 0.52, 0.63]) {
      final steam = Path()
        ..moveTo(w * dx, h * 0.28)
        ..quadraticBezierTo(w * (dx - 0.04), h * 0.19, w * dx, h * 0.10);
      canvas.drawPath(steam, steamPaint);
    }

    // 양쪽 냄비 손잡이
    final handlePaint = Paint()
      ..color = AppTheme.primaryOliveDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.14, h * 0.52, w * 0.12, h * 0.14),
      math.pi * 0.5,
      math.pi,
      false,
      handlePaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.74, h * 0.52, w * 0.12, h * 0.14),
      -math.pi * 0.5,
      math.pi,
      false,
      handlePaint,
    );

    // 냄비 몸통 (올리브 그린 + 은은한 크림 하이라이트)
    final potRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.22, h * 0.48, w * 0.56, h * 0.34),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );
    canvas.drawRRect(potRect, Paint()..color = AppTheme.primaryOlive);

    // 냄비 하이라이트
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.27, h * 0.54, w * 0.06, h * 0.19),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFAF6EC).withValues(alpha: 0.28),
    );

    // 냄비 뚜껑 (크림/세이지 톤)
    final lidPath = Path()
      ..moveTo(w * 0.20, h * 0.48)
      ..quadraticBezierTo(w * 0.25, h * 0.34, w * 0.50, h * 0.34)
      ..quadraticBezierTo(w * 0.75, h * 0.34, w * 0.80, h * 0.48)
      ..close();
    canvas.drawPath(lidPath, Paint()..color = const Color(0xFFFAF6EC));
    canvas.drawPath(
      lidPath,
      Paint()
        ..color = AppTheme.primaryOliveDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 뚜껑 꼭지 손잡이
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.31),
          width: w * 0.12,
          height: h * 0.07,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = AppTheme.primaryOliveDark,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DeliveryBagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 은은한 배경 원
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.56),
      h * 0.42,
      Paint()..color = const Color(0xFFF3EBD8),
    );

    // 바닥 그림자
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.86),
        width: w * 0.56,
        height: h * 0.11,
      ),
      Paint()..color = AppTheme.primaryOliveDark.withValues(alpha: 0.13),
    );

    // 크라프트 포장 가방 손잡이
    final handlePaint = Paint()
      ..color = const Color(0xFFB58242)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.43, h * 0.29),
        width: w * 0.20,
        height: h * 0.18,
      ),
      math.pi,
      math.pi,
      false,
      handlePaint,
    );

    // 크라프트 포장 가방 몸통 (베이지/머스타드)
    final bagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.29, w * 0.38, h * 0.53),
      const Radius.circular(9),
    );
    canvas.drawRRect(bagRect, Paint()..color = const Color(0xFFE7C58B));

    // 가방 상단 접힌 부분
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.23, h * 0.28, w * 0.40, h * 0.11),
        const Radius.circular(6),
      ),
      Paint()..color = AppTheme.accentGold,
    );

    // 가방 중앙 올리브 씰(라벨)
    canvas.drawCircle(
      Offset(w * 0.43, h * 0.56),
      w * 0.085,
      Paint()..color = AppTheme.primaryOlive,
    );
    canvas.drawCircle(
      Offset(w * 0.43, h * 0.56),
      w * 0.04,
      Paint()..color = const Color(0xFFFAF6EC),
    );

    // 앞쪽에 놓인 테이크아웃 음식 포장 용기 (올리브 뚜껑 + 베이지 용기)
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.49, h * 0.55, w * 0.30, h * 0.27),
      const Radius.circular(8),
    );
    canvas.drawRRect(boxRect, Paint()..color = const Color(0xFFFAF6EC));
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = AppTheme.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.48, h * 0.52, w * 0.32, h * 0.09),
        const Radius.circular(5),
      ),
      Paint()..color = AppTheme.primaryOlive,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
