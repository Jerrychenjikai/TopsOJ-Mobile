import 'dart:math';

import 'package:flutter/material.dart';

// Per-page visual theme definition for BackgroundPainter
class _PageTheme {
  final Color topColor;
  final Color bottomColor;
  final Color primaryGlow;
  final Color secondaryGlow;
  final Color accent;
  final Color secondaryAccent;
  final Alignment primaryGlowCenter;
  final Alignment secondaryGlowCenter;

  const _PageTheme({
    required this.topColor,
    required this.bottomColor,
    required this.primaryGlow,
    required this.secondaryGlow,
    required this.accent,
    required this.secondaryAccent,
    required this.primaryGlowCenter,
    required this.secondaryGlowCenter,
  });
}

// BackgroundPainter
class BackgroundPainter extends CustomPainter {
  final Animation<double> animation;
  final double scrollOffset;

  const BackgroundPainter({
    required this.animation,
    required this.scrollOffset,
  }) : super(repaint: animation);

  static const int _totalPages = 8;

  static const List<_PageTheme> _themes = [
    // 0: HeroPage — Crimson Rose & Cyan Momentum
    _PageTheme(
      topColor: Color(0xFF6B142C),
      bottomColor: Color(0xFF0E070D),
      primaryGlow: Color(0x55FF3B7F),
      secondaryGlow: Color(0x385CE1FF),
      accent: Color(0xFFFF6B9D),
      secondaryAccent: Color(0xFF89F2FF),
      primaryGlowCenter: Alignment(0.45, -0.55),
      secondaryGlowCenter: Alignment(-0.65, 0.45),
    ),
    // 1: SolverPersonaPage — Electric Indigo & Violet
    _PageTheme(
      topColor: Color(0xFF33187A),
      bottomColor: Color(0xFF0A081A),
      primaryGlow: Color(0x559B5CFF),
      secondaryGlow: Color(0x3D60A5FA),
      accent: Color(0xFFC084FC),
      secondaryAccent: Color(0xFF7DD3FC),
      primaryGlowCenter: Alignment(-0.5, -0.35),
      secondaryGlowCenter: Alignment(0.65, 0.55),
    ),
    // 2: TopPercentilePage — Deep Ocean Teal & Cyan
    _PageTheme(
      topColor: Color(0xFF0A5268),
      bottomColor: Color(0xFF061118),
      primaryGlow: Color(0x5522D3EE),
      secondaryGlow: Color(0x402DD4BF),
      accent: Color(0xFF38BDF8),
      secondaryAccent: Color(0xFF2DD4BF),
      primaryGlowCenter: Alignment(0.55, 0.25),
      secondaryGlowCenter: Alignment(-0.55, -0.45),
    ),
    // 3: MostAttemptedPage — Volcanic Amber & Ember Orange
    _PageTheme(
      topColor: Color(0xFF7A2A0E),
      bottomColor: Color(0xFF140905),
      primaryGlow: Color(0x55FB923C),
      secondaryGlow: Color(0x40FACC15),
      accent: Color(0xFFFB923C),
      secondaryAccent: Color(0xFFFDE047),
      primaryGlowCenter: Alignment(-0.45, 0.15),
      secondaryGlowCenter: Alignment(0.6, -0.4),
    ),
    // 4: RatingHighsPage — Vibrant Emerald & Jade
    _PageTheme(
      topColor: Color(0xFF0B5C41),
      bottomColor: Color(0xFF05140E),
      primaryGlow: Color(0x5534D399),
      secondaryGlow: Color(0x3DA3E635),
      accent: Color(0xFF34D399),
      secondaryAccent: Color(0xFFA3E635),
      primaryGlowCenter: Alignment(0.55, -0.25),
      secondaryGlowCenter: Alignment(-0.55, 0.55),
    ),
    // 5: ContestHighlightsPage — Royal Cobalt & Electric Sky
    _PageTheme(
      topColor: Color(0xFF163580),
      bottomColor: Color(0xFF060B1A),
      primaryGlow: Color(0x553B82F6),
      secondaryGlow: Color(0x40818CF8),
      accent: Color(0xFF60A5FA),
      secondaryAccent: Color(0xFFA5B4FC),
      primaryGlowCenter: Alignment(0.0, -0.55),
      secondaryGlowCenter: Alignment(0.65, 0.6),
    ),
    // 6: TimelinePage — Sunset Plum & Warm Coral
    _PageTheme(
      topColor: Color(0xFF6E164E),
      bottomColor: Color(0xFF130711),
      primaryGlow: Color(0x55F472B6),
      secondaryGlow: Color(0x45FDBA74),
      accent: Color(0xFFF472B6),
      secondaryAccent: Color(0xFFFDBA74),
      primaryGlowCenter: Alignment(0.6, -0.4),
      secondaryGlowCenter: Alignment(-0.6, 0.45),
    ),
    // 7: SummaryPage — Imperial Gold & Champagne
    _PageTheme(
      topColor: Color(0xFF6E4B0D),
      bottomColor: Color(0xFF120D05),
      primaryGlow: Color(0x55FBBF24),
      secondaryGlow: Color(0x40FDE68A),
      accent: Color(0xFFFBBF24),
      secondaryAccent: Color(0xFFFEF08A),
      primaryGlowCenter: Alignment(0.0, 0.0),
      secondaryGlowCenter: Alignment(-0.55, -0.5),
    ),
  ];

  // Normalized Elo/Rating trajectory coordinates (x in 0..1, y in 0..1 where 1 is highest)
  static const List<Offset> _ratingPointsNorm = [
    Offset(0.00, 0.16),
    Offset(0.11, 0.30),
    Offset(0.22, 0.23),
    Offset(0.33, 0.47),
    Offset(0.44, 0.40),
    Offset(0.56, 0.68),
    Offset(0.67, 0.60),
    Offset(0.78, 0.95), // Peak Rating summit
    Offset(0.89, 0.80),
    Offset(1.00, 0.87),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double t = animation.value; // 0.0 -> 1.0 seamless 20s cycle
    final double tau = t * 2 * pi;
    final double pageProgress =
        (scrollOffset / size.height).clamp(0.0, (_totalPages - 1).toDouble());

    // 1. Smoothly interpolated theme backdrop & ambient glows
    _paintAtmosphericBackdrop(canvas, size, pageProgress, tau);

    // 2. Subtle unified mathematical dot matrix with vertical parallax
    _paintAmbientDotMatrix(canvas, size, pageProgress);

    // 3. Per-page mathematical scenes with staggered exit-first / enter-second timing:
    //    - Outgoing page (delta in [0.0, 0.60]): plays exit animation and fades out first.
    //    - Incoming page (rawEnter in [0.40, 1.0]): starts entering and fades in after a brief handoff.
    const double exitEnd = 0.60;
    const double enterStart = 0.40;
    const double enterFadeStart = 0.38;
    const double enterFadeEnd = 0.80;

    for (int i = 0; i < _totalPages; i++) {
      final double delta = pageProgress - i;
      if (delta >= exitEnd || delta <= -(1.0 - enterFadeStart)) continue;

      final double alpha;
      final double enter;
      final double exit;
      final double parallaxY;

      if (delta >= 0.0) {
        // Settled (delta == 0) or exiting toward next page
        final double exitT = (delta / exitEnd).clamp(0.0, 1.0);
        alpha = 1.0 - _smoothstep(exitT);
        enter = 1.0;
        exit = _easeInOutCubic(exitT);
        parallaxY = -exit * size.height * 0.10;
      } else {
        // Entering from previous page (rawEnter: 0.0 -> 1.0)
        final double rawEnter = (1.0 + delta).clamp(0.0, 1.0);
        final double fadeT =
            ((rawEnter - enterFadeStart) / (enterFadeEnd - enterFadeStart))
                .clamp(0.0, 1.0);
        final double enterT =
            ((rawEnter - enterStart) / (1.0 - enterStart)).clamp(0.0, 1.0);
        alpha = _smoothstep(fadeT);
        enter = _easeOutCubic(enterT);
        exit = 0.0;
        parallaxY = (1.0 - enter) * size.height * 0.10;
      }

      if (alpha <= 0.001) continue;
      final _PageTheme theme = _themes[i];

      switch (i) {
        case 0:
          _paintHeroPolar(
            canvas,
            size,
            theme: theme,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 1:
          _paintPersonaRadar(
            canvas,
            size,
            theme: theme,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 2:
          _paintPercentileBell(
            canvas,
            size,
            theme: theme,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 3:
          _paintAttemptDampedWave(
            canvas,
            size,
            theme: theme,
            t: t,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 4:
          _paintRatingLineChart(
            canvas,
            size,
            theme: theme,
            t: t,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 5:
          _paintContestBracket(
            canvas,
            size,
            theme: theme,
            t: t,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 6:
          _paintTimelineWaves(
            canvas,
            size,
            theme: theme,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
        case 7:
          _paintSummaryLissajous(
            canvas,
            size,
            theme: theme,
            tau: tau,
            enter: enter,
            exit: exit,
            alpha: alpha,
            parallaxY: parallaxY,
          );
          break;
      }
    }
  }

  // =========================================================================
  // Shared Atmospheric Backdrop & Subtle Mathematical Grid
  // =========================================================================

  void _paintAtmosphericBackdrop(
    Canvas canvas,
    Size size,
    double pageProgress,
    double tau,
  ) {
    final Rect rect = Offset.zero & size;
    final int lower = pageProgress.floor().clamp(0, _totalPages - 1);
    final int upper = (lower + 1).clamp(0, _totalPages - 1);
    final double frac = _smoothstep((pageProgress - lower).clamp(0.0, 1.0));

    final _PageTheme from = _themes[lower];
    final _PageTheme to = _themes[upper];

    final Color topColor = Color.lerp(from.topColor, to.topColor, frac)!;
    final Color bottomColor =
        Color.lerp(from.bottomColor, to.bottomColor, frac)!;
    final Color primaryGlow =
        Color.lerp(from.primaryGlow, to.primaryGlow, frac)!;
    final Color secondaryGlow =
        Color.lerp(from.secondaryGlow, to.secondaryGlow, frac)!;

    final Alignment primaryCenter = Alignment.lerp(
      from.primaryGlowCenter,
      to.primaryGlowCenter,
      frac,
    )!;
    final Alignment secondaryCenter = Alignment.lerp(
      from.secondaryGlowCenter,
      to.secondaryGlowCenter,
      frac,
    )!;

    // Base rich gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ).createShader(rect),
    );

    // Drifting primary ambient glow
    final Alignment animatedPrimary = Alignment(
      primaryCenter.x + sin(tau) * 0.12,
      primaryCenter.y + cos(tau) * 0.08,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: animatedPrimary,
          radius: 1.05,
          colors: [primaryGlow, Colors.transparent],
          stops: const [0.0, 0.72],
        ).createShader(rect),
    );

    // Drifting secondary ambient glow
    final Alignment animatedSecondary = Alignment(
      secondaryCenter.x + cos(tau) * 0.10,
      secondaryCenter.y + sin(tau) * 0.10,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: animatedSecondary,
          radius: 0.95,
          colors: [secondaryGlow, Colors.transparent],
          stops: const [0.0, 0.68],
        ).createShader(rect),
    );
  }

  void _paintAmbientDotMatrix(Canvas canvas, Size size, double pageProgress) {
    const double spacing = 36.0;
    final double offsetY = -(pageProgress * size.height * 0.08) % spacing;
    final Paint dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;

    for (double x = spacing * 0.5; x < size.width; x += spacing) {
      for (double y = offsetY; y < size.height + spacing; y += spacing) {
        if (y < 0 || y > size.height) continue;
        canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
      }
    }
  }

  // =========================================================================
  // Page 0: HeroPage — Polar Coordinate Rings, Orbital Arcs & Spiral
  // =========================================================================

  void _paintHeroPolar(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final Offset center = Offset(size.width * 0.54, size.height * 0.45 + parallaxY);
    final double scale = 0.80 + 0.20 * enter + 0.22 * exit;
    final double maxR = min(size.width, size.height) * 0.46 * scale;

    // Subtle crosshair axes
    final Paint axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12 * alpha)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(center.dx - maxR * 1.12, center.dy),
      Offset(center.dx + maxR * 1.12, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - maxR * 1.12),
      Offset(center.dx, center.dy + maxR * 1.12),
      axisPaint,
    );

    // 4 concentric polar circles
    for (int ring = 1; ring <= 4; ring++) {
      final double ringFrac = ring / 4.0;
      final double r = maxR * ringFrac;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = (ring == 4 ? theme.accent : Colors.white)
              .withValues(alpha: (ring == 4 ? 0.30 : 0.14) * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring == 4 ? 1.6 : 1.0,
      );
    }

    // 36 degree ticks around outer polar circle
    for (int i = 0; i < 36; i++) {
      final double angle = (i / 36.0) * 2 * pi;
      final bool isMajor = i % 3 == 0;
      final double innerR = maxR - (isMajor ? 12.0 : 5.5);
      canvas.drawLine(
        Offset(center.dx + cos(angle) * innerR, center.dy + sin(angle) * innerR),
        Offset(center.dx + cos(angle) * maxR, center.dy + sin(angle) * maxR),
        Paint()
          ..color = (isMajor ? theme.secondaryAccent : Colors.white)
              .withValues(alpha: (isMajor ? 0.42 : 0.16) * alpha)
          ..strokeWidth = isMajor ? 1.6 : 1.0,
      );
    }

    // Two smoothly rotating glowing orbital arcs
    final double arcSweep1 = pi * 0.55 * enter * (1.0 - 0.5 * exit);
    final double arcSweep2 = pi * 0.40 * enter * (1.0 - 0.5 * exit);
    _drawGlowArc(
      canvas,
      center,
      maxR * 0.75,
      -pi / 2 + tau,
      arcSweep1,
      theme.accent,
      alpha * 0.85,
      strokeWidth: 2.6,
    );
    _drawGlowArc(
      canvas,
      center,
      maxR * 0.50,
      pi * 0.35 - tau * 2,
      arcSweep2,
      theme.secondaryAccent,
      alpha * 0.80,
      strokeWidth: 2.2,
    );

    // Archimedean spiral progressively unfolding
    const int spiralSamples = 110;
    final List<Offset> spiralPoints = List.generate(spiralSamples, (idx) {
      final double u = idx / (spiralSamples - 1);
      final double theta = u * 4.2 * pi + tau;
      final double r = maxR * 0.06 + maxR * 0.86 * u;
      return Offset(center.dx + cos(theta) * r, center.dy + sin(theta) * r);
    });
    final Offset? spiralTip = _drawPartialPolyline(
      canvas,
      spiralPoints,
      startFrac: exit * 0.75,
      endFrac: enter,
      color: theme.accent,
      alpha: alpha * 0.68,
      strokeWidth: 2.2,
    );
    if (spiralTip != null) {
      _drawGlowDot(canvas, spiralTip, 4.5, theme.secondaryAccent, alpha);
    }

    // 3 orbiting harmonic satellites
    final List<double> orbitRadii = [maxR * 0.25, maxR * 0.50, maxR * 0.75, maxR];
    final List<double> orbitAngles = [
      tau * 2 + 0.6,
      -tau + 2.1,
      tau + 4.0,
      -tau * 2 + 1.0,
    ];
    for (int k = 0; k < orbitRadii.length; k++) {
      final Offset pos = Offset(
        center.dx + cos(orbitAngles[k]) * orbitRadii[k],
        center.dy + sin(orbitAngles[k]) * orbitRadii[k],
      );
      _drawGlowDot(
        canvas,
        pos,
        k.isEven ? 4.2 : 3.4,
        k.isEven ? theme.secondaryAccent : theme.accent,
        alpha * 0.9,
      );
    }
  }

  // =========================================================================
  // Page 1: SolverPersonaPage — Hexagonal Radar Web & Breathing Skill Polygon
  // =========================================================================

  void _paintPersonaRadar(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final Offset center = Offset(size.width * 0.50, size.height * 0.52 + parallaxY);
    final double baseR = min(size.width, size.height) * 0.43 * (1.0 + 0.16 * exit);
    const int sides = 6;
    final double rotation =
        -pi / 2 - 0.35 * (1.0 - enter) + 0.35 * exit + sin(tau) * 0.07;

    // Outer dashed circumscribed circle slowly rotating
    _drawDashedCircle(
      canvas,
      center,
      baseR * 1.12 * (0.75 + 0.25 * enter),
      dashCount: 48,
      rotation: tau * 1.0,
      color: theme.secondaryAccent.withValues(alpha: 0.24 * alpha),
      strokeWidth: 1.4,
    );

    // 4 staggered concentric radar hexagons
    for (int ring = 1; ring <= 4; ring++) {
      final double ringDelay = (ring - 1) * 0.12;
      final double ringEnter =
          _easeOutCubic(((enter - ringDelay) / (1.0 - ringDelay)).clamp(0.0, 1.0));
      final double r = baseR * (ring / 4.0) * ringEnter;
      if (r <= 1.0) continue;

      final Path hexPath = Path();
      for (int s = 0; s < sides; s++) {
        final double a = rotation + (s * 2 * pi / sides);
        final Offset p = Offset(center.dx + cos(a) * r, center.dy + sin(a) * r);
        if (s == 0) {
          hexPath.moveTo(p.dx, p.dy);
        } else {
          hexPath.lineTo(p.dx, p.dy);
        }
      }
      hexPath.close();

      canvas.drawPath(
        hexPath,
        Paint()
          ..color = (ring == 4 ? theme.accent : Colors.white)
              .withValues(alpha: (ring == 4 ? 0.34 : 0.14) * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring == 4 ? 1.8 : 1.0,
      );
    }

    // 6 radial axes extending from center
    final double axisLen = baseR * enter;
    for (int s = 0; s < sides; s++) {
      final double a = rotation + (s * 2 * pi / sides);
      final Offset tip = Offset(
        center.dx + cos(a) * axisLen,
        center.dy + sin(a) * axisLen,
      );
      canvas.drawLine(
        center,
        tip,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.16 * alpha)
          ..strokeWidth = 1.0,
      );
      if (enter > 0.4) {
        _drawGlowDot(
          canvas,
          tip,
          2.6,
          theme.secondaryAccent,
          alpha * ((enter - 0.4) / 0.6).clamp(0.0, 1.0) * 0.65,
        );
      }
    }

    // Morphing Persona Attribute Radar Polygon
    const List<double> baseWeights = [0.88, 0.72, 0.94, 0.66, 0.84, 0.78];
    final double polyBloom =
        _easeOutCubic(((enter - 0.18) / 0.82).clamp(0.0, 1.0)) * (1.0 - 0.25 * exit);
    if (polyBloom > 0.02) {
      final Path polyPath = Path();
      final List<Offset> vertices = [];
      for (int s = 0; s < sides; s++) {
        final double a = rotation + (s * 2 * pi / sides);
        final double breathe = sin(tau * 2 + s * 1.1) * 0.06;
        final double r = baseR * (baseWeights[s] + breathe) * polyBloom;
        final Offset p = Offset(center.dx + cos(a) * r, center.dy + sin(a) * r);
        vertices.add(p);
        if (s == 0) {
          polyPath.moveTo(p.dx, p.dy);
        } else {
          polyPath.lineTo(p.dx, p.dy);
        }
      }
      polyPath.close();

      // Translucent radial fill
      canvas.drawPath(
        polyPath,
        Paint()
          ..shader = RadialGradient(
            colors: [
              theme.accent.withValues(alpha: 0.34 * alpha),
              theme.secondaryAccent.withValues(alpha: 0.10 * alpha),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: baseR))
          ..style = PaintingStyle.fill,
      );

      // Soft outer glow + crisp polygon outline
      canvas.drawPath(
        polyPath,
        Paint()
          ..color = theme.accent.withValues(alpha: 0.26 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7.0
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        polyPath,
        Paint()
          ..color = theme.accent.withValues(alpha: 0.90 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round,
      );

      for (int s = 0; s < vertices.length; s++) {
        _drawGlowDot(
          canvas,
          vertices[s],
          4.2,
          s.isEven ? theme.secondaryAccent : theme.accent,
          alpha * polyBloom,
        );
      }
    }
  }

  // =========================================================================
  // Page 2: TopPercentilePage — Gaussian Bell Curve & Highlighted Top Tail
  // =========================================================================

  void _paintPercentileBell(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final double padX = size.width * 0.06;
    final double graphW = size.width - padX * 2;
    final double baseY = size.height * 0.72 + parallaxY;
    final double amp =
        size.height * 0.38 * (0.30 + 0.70 * enter) * (1.0 - 0.30 * exit);

    // Baseline axis & standard deviation ticks (-2σ to +2σ)
    canvas.drawLine(
      Offset(padX, baseY),
      Offset(padX + graphW * enter, baseY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.26 * alpha)
        ..strokeWidth = 1.4,
    );
    for (int sigma = -2; sigma <= 2; sigma++) {
      final double u = (sigma + 3.0) / 6.0;
      final double x = padX + u * graphW;
      _drawDashedLine(
        canvas,
        Offset(x, baseY),
        Offset(x, baseY - amp * 1.05),
        dashLength: 5,
        gapLength: 7,
        color: Colors.white.withValues(alpha: (sigma == 0 ? 0.16 : 0.08) * alpha),
        strokeWidth: 1.0,
      );
    }

    // Helper for Gaussian height at normalized u in [0, 1] -> z in [-3, 3]
    double gaussY(double u) {
      final double z = (u - 0.5) * 6.0;
      return baseY - amp * exp(-0.5 * z * z);
    }

    // Subtle Riemann integration bars rising across the curve
    const int barCount = 28;
    final double barW = (graphW / barCount) * 0.52;
    for (int i = 0; i < barCount; i++) {
      final double u = (i + 0.5) / barCount;
      final double barReveal =
          _easeOutCubic(((enter * 1.25) - u * 0.55).clamp(0.0, 1.0)) *
              (1.0 - exit * 0.7);
      if (barReveal <= 0.01) continue;

      final double x = padX + u * graphW;
      final double fullH = baseY - gaussY(u);
      final double h = fullH * barReveal;
      final bool inTopTail = u >= 0.68;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - barW / 2, baseY - h, barW, h),
          const Radius.circular(3),
        ),
        Paint()
          ..color = (inTopTail ? theme.secondaryAccent : theme.accent)
              .withValues(alpha: (inTopTail ? 0.24 : 0.10) * alpha),
      );
    }

    // Shaded top-percentile right tail
    final double thresholdU = 0.69 + sin(tau * 2) * 0.035;
    final double tailReveal =
        _smoothstep(((enter - 0.35) / 0.65).clamp(0.0, 1.0)) * (1.0 - exit);
    if (tailReveal > 0.01) {
      final Path tailPath = Path();
      final double startX = padX + thresholdU * graphW;
      tailPath.moveTo(startX, baseY);
      const int tailSteps = 28;
      for (int k = 0; k <= tailSteps; k++) {
        final double u = thresholdU + (1.0 - thresholdU) * (k / tailSteps);
        tailPath.lineTo(padX + u * graphW, gaussY(u));
      }
      tailPath.lineTo(padX + graphW, baseY);
      tailPath.close();

      canvas.drawPath(
        tailPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.secondaryAccent.withValues(alpha: 0.42 * alpha * tailReveal),
              theme.accent.withValues(alpha: 0.04 * alpha * tailReveal),
            ],
          ).createShader(Rect.fromLTRB(startX, baseY - amp, padX + graphW, baseY)),
      );

      // Glowing vertical percentile cutoff line & summit halo
      final double cutY = gaussY(thresholdU);
      canvas.drawLine(
        Offset(startX, baseY),
        Offset(startX, cutY - 18),
        Paint()
          ..color = theme.secondaryAccent.withValues(alpha: 0.85 * alpha * tailReveal)
          ..strokeWidth = 2.0,
      );
      final double pulseR = 10.0 + sin(tau * 3) * 3.5;
      canvas.drawCircle(
        Offset(startX, cutY),
        pulseR,
        Paint()
          ..color = theme.secondaryAccent.withValues(alpha: 0.28 * alpha * tailReveal)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawGlowDot(
        canvas,
        Offset(startX, cutY),
        5.0,
        theme.secondaryAccent,
        alpha * tailReveal,
      );
    }

    // Smooth Gaussian curve progressively drawn left-to-right on enter
    const int samples = 80;
    final List<Offset> bellPoints = List.generate(samples, (i) {
      final double u = i / (samples - 1);
      return Offset(padX + u * graphW, gaussY(u));
    });
    final Offset? tip = _drawPartialPolyline(
      canvas,
      bellPoints,
      startFrac: exit * 0.75,
      endFrac: enter,
      color: theme.accent,
      alpha: alpha * 0.92,
      strokeWidth: 2.8,
    );
    if (tip != null && enter < 0.98) {
      _drawGlowDot(canvas, tip, 4.5, theme.secondaryAccent, alpha);
    }
  }

  // =========================================================================
  // Page 3: MostAttemptedPage — Damped Convergence Wave & Attempt Nodes
  // =========================================================================

  void _paintAttemptDampedWave(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double t,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final double padX = size.width * 0.06;
    final double waveW = size.width - padX * 2;
    final double midY = size.height * 0.56 + parallaxY;
    final double maxAmp = size.height * 0.24 * (1.0 + sin(tau * 2) * 0.05);

    // Target solution asymptote line
    _drawDashedLine(
      canvas,
      Offset(padX, midY),
      Offset(padX + waveW * enter, midY),
      dashLength: 7,
      gapLength: 7,
      color: theme.secondaryAccent.withValues(alpha: 0.35 * alpha),
      strokeWidth: 1.4,
    );

    // Exponential decay envelope guides (+A*e^-ku and -A*e^-ku)
    const int envSamples = 56;
    final Path upperEnv = Path();
    final Path lowerEnv = Path();
    for (int i = 0; i < envSamples; i++) {
      final double u = (i / (envSamples - 1)) * enter;
      final double x = padX + u * waveW;
      final double env = maxAmp * exp(-2.5 * u);
      if (i == 0) {
        upperEnv.moveTo(x, midY - env);
        lowerEnv.moveTo(x, midY + env);
      } else {
        upperEnv.lineTo(x, midY - env);
        lowerEnv.lineTo(x, midY + env);
      }
    }
    final Paint envPaint = Paint()
      ..color = theme.accent.withValues(alpha: 0.16 * alpha * (1.0 - exit * 0.6))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(upperEnv, envPaint);
    canvas.drawPath(lowerEnv, envPaint);

    // Damped cosine curve representing repeated attempts converging to AC
    const double halfCycles = 6.0;
    const int samples = 120;
    Offset sampleWave(double u) {
      final double x = padX + u * waveW;
      final double y = midY - maxAmp * exp(-2.5 * u) * cos(u * halfCycles * pi);
      return Offset(x, y);
    }

    final List<Offset> wavePoints =
        List.generate(samples, (i) => sampleWave(i / (samples - 1)));

    final double drawStart = _easeInCubic(exit) * 0.85;
    final double drawEnd = enter;

    final Offset? tip = _drawPartialPolyline(
      canvas,
      wavePoints,
      startFrac: drawStart,
      endFrac: drawEnd,
      color: theme.accent,
      alpha: alpha * 0.92,
      strokeWidth: 2.8,
    );
    if (tip != null && enter < 0.98) {
      _drawGlowDot(canvas, tip, 4.5, theme.secondaryAccent, alpha);
    }

    // Attempt milestone nodes at each peak & trough
    for (int k = 0; k <= halfCycles.toInt(); k++) {
      final double u = k / halfCycles;
      if (u < drawStart || u > drawEnd) continue;
      final Offset p = sampleWave(u);

      // Subtle vertical stem from asymptote to attempt extremum
      canvas.drawLine(
        Offset(p.dx, midY),
        p,
        Paint()
          ..color = theme.accent.withValues(alpha: 0.24 * alpha)
          ..strokeWidth = 1.2,
      );

      final bool isFinal = k == halfCycles.toInt();
      _drawGlowDot(
        canvas,
        p,
        isFinal ? 5.5 : 3.8,
        isFinal ? theme.secondaryAccent : theme.accent,
        alpha * 0.95,
      );

      // Pulsing convergence bullseye on the final target point
      if (isFinal) {
        final double ringPhase1 = (t * 4) % 1.0;
        final double ringPhase2 = (t * 4 + 0.5) % 1.0;
        for (final double rp in [ringPhase1, ringPhase2]) {
          canvas.drawCircle(
            p,
            6.0 + rp * 26.0,
            Paint()
              ..color = theme.secondaryAccent
                  .withValues(alpha: (1.0 - rp) * 0.55 * alpha)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      }
    }

    // Continuous glowing pulse gliding along the damped wave when settled
    if (enter > 0.85 && exit < 0.2) {
      final double pulseU = (t * 3) % 1.0;
      final Offset pulsePos = sampleWave(pulseU);
      _drawGlowDot(
        canvas,
        pulsePos,
        4.6,
        theme.secondaryAccent,
        alpha * sin(pulseU * pi) * 0.85,
      );
    }
  }

  // =========================================================================
  // Page 4: RatingHighsPage — Progressive Elo Line Chart & Peak Summit Beacon
  // =========================================================================

  void _paintRatingLineChart(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double t,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final double left = size.width * 0.08;
    final double right = size.width * 0.92;
    final double top = size.height * 0.26 + parallaxY;
    final double bottom = size.height * 0.74 + parallaxY;
    final double chartW = right - left;
    final double chartH = bottom - top;

    // 4 horizontal rating tier grid lines + subtle left axis
    final double gridAlpha = _smoothstep((enter * 1.4).clamp(0.0, 1.0)) * alpha;
    for (int row = 0; row <= 4; row++) {
      final double y = top + (chartH / 4.0) * row;
      _drawDashedLine(
        canvas,
        Offset(left, y),
        Offset(right, y),
        dashLength: 6,
        gapLength: 8,
        color: Colors.white.withValues(alpha: (row == 4 ? 0.22 : 0.10) * gridAlpha),
        strokeWidth: row == 4 ? 1.3 : 1.0,
      );
    }
    canvas.drawLine(
      Offset(left, top - 10),
      Offset(left, bottom),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22 * gridAlpha)
        ..strokeWidth = 1.3,
    );

    // Map normalized rating coordinates onto canvas with gentle idle breathing
    final List<Offset> points = List.generate(_ratingPointsNorm.length, (idx) {
      final Offset norm = _ratingPointsNorm[idx];
      final double idleWave = (idx == 0 || idx == 7)
          ? 0.0
          : sin(tau * 2 + idx * 0.9) * 0.012;
      final double x = left + norm.dx * chartW;
      final double y = bottom - (norm.dy + idleWave) * chartH;
      return Offset(x, y);
    });

    // Scroll-driven progressive line tracing: draws 0% -> 100% as you scroll in,
    // and smoothly sweeps out from the left as you scroll to the next page!
    final double drawEnd = _easeOutCubic((enter * 1.04).clamp(0.0, 1.0));
    final double drawStart = _easeInCubic(exit) * 0.88;

    // Compute exact partial polyline path & area fill beneath the traced segment
    final _PolylineSlice slice = _slicePolyline(points, drawStart, drawEnd);
    if (slice.points.length >= 2) {
      final Path areaPath = Path()..moveTo(slice.points.first.dx, bottom);
      for (final Offset p in slice.points) {
        areaPath.lineTo(p.dx, p.dy);
      }
      areaPath.lineTo(slice.points.last.dx, bottom);
      areaPath.close();

      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.accent.withValues(alpha: 0.30 * alpha),
              theme.accent.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTRB(left, top, right, bottom)),
      );

      // Soft luminous glow under-stroke + crisp polyline stroke
      final Path linePath = Path()
        ..moveTo(slice.points.first.dx, slice.points.first.dy);
      for (int i = 1; i < slice.points.length; i++) {
        linePath.lineTo(slice.points[i].dx, slice.points[i].dy);
      }

      canvas.drawPath(
        linePath,
        Paint()
          ..color = theme.accent.withValues(alpha: 0.28 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        linePath,
        Paint()
          ..shader = LinearGradient(
            colors: [theme.accent, theme.secondaryAccent],
          ).createShader(Rect.fromLTRB(left, top, right, bottom))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Leading spark while actively tracing
      if (enter < 0.99 && exit < 0.05) {
        _drawGlowDot(canvas, slice.points.last, 5.2, theme.secondaryAccent, alpha);
      }
    }

    // Light up each rating node as the traced polyline reaches it
    final double totalLen = slice.totalLength;
    for (int i = 0; i < points.length; i++) {
      final double fracAtNode =
          totalLen > 0 ? slice.cumLengths[i] / totalLen : 0.0;
      if (fracAtNode < drawStart || fracAtNode > drawEnd) continue;

      final bool isPeak = i == 7;
      if (!isPeak) {
        _drawGlowDot(canvas, points[i], 3.4, theme.accent, alpha * 0.9);
      } else {
        // Peak Rating Summit Beacon!
        final double peakReveal =
            _smoothstep(((drawEnd - fracAtNode) / 0.14).clamp(0.0, 1.0)) *
                (1.0 - exit);
        final Offset peak = points[i];

        // Vertical & horizontal crosshair lines
        _drawDashedLine(
          canvas,
          Offset(peak.dx, bottom),
          peak,
          dashLength: 5,
          gapLength: 5,
          color: theme.secondaryAccent.withValues(alpha: 0.45 * alpha * peakReveal),
          strokeWidth: 1.4,
        );
        _drawDashedLine(
          canvas,
          Offset(left, peak.dy),
          peak,
          dashLength: 5,
          gapLength: 5,
          color: theme.secondaryAccent.withValues(alpha: 0.35 * alpha * peakReveal),
          strokeWidth: 1.2,
        );

        // Pulsing concentric summit rings
        final double pulse1 = 10.0 + sin(tau * 3) * 3.5;
        final double pulse2 = 20.0 + cos(tau * 3) * 4.5;
        canvas.drawCircle(
          peak,
          pulse1,
          Paint()
            ..color = theme.secondaryAccent
                .withValues(alpha: 0.45 * alpha * peakReveal)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        canvas.drawCircle(
          peak,
          pulse2,
          Paint()
            ..color = theme.accent.withValues(alpha: 0.25 * alpha * peakReveal)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        _drawGlowDot(
          canvas,
          peak,
          5.8,
          theme.secondaryAccent,
          alpha * (0.4 + 0.6 * peakReveal),
        );
      }
    }

    // Traveling light pulse along the completed rating curve
    if (enter > 0.92 && exit < 0.15) {
      final double glider = (t * 2) % 1.0;
      final Offset? pos = _samplePolylineAt(points, slice.cumLengths, glider);
      if (pos != null) {
        _drawGlowDot(
          canvas,
          pos,
          4.4,
          Colors.white,
          alpha * sin(glider * pi) * 0.85,
        );
      }
    }
  }

  // =========================================================================
  // Page 5: ContestHighlightsPage — Binary Tournament Bracket & Podium Bars
  // =========================================================================

  void _paintContestBracket(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double t,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final double padX = size.width * 0.08;
    final double usableW = size.width - padX * 2;

    // Part A: Lower geometric ranking podium bars (7 columns)
    const List<double> barHeightsNorm = [0.22, 0.36, 0.56, 0.78, 0.50, 0.32, 0.20];
    final double baseY = size.height * 0.88 + parallaxY;
    final double maxBarH = size.height * 0.24;
    final double slotW = usableW / barHeightsNorm.length;
    final double barW = slotW * 0.52;

    for (int i = 0; i < barHeightsNorm.length; i++) {
      final double distFromCenter = (i - 3).abs() / 3.0;
      final double barEnter = _easeOutCubic(
        ((enter - distFromCenter * 0.25) / 0.75).clamp(0.0, 1.0),
      );
      final double barExit = 1.0 - _easeInCubic(exit) * 0.85;
      final double idleBreath = 1.0 + sin(tau * 2 + i * 0.9) * 0.05;
      final double h = maxBarH * barHeightsNorm[i] * barEnter * barExit * idleBreath;
      if (h <= 1.0) continue;

      final double cx = padX + slotW * (i + 0.5);
      final bool isCenter = i == 3;
      final Rect barRect = Rect.fromLTWH(cx - barW / 2, baseY - h, barW, h);

      canvas.drawRRect(
        RRect.fromRectAndCorners(
          barRect,
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              (isCenter ? theme.secondaryAccent : theme.accent)
                  .withValues(alpha: (isCenter ? 0.42 : 0.24) * alpha),
              theme.accent.withValues(alpha: 0.03 * alpha),
            ],
          ).createShader(barRect),
      );

      // Luminous top cap
      canvas.drawLine(
        Offset(cx - barW / 2 + 2, baseY - h),
        Offset(cx + barW / 2 - 2, baseY - h),
        Paint()
          ..color = (isCenter ? theme.secondaryAccent : theme.accent)
              .withValues(alpha: (isCenter ? 0.90 : 0.55) * alpha)
          ..strokeWidth = isCenter ? 2.6 : 1.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Part B: Upper-mid 8-to-1 Binary Tournament Bracket Tree
    final double topY = size.height * 0.20 + parallaxY;
    final double leafY = size.height * 0.54 + parallaxY;
    final List<double> levelY = [
      leafY,
      leafY - (leafY - topY) * 0.34,
      leafY - (leafY - topY) * 0.68,
      topY,
    ];

    // Generate node positions for each level (8 -> 4 -> 2 -> 1)
    final List<List<Offset>> levels = [];
    for (int lvl = 0; lvl < 4; lvl++) {
      final int count = 8 >> lvl;
      final List<Offset> row = [];
      for (int i = 0; i < count; i++) {
        final double u = (i + 0.5) / count;
        row.add(Offset(padX + u * usableW, levelY[lvl]));
      }
      levels.add(row);
    }

    // Draw orthogonal bracket connectors round-by-round as user scrolls in
    for (int lvl = 0; lvl < 3; lvl++) {
      final double roundStart = lvl * 0.24;
      final double roundProgress =
          _easeOutCubic(((enter - roundStart) / 0.48).clamp(0.0, 1.0)) *
              (1.0 - exit * 0.7);
      if (roundProgress <= 0.01) continue;

      final List<Offset> children = levels[lvl];
      final List<Offset> parents = levels[lvl + 1];

      for (int pIdx = 0; pIdx < parents.length; pIdx++) {
        final Offset parent = parents[pIdx];
        final Offset leftChild = children[pIdx * 2];
        final Offset rightChild = children[pIdx * 2 + 1];
        final double midY = (leftChild.dy + parent.dy) * 0.5;

        // Highlight one "champion path" subtly brighter (leaf 4 -> 2 -> 1 -> 0)
        final bool isWinBranch =
            (lvl == 0 && pIdx == 2) || (lvl == 1 && pIdx == 1) || (lvl == 2);

        for (final Offset child in [leftChild, rightChild]) {
          final List<Offset> elbow = [
            child,
            Offset(child.dx, midY),
            Offset(parent.dx, midY),
            parent,
          ];
          _drawPartialPolyline(
            canvas,
            elbow,
            startFrac: 0.0,
            endFrac: roundProgress,
            color: isWinBranch ? theme.secondaryAccent : theme.accent,
            alpha: alpha * (isWinBranch ? 0.72 : 0.34),
            strokeWidth: isWinBranch ? 2.2 : 1.3,
          );
        }

        // Draw child nodes
        _drawGlowDot(
          canvas,
          leftChild,
          2.8,
          theme.accent,
          alpha * roundProgress * 0.75,
        );
        _drawGlowDot(
          canvas,
          rightChild,
          2.8,
          theme.accent,
          alpha * roundProgress * 0.75,
        );
      }
    }

    // Champion apex node & animated halo
    final double crownReveal =
        _smoothstep(((enter - 0.62) / 0.38).clamp(0.0, 1.0)) * (1.0 - exit);
    if (crownReveal > 0.01) {
      final Offset apex = levels[3][0];
      final double haloR = 14.0 + sin(tau * 3) * 4.0;
      canvas.drawCircle(
        apex,
        haloR,
        Paint()
          ..color = theme.secondaryAccent.withValues(alpha: 0.40 * alpha * crownReveal)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawGlowDot(canvas, apex, 5.5, theme.secondaryAccent, alpha * crownReveal);
    }

    // Traveling data pulse climbing the winning bracket path (leaf 4 -> apex)
    if (enter > 0.85 && exit < 0.2) {
      final List<Offset> winPath = [
        levels[0][4],
        Offset(levels[0][4].dx, (levels[0][4].dy + levels[1][2].dy) * 0.5),
        Offset(levels[1][2].dx, (levels[0][4].dy + levels[1][2].dy) * 0.5),
        levels[1][2],
        Offset(levels[1][2].dx, (levels[1][2].dy + levels[2][1].dy) * 0.5),
        Offset(levels[2][1].dx, (levels[1][2].dy + levels[2][1].dy) * 0.5),
        levels[2][1],
        Offset(levels[2][1].dx, (levels[2][1].dy + levels[3][0].dy) * 0.5),
        Offset(levels[3][0].dx, (levels[2][1].dy + levels[3][0].dy) * 0.5),
        levels[3][0],
      ];
      final double climber = (t * 3) % 1.0;
      final List<double> cumLen = _computeCumulativeLengths(winPath);
      final Offset? pos = _samplePolylineAt(winPath, cumLen, climber);
      if (pos != null) {
        _drawGlowDot(
          canvas,
          pos,
          4.2,
          Colors.white,
          alpha * sin(climber * pi) * 0.9,
        );
      }
    }
  }

  // =========================================================================
  // Page 6: TimelinePage — Layered Harmonic Sine Waves & 12-Month Clock Dial
  // =========================================================================

  void _paintTimelineWaves(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    // Part A: Upper-right parametric 12-month / clock dial
    final Offset dialCenter =
        Offset(size.width * 0.78, size.height * 0.24 + parallaxY * 0.85);
    final double dialR =
        min(size.width, size.height) * 0.22 * (0.75 + 0.25 * enter + 0.15 * exit);
    final double dialSweep = 2 * pi * enter * (1.0 - 0.55 * exit);

    if (dialSweep > 0.05) {
      canvas.drawArc(
        Rect.fromCircle(center: dialCenter, radius: dialR),
        -pi / 2,
        dialSweep,
        false,
        Paint()
          ..color = theme.accent.withValues(alpha: 0.36 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawCircle(
        dialCenter,
        dialR * 0.74,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      // 12 month / hour ticks
      for (int m = 0; m < 12; m++) {
        final double frac = m / 12.0;
        if (frac > enter) continue;
        final double a = -pi / 2 + frac * 2 * pi;
        final bool isQuarter = m % 3 == 0;
        final double rIn = dialR - (isQuarter ? 12.0 : 6.0);
        canvas.drawLine(
          Offset(dialCenter.dx + cos(a) * rIn, dialCenter.dy + sin(a) * rIn),
          Offset(dialCenter.dx + cos(a) * dialR, dialCenter.dy + sin(a) * dialR),
          Paint()
            ..color = (isQuarter ? theme.secondaryAccent : Colors.white)
                .withValues(alpha: (isQuarter ? 0.65 : 0.25) * alpha)
            ..strokeWidth = isQuarter ? 2.0 : 1.1,
        );
      }

      // Rotating glowing sweep arc & hand (1 full rev per 20s)
      final double handAngle = -pi / 2 + tau;
      _drawGlowArc(
        canvas,
        dialCenter,
        dialR * 0.88,
        handAngle - pi * 0.35,
        pi * 0.35 * enter,
        theme.secondaryAccent,
        alpha * 0.75,
        strokeWidth: 2.2,
      );
      final Offset handTip = Offset(
        dialCenter.dx + cos(handAngle) * dialR * 0.86,
        dialCenter.dy + sin(handAngle) * dialR * 0.86,
      );
      canvas.drawLine(
        dialCenter,
        handTip,
        Paint()
          ..color = theme.secondaryAccent.withValues(alpha: 0.65 * alpha)
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
      _drawGlowDot(canvas, handTip, 3.8, theme.secondaryAccent, alpha);
      _drawGlowDot(canvas, dialCenter, 3.0, theme.accent, alpha * 0.8);
    }

    // Part B: 3 layered harmonic activity waves across mid/lower canvas
    final double baseY = size.height * 0.64 + parallaxY;
    final double ampScale = enter * (1.0 - 0.55 * exit);
    const int samples = 96;
    final double drawStart = _easeInCubic(exit) * 0.78;
    final double drawEnd = enter;

    // Subtle horizontal time baseline
    canvas.drawLine(
      Offset(0, baseY),
      Offset(size.width * enter, baseY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14 * alpha)
        ..strokeWidth = 1.0,
    );

    // Wave 3 (background subtle coral harmonic)
    final List<Offset> wave3 = List.generate(samples, (i) {
      final double u = i / (samples - 1);
      final double y = baseY +
          28.0 +
          sin(u * 2 * pi * 2.5 - tau * 2) * 26.0 * ampScale;
      return Offset(u * size.width, y);
    });
    _drawPartialPolyline(
      canvas,
      wave3,
      startFrac: drawStart,
      endFrac: drawEnd,
      color: theme.secondaryAccent,
      alpha: alpha * 0.34,
      strokeWidth: 1.6,
    );

    // Wave 2 (mid magenta harmonic)
    final List<Offset> wave2 = List.generate(samples, (i) {
      final double u = i / (samples - 1);
      final double y = baseY -
          12.0 +
          sin(u * 2 * pi * 1.5 + tau) * 44.0 * ampScale +
          cos(u * 2 * pi * 3.0 - tau) * 14.0 * ampScale;
      return Offset(u * size.width, y);
    });
    _drawPartialPolyline(
      canvas,
      wave2,
      startFrac: drawStart,
      endFrac: drawEnd,
      color: theme.accent,
      alpha: alpha * 0.52,
      strokeWidth: 2.0,
    );

    // Wave 1 (primary luminous Fourier activity curve + translucent ribbon fill)
    Offset samplePrimary(double u) {
      final double y = baseY +
          sin(u * 2 * pi * 2.0 + tau) * 56.0 * ampScale +
          sin(u * 2 * pi * 4.0 + tau * 2) * 16.0 * ampScale;
      return Offset(u * size.width, y);
    }

    final List<Offset> wave1 =
        List.generate(samples, (i) => samplePrimary(i / (samples - 1)));
    final _PolylineSlice primarySlice = _slicePolyline(wave1, drawStart, drawEnd);

    if (primarySlice.points.length >= 2) {
      final Path fillPath = Path()
        ..moveTo(primarySlice.points.first.dx, size.height);
      for (final Offset p in primarySlice.points) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath.lineTo(primarySlice.points.last.dx, size.height);
      fillPath.close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.accent.withValues(alpha: 0.24 * alpha),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromLTRB(0, baseY - 80, size.width, size.height),
          ),
      );
    }

    _drawPartialPolyline(
      canvas,
      wave1,
      startFrac: drawStart,
      endFrac: drawEnd,
      color: theme.accent,
      alpha: alpha * 0.90,
      strokeWidth: 2.8,
    );

    // 5 glowing timestamp nodes riding on the primary wave
    for (int k = 1; k <= 5; k++) {
      final double u = k / 6.0;
      if (u < drawStart || u > drawEnd) continue;
      final Offset p = samplePrimary(u);
      _drawGlowDot(
        canvas,
        p,
        k == 3 ? 5.0 : 3.6,
        k.isOdd ? theme.secondaryAccent : theme.accent,
        alpha * 0.92,
      );
    }
  }

  // =========================================================================
  // Page 7: SummaryPage — Lissajous Harmonic Curve & Golden 8-Node Constellation
  // =========================================================================

  void _paintSummaryLissajous(
    Canvas canvas,
    Size size, {
    required _PageTheme theme,
    required double tau,
    required double enter,
    required double exit,
    required double alpha,
    required double parallaxY,
  }) {
    final Offset center = Offset(size.width * 0.50, size.height * 0.48 + parallaxY);
    final double rx = min(size.width, size.height) * 0.41 * (0.78 + 0.22 * enter);
    final double ry = min(size.width, size.height) * 0.35 * (0.78 + 0.22 * enter);

    // Subtle 12-ray golden starburst (rotates by 2 ray intervals per cycle for seamless loop)
    final double rayLen = min(size.width, size.height) * 0.52 * enter;
    for (int r = 0; r < 12; r++) {
      final double a = (r / 12.0) * 2 * pi + tau / 6.0;
      canvas.drawLine(
        Offset(center.dx + cos(a) * 18, center.dy + sin(a) * 18),
        Offset(center.dx + cos(a) * rayLen, center.dy + sin(a) * rayLen),
        Paint()
          ..shader = RadialGradient(
            colors: [
              theme.secondaryAccent.withValues(alpha: 0.22 * alpha),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: max(rayLen, 1.0)))
          ..strokeWidth = r.isEven ? 1.4 : 0.9,
      );
    }

    // Parametric Lissajous Figure: x = sin(3θ + φ), y = sin(4θ)
    // φ oscillates smoothly via sin(tau) for a seamless slow 3D ribbon rotation
    final double phase = pi / 4 + sin(tau) * 0.42;
    const int samples = 160;
    final List<Offset> lissajousPoints = List.generate(samples, (i) {
      final double theta = (i / (samples - 1)) * 2 * pi;
      return Offset(
        center.dx + rx * sin(3 * theta + phase),
        center.dy + ry * sin(4 * theta),
      );
    });

    final Offset? tip = _drawPartialPolyline(
      canvas,
      lissajousPoints,
      startFrac: exit * 0.7,
      endFrac: enter,
      color: theme.accent,
      alpha: alpha * 0.88,
      strokeWidth: 2.6,
    );
    if (tip != null && enter < 0.98) {
      _drawGlowDot(canvas, tip, 5.0, theme.secondaryAccent, alpha);
    }

    // Secondary delicate harmonic echo curve (phase shifted)
    final List<Offset> echoPoints = List.generate(samples, (i) {
      final double theta = (i / (samples - 1)) * 2 * pi;
      return Offset(
        center.dx + rx * 0.82 * sin(3 * theta + phase + 0.45),
        center.dy + ry * 0.82 * sin(4 * theta + 0.35),
      );
    });
    _drawPartialPolyline(
      canvas,
      echoPoints,
      startFrac: exit * 0.7,
      endFrac: enter,
      color: theme.secondaryAccent,
      alpha: alpha * 0.34,
      strokeWidth: 1.4,
    );

    // 8-node Golden Constellation echoing the 8 Wrapped chapters
    const int nodeCount = 8;
    final double ringR = min(size.width, size.height) * 0.44;
    final List<Offset> starNodes = List.generate(nodeCount, (i) {
      final double baseAngle = -pi / 2 + (i / nodeCount) * 2 * pi;
      final double driftR = ringR * (0.86 + (i.isEven ? 0.14 : -0.06)) +
          sin(tau * 2 + i * 1.3) * 8.0;
      final double driftA = baseAngle + cos(tau + i * 0.8) * 0.04;
      return Offset(
        center.dx + cos(driftA) * driftR,
        center.dy + sin(driftA) * driftR,
      );
    });

    final double constReveal =
        _smoothstep(((enter - 0.25) / 0.75).clamp(0.0, 1.0)) * (1.0 - exit);
    if (constReveal > 0.01) {
      final Paint edgePaint = Paint()
        ..color = theme.secondaryAccent.withValues(alpha: 0.24 * alpha * constReveal)
        ..strokeWidth = 1.1;

      for (int i = 0; i < nodeCount; i++) {
        final Offset a = starNodes[i];
        final Offset b = starNodes[(i + 1) % nodeCount];
        final Offset c = starNodes[(i + 3) % nodeCount];
        canvas.drawLine(a, b, edgePaint);
        if (i < 4) {
          canvas.drawLine(
            a,
            c,
            Paint()
              ..color = theme.accent.withValues(alpha: 0.12 * alpha * constReveal)
              ..strokeWidth = 0.9,
          );
        }
      }

      for (int i = 0; i < nodeCount; i++) {
        final double twinkle = 0.65 + 0.35 * sin(tau * 3 + i * 0.9);
        _drawGlowDot(
          canvas,
          starNodes[i],
          (i.isEven ? 4.4 : 3.2) * (0.85 + 0.15 * twinkle),
          i.isEven ? theme.secondaryAccent : theme.accent,
          alpha * constReveal * twinkle,
        );
      }
    }
  }

  // =========================================================================
  // Math & Drawing Utilities
  // =========================================================================

  static double _smoothstep(double t) {
    final double x = t.clamp(0.0, 1.0);
    return x * x * (3.0 - 2.0 * x);
  }

  static double _easeOutCubic(double t) {
    final double x = 1.0 - t.clamp(0.0, 1.0);
    return 1.0 - x * x * x;
  }

  static double _easeInCubic(double t) {
    final double x = t.clamp(0.0, 1.0);
    return x * x * x;
  }

  static double _easeInOutCubic(double t) {
    final double x = t.clamp(0.0, 1.0);
    return x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2;
  }

  static List<double> _computeCumulativeLengths(List<Offset> points) {
    final List<double> cum = List<double>.filled(points.length, 0.0);
    for (int i = 1; i < points.length; i++) {
      cum[i] = cum[i - 1] + (points[i] - points[i - 1]).distance;
    }
    return cum;
  }

  static Offset? _samplePolylineAt(
    List<Offset> points,
    List<double> cumLengths,
    double fraction,
  ) {
    if (points.isEmpty) return null;
    if (points.length == 1) return points.first;
    final double total = cumLengths.last;
    if (total <= 0) return points.first;

    final double target = fraction.clamp(0.0, 1.0) * total;
    for (int i = 1; i < points.length; i++) {
      if (cumLengths[i] >= target) {
        final double segLen = cumLengths[i] - cumLengths[i - 1];
        if (segLen <= 0) return points[i];
        final double localT = (target - cumLengths[i - 1]) / segLen;
        return Offset.lerp(points[i - 1], points[i], localT);
      }
    }
    return points.last;
  }

  static _PolylineSlice _slicePolyline(
    List<Offset> points,
    double startFrac,
    double endFrac,
  ) {
    final List<double> cum = _computeCumulativeLengths(points);
    final double total = cum.isEmpty ? 0.0 : cum.last;
    final double s = startFrac.clamp(0.0, 1.0);
    final double e = endFrac.clamp(0.0, 1.0);

    if (points.length < 2 || total <= 0 || e <= s) {
      return _PolylineSlice(const [], cum, total);
    }

    final double startDist = s * total;
    final double endDist = e * total;
    final List<Offset> result = [];

    for (int i = 1; i < points.length; i++) {
      final double d0 = cum[i - 1];
      final double d1 = cum[i];
      if (d1 < startDist || d0 > endDist) continue;

      final double segLen = d1 - d0;
      if (segLen <= 0) continue;

      if (result.isEmpty) {
        final double t0 = ((startDist - d0) / segLen).clamp(0.0, 1.0);
        result.add(Offset.lerp(points[i - 1], points[i], t0)!);
      }

      if (d1 <= endDist) {
        result.add(points[i]);
      } else {
        final double t1 = ((endDist - d0) / segLen).clamp(0.0, 1.0);
        result.add(Offset.lerp(points[i - 1], points[i], t1)!);
        break;
      }
    }

    return _PolylineSlice(result, cum, total);
  }

  /// Draws a luminous polyline segment between [startFrac] and [endFrac],
  /// returning the tip position for optional leading-spark rendering.
  static Offset? _drawPartialPolyline(
    Canvas canvas,
    List<Offset> points, {
    required double startFrac,
    required double endFrac,
    required Color color,
    required double alpha,
    double strokeWidth = 2.4,
  }) {
    final _PolylineSlice slice = _slicePolyline(points, startFrac, endFrac);
    if (slice.points.length < 2 || alpha <= 0.001) return null;

    final Path path = Path()..moveTo(slice.points.first.dx, slice.points.first.dy);
    for (int i = 1; i < slice.points.length; i++) {
      path.lineTo(slice.points[i].dx, slice.points[i].dy);
    }

    // Soft ambient halo stroke
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.24 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 2.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Crisp core stroke
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    return slice.points.last;
  }

  static void _drawGlowArc(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double sweepAngle,
    Color color,
    double alpha, {
    double strokeWidth = 2.4,
  }) {
    if (sweepAngle.abs() <= 0.001 || alpha <= 0.001) return;
    final Rect oval = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      oval,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.24 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      oval,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _drawGlowDot(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double alpha,
  ) {
    if (alpha <= 0.001) return;
    canvas.drawCircle(
      center,
      radius * 2.8,
      Paint()..color = color.withValues(alpha: 0.22 * alpha),
    );
    canvas.drawCircle(
      center,
      radius * 1.5,
      Paint()..color = color.withValues(alpha: 0.45 * alpha),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = Colors.white.withValues(alpha: 0.92 * alpha),
    );
  }

  static void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end, {
    required double dashLength,
    required double gapLength,
    required Color color,
    double strokeWidth = 1.0,
  }) {
    final Offset diff = end - start;
    final double total = diff.distance;
    if (total <= 0.001) return;

    final Offset dir = diff / total;
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    double dist = 0.0;
    while (dist < total) {
      final double next = min(dist + dashLength, total);
      canvas.drawLine(start + dir * dist, start + dir * next, paint);
      dist += dashLength + gapLength;
    }
  }

  static void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius, {
    required int dashCount,
    required double rotation,
    required Color color,
    double strokeWidth = 1.2,
  }) {
    if (radius <= 0.0 || dashCount <= 0) return;
    final Rect oval = Rect.fromCircle(center: center, radius: radius);
    final double step = (2 * pi) / dashCount;
    final double sweep = step * 0.48;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(oval, rotation + i * step, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.scrollOffset != scrollOffset;
  }
}

class _PolylineSlice {
  final List<Offset> points;
  final List<double> cumLengths;
  final double totalLength;

  const _PolylineSlice(this.points, this.cumLengths, this.totalLength);
}

/// Clean minimalist animated background for LoadingPage & InactivePage
/// in the same mathematical luminous style as BackgroundPainter.
class StatusBackgroundPainter extends CustomPainter {
  final Animation<double> animation;
  final bool isInactive;

  const StatusBackgroundPainter({
    required this.animation,
    this.isInactive = false,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final Rect rect = Offset.zero & size;
    final double tau = animation.value * 2 * pi;
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double baseR = min(size.width, size.height) * 0.34;

    // Color palette: Loading uses luminous rose-indigo glow; Inactive uses calm slate-violet
    final Color topColor =
        isInactive ? const Color(0xFF1F1D3A) : const Color(0xFF4A1838);
    final Color bottomColor =
        isInactive ? const Color(0xFF0A0B14) : const Color(0xFF0B0812);
    final Color primaryGlow =
        isInactive ? const Color(0x3B6366F1) : const Color(0x4DFF4F8B);
    final Color secondaryGlow =
        isInactive ? const Color(0x2E38BDF8) : const Color(0x385CE1FF);
    final Color accent =
        isInactive ? const Color(0xFF818CF8) : const Color(0xFFFF7EB3);
    final Color secondaryAccent =
        isInactive ? const Color(0xFF7DD3FC) : const Color(0xFF89F2FF);

    // 1. Base gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ).createShader(rect),
    );

    // 2. Softly drifting ambient radial glows
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(sin(tau) * 0.32, -0.25 + cos(tau) * 0.18),
          radius: 1.0,
          colors: [primaryGlow, Colors.transparent],
          stops: const [0.0, 0.72],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-cos(tau) * 0.35, 0.35 + sin(tau) * 0.16),
          radius: 0.9,
          colors: [secondaryGlow, Colors.transparent],
          stops: const [0.0, 0.68],
        ).createShader(rect),
    );

    // 3. Subtle mathematical dot matrix
    const double spacing = 38.0;
    final Paint dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;
    for (double x = spacing * 0.5; x < size.width; x += spacing) {
      for (double y = spacing * 0.5; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.05, dotPaint);
      }
    }

    // 4. Minimalist mathematical orbital geometry
    final double breathe = 1.0 + sin(tau * 2) * 0.03;
    final double outerR = baseR * breathe;
    final double innerR = baseR * 0.68 * (2.0 - breathe);

    // Soft concentric circles
    canvas.drawCircle(
      center,
      outerR,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = accent.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Rotating dashed halo circle
    BackgroundPainter._drawDashedCircle(
      canvas,
      center,
      outerR * 1.18,
      dashCount: 36,
      rotation: isInactive ? tau : -tau,
      color: secondaryAccent.withValues(alpha: isInactive ? 0.18 : 0.28),
      strokeWidth: 1.2,
    );

    if (!isInactive) {
      // Loading mode: two sleek counter-rotating luminous arcs & orbiting satellites
      BackgroundPainter._drawGlowArc(
        canvas,
        center,
        outerR,
        -pi / 2 + tau * 3,
        pi * 0.55,
        accent,
        0.85,
        strokeWidth: 2.4,
      );
      BackgroundPainter._drawGlowArc(
        canvas,
        center,
        innerR,
        pi * 0.5 - tau * 2,
        pi * 0.42,
        secondaryAccent,
        0.75,
        strokeWidth: 2.0,
      );

      final Offset sat1 = Offset(
        center.dx + cos(-pi / 2 + tau * 3 + pi * 0.55) * outerR,
        center.dy + sin(-pi / 2 + tau * 3 + pi * 0.55) * outerR,
      );
      final Offset sat2 = Offset(
        center.dx + cos(pi * 0.5 - tau * 2 + pi * 0.42) * innerR,
        center.dy + sin(pi * 0.5 - tau * 2 + pi * 0.42) * innerR,
      );
      BackgroundPainter._drawGlowDot(canvas, sat1, 4.0, accent, 0.95);
      BackgroundPainter._drawGlowDot(canvas, sat2, 3.2, secondaryAccent, 0.90);
    } else {
      // Inactive mode: calm gentle arc & 4 softly twinkling dormant star nodes
      BackgroundPainter._drawGlowArc(
        canvas,
        center,
        outerR,
        -pi / 2 + tau,
        pi * 0.30,
        accent,
        0.50,
        strokeWidth: 1.8,
      );
      for (int k = 0; k < 4; k++) {
        final double a = (k / 4.0) * 2 * pi + tau * (k.isEven ? 1 : -1) + 0.4;
        final double r = k.isEven ? outerR : innerR;
        final double twinkle = 0.45 + 0.45 * sin(tau * 2 + k * 1.4);
        final Offset pos = Offset(
          center.dx + cos(a) * r,
          center.dy + sin(a) * r,
        );
        BackgroundPainter._drawGlowDot(
          canvas,
          pos,
          k.isEven ? 3.2 : 2.6,
          k.isEven ? secondaryAccent : accent,
          twinkle,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant StatusBackgroundPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.isInactive != isInactive;
  }
}
