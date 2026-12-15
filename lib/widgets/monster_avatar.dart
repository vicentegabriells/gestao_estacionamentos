import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';

/// Componente para renderizar avatares de monstrinhos estilizados
/// com a paleta de cores do AppColors.
class MonsterAvatar extends StatelessWidget {
  final String monsterId;
  final double size;
  final bool showBackground;

  const MonsterAvatar({
    super.key,
    required this.monsterId,
    this.size = 100,
    this.showBackground = true,
  });

  /// Lista com os 6 identificadores de monstrinhos disponíveis
  static const List<String> presetMonsterIds = [
    'monster_1',
    'monster_2',
    'monster_3',
    'monster_4',
    'monster_5',
    'monster_6',
  ];

  /// Nomes e descrições dos 6 monstrinhos
  static const Map<String, String> monsterNames = {
    'monster_1': 'Zog (Ciclope)',
    'monster_2': 'Tork (Chifres)',
    'monster_3': 'Specter (3 Olhos)',
    'monster_4': 'Grom (Robusto)',
    'monster_5': 'Pip (Estelar)',
    'monster_6': 'Spike (Dragão)',
  };

  /// Verifica se o valor fornecido representa um monstrinho
  static bool isMonster(String? value) {
    if (value == null || value.isEmpty) return false;
    final lower = value.toLowerCase().trim();
    if (presetMonsterIds.contains(lower)) return true;
    if (lower.startsWith('monster_') || lower.startsWith('monster:')) return true;
    return false;
  }

  /// Extrai o índice do monstrinho (1 a 6)
  static int getMonsterIndex(String? value) {
    if (value == null) return 1;
    final lower = value.toLowerCase().trim();
    if (lower == 'monster_1' || lower == 'monster:1') return 1;
    if (lower == 'monster_2' || lower == 'monster:2') return 2;
    if (lower == 'monster_3' || lower == 'monster:3') return 3;
    if (lower == 'monster_4' || lower == 'monster:4') return 4;
    if (lower == 'monster_5' || lower == 'monster:5') return 5;
    if (lower == 'monster_6' || lower == 'monster:6') return 6;

    final match = RegExp(r'monster[:_]?(\d+)').firstMatch(lower);
    if (match != null) {
      final num = int.tryParse(match.group(1) ?? '1') ?? 1;
      if (num >= 1 && num <= 6) return num;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final index = getMonsterIndex(monsterId);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: MonsterPainter(
          monsterIndex: index,
          showBackground: showBackground,
        ),
      ),
    );
  }
}

/// CustomPainter para desenhar os 6 monstrinhos em gráficos vetoriais de alta fidelidade
class MonsterPainter extends CustomPainter {
  final int monsterIndex;
  final bool showBackground;

  const MonsterPainter({
    required this.monsterIndex,
    this.showBackground = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // Normaliza para espaço de coordenadas 100 x 100
    canvas.scale(size.width / 100, size.height / 100);

    // Fundo circular estético
    if (showBackground) {
      _paintBackground(canvas);
    }

    // Desenha o monstrinho correspondente
    switch (monsterIndex) {
      case 1:
        _paintMonster1Zog(canvas);
        break;
      case 2:
        _paintMonster2Tork(canvas);
        break;
      case 3:
        _paintMonster3Specter(canvas);
        break;
      case 4:
        _paintMonster4Grom(canvas);
        break;
      case 5:
        _paintMonster5Pip(canvas);
        break;
      case 6:
        _paintMonster6Spike(canvas);
        break;
      default:
        _paintMonster1Zog(canvas);
    }

    canvas.restore();
  }

  void _paintBackground(Canvas canvas) {
    final bgPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.2, -0.3),
        radius: 0.9,
        colors: [
          AppColors.darkDeepest,
          AppColors.surface,
          AppColors.background,
        ],
        stops: const [0.0, 0.65, 1.0],
      ).createShader(const Rect.fromLTWH(0, 0, 100, 100));

    canvas.drawCircle(const Offset(50, 50), 49, bgPaint);

    final borderPaint = Paint()
      ..color = AppColors.primaryDarkest.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(const Offset(50, 50), 48.5, borderPaint);
  }

  // =========================================================================
  // MONSTRO 1: ZOG - O Ciclope Alegre com Antenas e Esferas Luminosas
  // =========================================================================
  void _paintMonster1Zog(Canvas canvas) {
    // 1. Antenas
    final antennaPaint = Paint()
      ..color = AppColors.primaryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final leftAntenna = Path()
      ..moveTo(40, 30)
      ..quadraticBezierTo(32, 18, 28, 14);
    canvas.drawPath(leftAntenna, antennaPaint);

    final rightAntenna = Path()
      ..moveTo(60, 30)
      ..quadraticBezierTo(68, 18, 72, 14);
    canvas.drawPath(rightAntenna, antennaPaint);

    // Bolinhas das antenas
    final orbPaint = Paint()..color = AppColors.primaryLight;
    canvas.drawCircle(const Offset(28, 14), 4.5, orbPaint);
    canvas.drawCircle(const Offset(72, 14), 4.5, orbPaint);

    final orbGlow = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(27, 13), 1.6, orbGlow);
    canvas.drawCircle(const Offset(71, 13), 1.6, orbGlow);

    // 2. Corpo fofinho arredondado
    final bodyRect = const Rect.fromLTWH(18, 24, 64, 62);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primaryLight,
          AppColors.primary,
          AppColors.primaryDarker,
        ],
      ).createShader(bodyRect);

    final bodyRRect = RRect.fromRectAndRadius(bodyRect, const Radius.circular(30));
    canvas.drawRRect(bodyRRect, bodyPaint);

    // Sombra inferior do corpo
    final shadowPaint = Paint()..color = AppColors.primaryDarkest.withValues(alpha: 0.4);
    canvas.drawOval(const Rect.fromLTWH(26, 74, 48, 10), shadowPaint);

    // 3. Olho central gigante (Ciclope)
    final eyeWhite = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(50, 48), 16, eyeWhite);

    final eyeBorder = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(const Offset(50, 48), 16, eyeBorder);

    // Íris
    final irisPaint = Paint()..color = AppColors.primaryDarkest;
    canvas.drawCircle(const Offset(50, 49), 10, irisPaint);

    // Pupila
    final pupilPaint = Paint()..color = AppColors.background;
    canvas.drawCircle(const Offset(50, 49), 6.5, pupilPaint);

    // Brilhos nos olhos
    final glintPaint = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(47, 45), 3.2, glintPaint);
    canvas.drawCircle(const Offset(53, 52), 1.6, glintPaint);

    // 4. Bochechas coradas
    final blushPaint = Paint()..color = AppColors.primaryDark.withValues(alpha: 0.5);
    canvas.drawOval(const Rect.fromLTWH(24, 60, 9, 6), blushPaint);
    canvas.drawOval(const Rect.fromLTWH(67, 60, 9, 6), blushPaint);

    // 5. Boquinha alegre e dente
    final mouthPath = Path()
      ..moveTo(43, 67)
      ..quadraticBezierTo(50, 77, 57, 67)
      ..close();
    final mouthPaint = Paint()..color = AppColors.darkDeepest;
    canvas.drawPath(mouthPath, mouthPaint);

    // Linguinha
    final tonguePath = Path()
      ..moveTo(46, 73)
      ..quadraticBezierTo(50, 78, 54, 73)
      ..close();
    final tonguePaint = Paint()..color = AppColors.primaryLight;
    canvas.drawPath(tonguePath, tonguePaint);

    // Dentinho
    final toothPath = Path()
      ..moveTo(47, 67)
      ..lineTo(50, 71)
      ..lineTo(53, 67)
      ..close();
    final toothPaint = Paint()..color = AppColors.textLight;
    canvas.drawPath(toothPath, toothPaint);
  }

  // =========================================================================
  // MONSTRO 2: TORK - O Chifrudo com Presas e Sorriso Maroto
  // =========================================================================
  void _paintMonster2Tork(Canvas canvas) {
    // 1. Chifres curvos
    final hornPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [AppColors.primary, AppColors.primaryLight],
      ).createShader(const Rect.fromLTWH(10, 14, 80, 30));

    final leftHorn = Path()
      ..moveTo(30, 38)
      ..cubicTo(20, 34, 12, 22, 16, 15)
      ..cubicTo(22, 17, 32, 26, 36, 30)
      ..close();
    canvas.drawPath(leftHorn, hornPaint);

    final rightHorn = Path()
      ..moveTo(70, 38)
      ..cubicTo(80, 34, 88, 22, 84, 15)
      ..cubicTo(78, 17, 68, 26, 64, 30)
      ..close();
    canvas.drawPath(rightHorn, hornPaint);

    // Anéis nos chifres
    final ringPaint = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(21, 24), const Offset(27, 28), ringPaint);
    canvas.drawLine(const Offset(79, 24), const Offset(73, 28), ringPaint);

    // 2. Corpo em formato de gota/pera
    final bodyPath = Path()
      ..moveTo(50, 24)
      ..cubicTo(32, 24, 20, 42, 20, 60)
      ..cubicTo(20, 78, 34, 86, 50, 86)
      ..cubicTo(66, 86, 80, 78, 80, 60)
      ..cubicTo(80, 42, 68, 24, 50, 24)
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primary, AppColors.primaryDark, AppColors.primaryDarker],
      ).createShader(const Rect.fromLTWH(20, 24, 60, 62));
    canvas.drawPath(bodyPath, bodyPaint);

    // Pintas na testa
    final spotPaint = Paint()..color = AppColors.primaryLight.withValues(alpha: 0.8);
    canvas.drawCircle(const Offset(50, 30), 2.8, spotPaint);
    canvas.drawCircle(const Offset(43, 34), 2.0, spotPaint);
    canvas.drawCircle(const Offset(57, 34), 2.0, spotPaint);

    // 3. Sobrancelhas expressivas
    final browPaint = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(32, 39), const Offset(44, 42), browPaint);
    canvas.drawLine(const Offset(68, 39), const Offset(56, 42), browPaint);

    // 4. Dois olhos curiosos
    final eyePaint = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(38, 48), 8.5, eyePaint);
    canvas.drawCircle(const Offset(62, 48), 8.5, eyePaint);

    final eyePupil = Paint()..color = AppColors.background;
    canvas.drawCircle(const Offset(40, 48), 4.5, eyePupil);
    canvas.drawCircle(const Offset(60, 48), 4.5, eyePupil);

    final glint = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(38, 46), 2.0, glint);
    canvas.drawCircle(const Offset(58, 46), 2.0, glint);

    // 5. Boca marota com presas apontando para cima
    final mouthStroke = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final mouth = Path()
      ..moveTo(37, 65)
      ..quadraticBezierTo(50, 73, 63, 65);
    canvas.drawPath(mouth, mouthStroke);

    // Presas pontudas brancas apontando para cima
    final fangPaint = Paint()..color = AppColors.textLight;
    final leftFang = Path()
      ..moveTo(40, 67)
      ..lineTo(42.5, 61)
      ..lineTo(45, 68)
      ..close();
    canvas.drawPath(leftFang, fangPaint);

    final rightFang = Path()
      ..moveTo(55, 68)
      ..lineTo(57.5, 61)
      ..lineTo(60, 67)
      ..close();
    canvas.drawPath(rightFang, fangPaint);
  }

  // =========================================================================
  // MONSTRO 3: SPECTER - O Místico de 3 Olhos com Orelhas de Elfo
  // =========================================================================
  void _paintMonster3Specter(Canvas canvas) {
    // 1. Orelhas de elfo pontudinhas nas laterais
    final earPaint = Paint()..color = AppColors.primary;
    final leftEar = Path()
      ..moveTo(26, 50)
      ..quadraticBezierTo(14, 46, 6, 43)
      ..quadraticBezierTo(16, 56, 26, 60)
      ..close();
    canvas.drawPath(leftEar, earPaint);

    final rightEar = Path()
      ..moveTo(74, 50)
      ..quadraticBezierTo(86, 46, 94, 43)
      ..quadraticBezierTo(84, 56, 74, 60)
      ..close();
    canvas.drawPath(rightEar, earPaint);

    // Interior das orelhas
    final innerEarPaint = Paint()..color = AppColors.primaryDarkest;
    final leftInnerEar = Path()
      ..moveTo(24, 51)
      ..quadraticBezierTo(16, 48, 10, 46)
      ..quadraticBezierTo(18, 54, 24, 57)
      ..close();
    canvas.drawPath(leftInnerEar, innerEarPaint);

    final rightInnerEar = Path()
      ..moveTo(76, 51)
      ..quadraticBezierTo(84, 48, 90, 46)
      ..quadraticBezierTo(82, 54, 76, 57)
      ..close();
    canvas.drawPath(rightInnerEar, innerEarPaint);

    // 2. Corpo em domo suave místico
    final bodyPath = Path()
      ..moveTo(50, 18)
      ..cubicTo(30, 18, 22, 38, 22, 58)
      ..cubicTo(22, 78, 34, 85, 50, 85)
      ..cubicTo(66, 85, 78, 78, 78, 58)
      ..cubicTo(78, 38, 70, 18, 50, 18)
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primaryLight, AppColors.primary, AppColors.primaryDark],
      ).createShader(const Rect.fromLTWH(22, 18, 56, 67));
    canvas.drawPath(bodyPath, bodyPaint);

    // Barriguinha sutil
    final bellyPaint = Paint()..color = AppColors.textLightest.withValues(alpha: 0.2);
    canvas.drawOval(const Rect.fromLTWH(34, 62, 32, 18), bellyPaint);

    // 3. Três Olhos Místicos
    void drawMysticEye(double cx, double cy, double radius, bool isTop) {
      final whitePaint = Paint()..color = AppColors.textLight;
      canvas.drawCircle(Offset(cx, cy), radius, whitePaint);

      final ringPaint = Paint()
        ..color = AppColors.primaryDarkest
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(Offset(cx, cy), radius, ringPaint);

      if (isTop) {
        // Pupila mística vertical
        final slitPaint = Paint()..color = AppColors.primaryDarkest;
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 3.5, height: radius * 1.5), slitPaint);
        final pupilDot = Paint()..color = AppColors.textLightest;
        canvas.drawCircle(Offset(cx, cy), 1.3, pupilDot);
      } else {
        final irisPaint = Paint()..color = AppColors.primaryDarkest;
        canvas.drawCircle(Offset(cx, cy), radius * 0.6, irisPaint);
        final glint = Paint()..color = AppColors.textLight;
        canvas.drawCircle(Offset(cx - 1.8, cy - 1.8), radius * 0.28, glint);
      }
    }

    // Olho 1 (Topo Central)
    drawMysticEye(50, 34, 7.5, true);
    // Olho 2 (Esquerdo Inferior)
    drawMysticEye(37, 49, 7.5, false);
    // Olho 3 (Direito Inferior)
    drawMysticEye(63, 49, 7.5, false);

    // 4. Bochechinhas
    final blush = Paint()..color = AppColors.primaryDark.withValues(alpha: 0.5);
    canvas.drawCircle(const Offset(29, 58), 4.0, blush);
    canvas.drawCircle(const Offset(71, 58), 4.0, blush);

    // 5. Boquinha surpresa fofa
    final mouthPaint = Paint()..color = AppColors.primaryDarkest;
    canvas.drawCircle(const Offset(50, 68), 4.2, mouthPaint);
    final mouthLight = Paint()..color = AppColors.textLightest;
    canvas.drawCircle(const Offset(50, 67.5), 1.5, mouthLight);
  }

  // =========================================================================
  // MONSTRO 4: GROM - O Robusto Squircle com Crista de Espinhos e Placa
  // =========================================================================
  void _paintMonster4Grom(Canvas canvas) {
    // 1. Crista de 3 espinhos robustos no topo
    final crestCenter = Path()
      ..moveTo(43, 26)
      ..lineTo(50, 12)
      ..lineTo(57, 26)
      ..close();
    final crestPaintCenter = Paint()..color = AppColors.primaryLight;
    canvas.drawPath(crestCenter, crestPaintCenter);

    final crestLeft = Path()
      ..moveTo(31, 28)
      ..lineTo(36, 17)
      ..lineTo(42, 27)
      ..close();
    final crestPaintLeft = Paint()..color = AppColors.primary;
    canvas.drawPath(crestLeft, crestPaintLeft);

    final crestRight = Path()
      ..moveTo(58, 27)
      ..lineTo(64, 17)
      ..lineTo(69, 28)
      ..close();
    final crestPaintRight = Paint()..color = AppColors.primary;
    canvas.drawPath(crestRight, crestPaintRight);

    // 2. Corpo Squircle (Retângulo bem arredondado)
    final bodyRect = const Rect.fromLTWH(18, 24, 64, 58);
    final bodyRRect = RRect.fromRectAndRadius(bodyRect, const Radius.circular(22));

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primaryDark, AppColors.primaryDarker, AppColors.darkDeepest],
      ).createShader(bodyRect);
    canvas.drawRRect(bodyRRect, bodyPaint);

    final bodyBorder = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(bodyRRect, bodyBorder);

    // 3. Placa peitoral / Barriga reforçada
    final chestRect = const Rect.fromLTWH(30, 56, 40, 22);
    final chestRRect = RRect.fromRectAndRadius(chestRect, const Radius.circular(10));
    final chestPaint = Paint()..color = AppColors.primaryDarkest;
    canvas.drawRRect(chestRRect, chestPaint);

    // Linhas da placa peitoral
    final linePaint = Paint()
      ..color = AppColors.primaryDarker
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawLine(const Offset(34, 63), const Offset(66, 63), linePaint);
    canvas.drawLine(const Offset(34, 70), const Offset(66, 70), linePaint);

    // 4. Sobrancelhas retas e fortes
    final browPaint = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(const Offset(28, 36), const Offset(44, 38), browPaint);
    canvas.drawLine(const Offset(72, 36), const Offset(56, 38), browPaint);

    // 5. Olhos semicerrados (amigáveis e confiantes)
    final eyePaint = Paint()..color = AppColors.textLight;
    final leftEye = Path()
      ..moveTo(30, 40)
      ..lineTo(44, 40)
      ..arcToPoint(const Offset(30, 40), radius: const Radius.circular(7), clockwise: false);
    canvas.drawPath(leftEye, eyePaint);

    final rightEye = Path()
      ..moveTo(56, 40)
      ..lineTo(70, 40)
      ..arcToPoint(const Offset(56, 40), radius: const Radius.circular(7), clockwise: false);
    canvas.drawPath(rightEye, eyePaint);

    // Pupilas
    final pupilPaint = Paint()..color = AppColors.background;
    canvas.drawCircle(const Offset(37, 42), 3.2, pupilPaint);
    canvas.drawCircle(const Offset(63, 42), 3.2, pupilPaint);

    final glint = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(36, 41), 1.2, glint);
    canvas.drawCircle(const Offset(62, 41), 1.2, glint);

    // 6. Boca & Presa inferior única
    final mouthStroke = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(38, 51), const Offset(62, 51), mouthStroke);

    // Dente pontudo apontando para cima
    final tooth = Path()
      ..moveTo(42, 52)
      ..lineTo(44.5, 47)
      ..lineTo(47, 52)
      ..close();
    final toothPaint = Paint()..color = AppColors.textLight;
    canvas.drawPath(tooth, toothPaint);
  }

  // =========================================================================
  // MONSTRO 5: PIP - O Fantasminha / Polvinho Estelar Flutuante Kawaii
  // =========================================================================
  void _paintMonster5Pip(Canvas canvas) {
    // 1. Antena com Estrela de 4 pontas
    final rodPaint = Paint()
      ..color = AppColors.primaryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(50, 24), const Offset(50, 16), rodPaint);

    // Estrela de 4 pontas
    final starPath = Path()
      ..moveTo(50, 9)
      ..quadraticBezierTo(50, 14, 55, 14)
      ..quadraticBezierTo(50, 14, 50, 19)
      ..quadraticBezierTo(50, 14, 45, 14)
      ..quadraticBezierTo(50, 14, 50, 9)
      ..close();
    final starPaint = Paint()..color = AppColors.primaryLight;
    canvas.drawPath(starPath, starPaint);

    final starDot = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(50, 14), 1.5, starDot);

    // 2. Asinhas laterais translúcidas
    final wingPaint = Paint()..color = AppColors.primary.withValues(alpha: 0.85);
    canvas.save();
    canvas.translate(16, 52);
    canvas.rotate(-0.25);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 8), wingPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(84, 52);
    canvas.rotate(0.25);
    canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 8), wingPaint);
    canvas.restore();

    // 3. Corpo fluído com ondulações na base
    final bodyPath = Path()
      ..moveTo(22, 60)
      ..cubicTo(22, 32, 34, 22, 50, 22)
      ..cubicTo(66, 22, 78, 32, 78, 60)
      ..lineTo(78, 68)
      // Ondinhas fofas na base
      ..quadraticBezierTo(72, 79, 65, 70)
      ..quadraticBezierTo(57, 81, 50, 71)
      ..quadraticBezierTo(43, 81, 35, 70)
      ..quadraticBezierTo(28, 79, 22, 68)
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.textLight, AppColors.textLightest, AppColors.textMuted],
      ).createShader(const Rect.fromLTWH(22, 22, 56, 60));
    canvas.drawPath(bodyPath, bodyPaint);

    // 4. Olhos grandes Anime Kawaii
    final eyePaint = Paint()..color = AppColors.darkDeepest;
    canvas.drawOval(const Rect.fromLTWH(33, 40, 10, 14), eyePaint);
    canvas.drawOval(const Rect.fromLTWH(57, 40, 10, 14), eyePaint);

    // Brilhos Kawaii estelares
    final glintBig = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(36.5, 44), 2.8, glintBig);
    canvas.drawCircle(const Offset(60.5, 44), 2.8, glintBig);

    final glintSmall = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(39.5, 50), 1.5, glintSmall);
    canvas.drawCircle(const Offset(63.5, 50), 1.5, glintSmall);

    // 5. Bochechinhas
    final blush = Paint()..color = AppColors.primary.withValues(alpha: 0.6);
    canvas.drawOval(const Rect.fromLTWH(25, 50, 7, 5), blush);
    canvas.drawOval(const Rect.fromLTWH(68, 50, 7, 5), blush);

    // 6. Boquinha de gatinho :3
    final mouthPaint = Paint()
      ..color = AppColors.primaryDarker
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final mouth = Path()
      ..moveTo(46, 52)
      ..quadraticBezierTo(48.5, 55, 50, 53)
      ..quadraticBezierTo(51.5, 55, 54, 52);
    canvas.drawPath(mouth, mouthPaint);
  }

  // =========================================================================
  // MONSTRO 6: SPIKE - O Dinossauro / Dragãozinho Espinhoso
  // =========================================================================
  void _paintMonster6Spike(Canvas canvas) {
    // 1. Crista de escamas de dragão no topo da cabeça
    void drawSpine(double x1, double y1, double tipX, double tipY, double x2, double y2) {
      final spinePath = Path()
        ..moveTo(x1, y1)
        ..lineTo(tipX, tipY)
        ..lineTo(x2, y2)
        ..close();
      final spinePaint = Paint()..color = AppColors.primaryLight;
      canvas.drawPath(spinePath, spinePaint);

      final spineBorder = Paint()
        ..color = AppColors.primaryDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawPath(spinePath, spineBorder);
    }

    drawSpine(30, 27, 25, 16, 37, 21);
    drawSpine(39, 20, 37, 10, 48, 17);
    drawSpine(50, 17, 52, 9, 59, 19);
    drawSpine(61, 20, 68, 14, 70, 27);

    // 2. Cabeça e corpo arredondados de réptil
    final bodyPath = Path()
      ..moveTo(50, 20)
      ..cubicTo(28, 20, 20, 36, 20, 56)
      ..cubicTo(20, 76, 32, 85, 50, 85)
      ..cubicTo(68, 85, 80, 76, 80, 56)
      ..cubicTo(80, 36, 72, 20, 50, 20)
      ..close();

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primaryDarker, AppColors.primaryDarkest],
      ).createShader(const Rect.fromLTWH(20, 20, 60, 65));
    canvas.drawPath(bodyPath, bodyPaint);

    // Peito / Papo contrastante
    final chestRect = const Rect.fromLTWH(36, 58, 28, 26);
    final chestRRect = RRect.fromRectAndRadius(chestRect, const Radius.circular(14));
    final chestPaint = Paint()..color = AppColors.primary;
    canvas.drawRRect(chestRRect, chestPaint);

    // Listras no peitoral
    final chestLine = Paint()
      ..color = AppColors.primaryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawLine(const Offset(40, 66), const Offset(60, 66), chestLine);
    canvas.drawLine(const Offset(41, 74), const Offset(59, 74), chestLine);

    // 3. Olhos de dinossauro amigável
    final eyePaint = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(37, 43), 8.5, eyePaint);
    canvas.drawCircle(const Offset(63, 43), 8.5, eyePaint);

    final eyeBorder = Paint()
      ..color = AppColors.primaryDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(const Offset(37, 43), 8.5, eyeBorder);
    canvas.drawCircle(const Offset(63, 43), 8.5, eyeBorder);

    // Pupilas verticais fofas
    final pupilPaint = Paint()..color = AppColors.background;
    canvas.drawOval(const Rect.fromLTWH(34.5, 38.5, 5, 9), pupilPaint);
    canvas.drawOval(const Rect.fromLTWH(60.5, 38.5, 5, 9), pupilPaint);

    final glint = Paint()..color = AppColors.textLight;
    canvas.drawCircle(const Offset(36, 40), 2.0, glint);
    canvas.drawCircle(const Offset(62, 40), 2.0, glint);

    // 4. Focinho: duas narinas simpáticas
    final snoutDot = Paint()..color = AppColors.primaryDarkest;
    canvas.drawCircle(const Offset(47, 51), 1.5, snoutDot);
    canvas.drawCircle(const Offset(53, 51), 1.5, snoutDot);

    // 5. Sardinhas nas bochechas
    final spotPaint = Paint()..color = AppColors.primaryLight.withValues(alpha: 0.9);
    canvas.drawCircle(const Offset(27, 48), 1.4, spotPaint);
    canvas.drawCircle(const Offset(25, 52), 1.4, spotPaint);
    canvas.drawCircle(const Offset(73, 48), 1.4, spotPaint);
    canvas.drawCircle(const Offset(75, 52), 1.4, spotPaint);

    // 6. Sorriso dentuço com dentes serrilhados triangulares
    final mouthPath = Path()
      ..moveTo(34, 57)
      ..quadraticBezierTo(50, 65, 66, 57)
      ..close();
    final mouthPaint = Paint()..color = AppColors.darkDeepest;
    canvas.drawPath(mouthPath, mouthPaint);

    // Dentinhos serrilhados em AppColors.textLight
    final teethPath = Path()
      ..moveTo(40, 58)
      ..lineTo(43, 62)
      ..lineTo(46, 58)
      ..lineTo(49, 62)
      ..lineTo(52, 58)
      ..lineTo(55, 62)
      ..lineTo(58, 58)
      ..lineTo(60, 58);
    final teethPaint = Paint()
      ..color = AppColors.textLight
      ..style = PaintingStyle.fill;
    canvas.drawPath(teethPath, teethPaint);
  }

  @override
  bool shouldRepaint(covariant MonsterPainter oldDelegate) {
    return oldDelegate.monsterIndex != monsterIndex ||
        oldDelegate.showBackground != showBackground;
  }
}
