import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:TopsOJ/basic/ui_basic.dart';
import 'package:TopsOJ/problem_page/problem_page.dart';

import 'annual_wrap_background.dart';
import 'annual_wrap_page.dart';

// Loading Page
class LoadingPage extends StatelessWidget {
  final Animation<double> animation;

  const LoadingPage({
    super.key,
    this.animation = const AlwaysStoppedAnimation(0.5),
  });

  @override
  Widget build(BuildContext context) {
    final backgroundPainter = StatusBackgroundPainter(
      animation: animation,
      isInactive: false,
    );

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: backgroundPainter),
          ),
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Loading your year in review...',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Charging the glassmorphic engines and calculating your glow.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Inactive Page
class InactivePage extends StatelessWidget {
  final Animation<double> animation;

  const InactivePage({
    super.key,
    this.animation = const AlwaysStoppedAnimation(0.5),
  });

  @override
  Widget build(BuildContext context) {
    final backgroundPainter = StatusBackgroundPainter(
      animation: animation,
      isInactive: true,
    );

    return Scaffold(
      body: LiquidGlassScope(
        painter: backgroundPainter,
        snapshotConfig: SnapshotConfig(contrastReduction: 0.0),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: backgroundPainter),
            ),
            Center(
              child: GlassPanel(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'No Wrapped for this year',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'You were inactive this year, so there isn\'t a TopsOJ Wrapped to show yet.\n'
                        'Jump back in and we\'ll be ready for the next one!',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Start Solving'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// GlassPanel
class GlassPanel extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double borderWidth;
  final EdgeInsets padding;
  final EdgeInsets safeAreaMinimum;

  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.borderWidth = 1.8,
    this.padding = const EdgeInsets.all(24),
    this.safeAreaMinimum = const EdgeInsets.all(12),
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: safeAreaMinimum,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LiquidGlassContainer(
          width: double.infinity, 
          borderRadius: borderRadius,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

double _stagger(double progress, double start, double end) {
  if (progress <= start) return 0.0;
  if (progress >= end) return 1.0;
  final t = (progress - start) / (end - start);
  final inv = 1.0 - t;
  return 1.0 - inv * inv * inv;
}

// Hero Page (第一页：由小放大错峰绽放入场，向外微扩淡出)
class HeroPage extends StatelessWidget {
  final AnnualReportData reportData;
  final bool isPreview;
  final double enter;
  final double exit;

  const HeroPage({
    super.key,
    required this.reportData,
    this.isPreview = false,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final momentumScore = min(100, (reportData.daysSpent * 100 / 365)).round();

    final daysActivatedCard = SubMetricCard(
      whatsinside: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Days Activated',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    color: Color(0xB3FFFFFF),
                  ),
                ),
                Text(
                  reportData.daysSpent.toString(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  getMomentumLabel(momentumScore),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFF7B3D7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RadialMeter(score: momentumScore, size: 84),
          ),
        ],
      ),
    );

    final rawItems = <Widget>[
      MetricCard(
        label: 'Problems Solved',
        value: reportData.problemSolved.toString(),
        sub: '${(reportData.problemSolvedPercent * 100).round()}% percentile in solving',
      ),
      MetricCard(
        label: 'Points Collected',
        value: reportData.pointGained.toString(),
        sub: '${(reportData.pointGainedPercent * 100).round()}% percentile in points',
      ),
      daysActivatedCard,
    ];

    final headerEnter = _stagger(enter, 0.0, 0.65);
    final items = List<Widget>.generate(rawItems.length, (i) {
      final itemEnter = _stagger(enter, 0.12 + i * 0.12, 0.64 + i * 0.12);
      final scale = (0.72 + 0.28 * itemEnter) * (1.0 + 0.08 * exit);
      return Opacity(
        opacity: itemEnter,
        child: Transform.scale(
          scale: scale,
          child: rawItems[i],
        ),
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(0, -18 * (1.0 - headerEnter) - 24 * exit),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TopsOJ Wrapped',
                    style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 2.8,
                        color: Color(0xFF89F2FF))),
                Text('Welcome back, $username.',
                    style: const TextStyle(
                        fontSize: 48, fontWeight: FontWeight.bold)),
                const Text(
                    'We stitched together your boldest wins, toughest battles, and most glittering streaks.',
                    style: TextStyle(color: Color(0xB3FFFFFF))),
                const SizedBox(height: 12),
                if (isPreview)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Preview mode enabled. Only you can see this right now.',
                      style: TextStyle(color: Colors.yellow),
                    ),
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GridView(
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 520,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 2.2,
                ),
                children: items,
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Opacity(
          opacity: (1.0 - exit * 1.4).clamp(0.0, 1.0),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text("scroll down for more")],
          ),
        ),
      ],
    );
  }
}

// SubMetricCard (每个小卡片均使用独立的 LiquidGlassContainer，突出边缘折射效果)
class SubMetricCard extends StatelessWidget {
  final Widget whatsinside;

  const SubMetricCard({super.key, required this.whatsinside});

  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      width: double.infinity,
      height: double.infinity,
      borderRadius: 20,
      edgeMargin: 14,
      refractionIntensity: 5.5,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: whatsinside,
      ),
    );
  }
}

// MetricCard
class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;

  const MetricCard({super.key, required this.label, required this.value, required this.sub});

  @override
  Widget build(BuildContext context) {
    return SubMetricCard(
      whatsinside: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, letterSpacing: 2, color: Color(0xB3FFFFFF))),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text(sub, style: const TextStyle(color: Color(0xFFF7B3D7))),
        ],
      ),
    );
  }
}

// RadialMeter
class RadialMeter extends StatelessWidget {
  final int score;
  final double size;

  const RadialMeter({super.key, required this.score, this.size = 140});

  @override
  Widget build(BuildContext context) {
    final bool isCompact = size < 110;
    final double strokeWidth = isCompact ? 8.0 : 12.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: RadialPainter(score: score, strokeWidth: strokeWidth),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$score%',
                  style: TextStyle(
                    fontSize: isCompact ? 18 : 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isCompact ? 'of year' : 'days activated',
                  style: TextStyle(
                    fontSize: isCompact ? 10 : 12,
                    color: const Color(0xB3FFFFFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RadialPainter extends CustomPainter {
  final int score;
  final double strokeWidth;

  RadialPainter({required this.score, this.strokeWidth = 12.0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth / 2;
    final backgroundPaint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, backgroundPaint);

    final foregroundPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF7B3D7), Color(0xFF89F2FF)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      (score / 100) * 2 * pi,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant RadialPainter oldDelegate) =>
      oldDelegate.score != score || oldDelegate.strokeWidth != strokeWidth;
}

// SolverPersonaPage (第二页：标签卡片左右错落翼展飞入，反向滑出)
class SolverPersonaPage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const SolverPersonaPage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final badge = getSolverBadge(reportData.problemSolved);
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.75, 480.0);
    final headerEnter = _stagger(enter, 0.0, 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(-26 * (1.0 - headerEnter) + 26 * exit, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOLVER PERSONA',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  badge.title,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'You solved ${reportData.problemSolved} problems and stacked ${reportData.pointGained} points. That is a signature run.',
                  style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(badge.tags.length, (index) {
                  final isLeft = index % 2 == 0;
                  final itemEnter =
                      _stagger(enter, 0.08 + index * 0.14, 0.68 + index * 0.14);
                  final dir = isLeft ? -1.0 : 1.0;
                  final dx = dir * 110.0 * (1.0 - itemEnter) + dir * 85.0 * exit;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Align(
                      alignment: Alignment(isLeft ? -0.25 : 0.25, 0),
                      child: Opacity(
                        opacity: itemEnter,
                        child: Transform.translate(
                          offset: Offset(dx, 0),
                          child: Container(
                            width: cardWidth,
                            constraints: const BoxConstraints(
                              minHeight: 50,
                              maxHeight: 90,
                            ),
                            child: SubMetricCard(
                              whatsinside: Center(
                                child: Text(
                                  badge.tags[index],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// TopPercentilePage (第三页：由小放大 + 百分位进度条随滑动动态填充)
class TopPercentilePage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const TopPercentilePage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final solvedPercent = (reportData.problemSolvedPercent * 100).round();
    final pointsPercent = (reportData.pointGainedPercent * 100).round();
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.85, 550.0);

    final headerEnter = _stagger(enter, 0.0, 0.55);
    final card1Enter = _stagger(enter, 0.12, 0.72);
    final card2Enter = _stagger(enter, 0.28, 0.90);
    final bar1Fill = _stagger(enter, 0.25, 0.92);
    final bar2Fill = _stagger(enter, 0.38, 1.0);
    final exitScale = 1.0 - 0.14 * exit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.scale(
            scale: (0.90 + 0.10 * headerEnter) * exitScale,
            alignment: Alignment.centerLeft,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PERCENTILE RANKING',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Top Percentile Power',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'When it comes to problems solved and points gained, you stood above the crowd.',
                  style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  'You’re building your own era on TopsOJ. Keep stacking highlights.',
                  style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: card1Enter,
                  child: Transform.scale(
                    scale: (0.76 + 0.24 * card1Enter) * exitScale,
                    child: Container(
                      width: cardWidth,
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: SubMetricCard(
                        whatsinside: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              value: reportData.problemSolvedPercent * bar1Fill,
                              backgroundColor: const Color(0x1FFFFFFF),
                              color: const Color(0xFFF7B3D7),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '$solvedPercent% of users solved fewer problems than you.',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Opacity(
                  opacity: card2Enter,
                  child: Transform.scale(
                    scale: (0.76 + 0.24 * card2Enter) * exitScale,
                    child: Container(
                      width: cardWidth,
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: SubMetricCard(
                        whatsinside: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              value: reportData.pointGainedPercent * bar2Fill,
                              backgroundColor: const Color(0x1FFFFFFF),
                              color: const Color(0xFF89F2FF),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '$pointsPercent% of users earned fewer points than you.',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// MostAttemptedPage (第四页：3D 透视翻转揭示入场，向后倾倒退场)
class MostAttemptedPage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const MostAttemptedPage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.85, 550.0);

    final headerEnter = _stagger(enter, 0.0, 0.55);
    final cardEnter = _stagger(enter, 0.15, 0.95);
    final tiltAngle = (1.0 - cardEnter) * 0.60 - exit * 0.48;
    final cardScale = (0.82 + 0.18 * cardEnter) * (1.0 - 0.14 * exit);

    final cardTransform = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateX(tiltAngle)
      ..scale(cardScale, cardScale, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(0, -20 * (1.0 - headerEnter) - 18 * exit),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRIND & GRIT',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Most Attempted Challenge',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'The single problem that pushed you to your limits this year.',
                  style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Opacity(
              opacity: cardEnter,
              child: Transform(
                alignment: Alignment.center,
                transform: cardTransform,
                child: Container(
                  width: cardWidth,
                  constraints: const BoxConstraints(maxHeight: 160),
                  child: reportData.mostAttemptedProblemName != null
                      ? SubMetricCard(
                          whatsinside: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProblemPage(
                                        problemId: reportData.mostAttemptedProblemId ?? "",
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  reportData.mostAttemptedProblemName!,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF89F2FF),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${reportData.numAttemptsMostAttempted} attempts logged.',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : const SubMetricCard(
                          whatsinside: Center(
                            child: Text('No most attempted highlight logged.'),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// RatingHighsPage (第五页：自下而上攀升登顶入场，向上浮升退场，呼应 Rating 折线攀升)
class RatingHighsPage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const RatingHighsPage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.85, 550.0);

    final headerEnter = _stagger(enter, 0.0, 0.55);
    final cardEnter = _stagger(enter, 0.16, 0.95);
    final cardDy = 92.0 * (1.0 - cardEnter) - 68.0 * exit;
    final cardScale = (0.86 + 0.14 * cardEnter) * (1.0 + 0.04 * exit);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(0, 26 * (1.0 - headerEnter) - 24 * exit),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RATING HIGHS',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Rating Highs',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  reportData.highestRating <= 0
                      ? 'Unrated this year. Next contest, next glow-up.'
                      : 'Your maximum rating reached across competitive rounds.',
                  style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Opacity(
              opacity: cardEnter,
              child: Transform.translate(
                offset: Offset(0, cardDy),
                child: Transform.scale(
                  scale: cardScale,
                  child: Container(
                    width: cardWidth,
                    constraints: const BoxConstraints(maxHeight: 160),
                    child: reportData.highestRating > 0
                        ? SubMetricCard(
                            whatsinside: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Peak Rating: ${reportData.highestRating}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFF7B3D7),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Contest: ${reportData.highestRatingContestName ?? "--"}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Ranking at Peak: #${reportData.highestRatingRanking}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          )
                        : const SubMetricCard(
                            whatsinside: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Peak Contest: --'),
                                SizedBox(height: 4),
                                Text('Ranking at Peak: --'),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ContestHighlightsPage (第六页：中轴横向展开入场，向中轴收束退场，呼应赛程树)
class ContestHighlightsPage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const ContestHighlightsPage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.85, 550.0);

    final headerEnter = _stagger(enter, 0.0, 0.55);
    final cardEnter = _stagger(enter, 0.14, 0.94);
    final scaleX = (0.42 + 0.58 * cardEnter) * (1.0 - 0.45 * exit);
    final scaleY = (0.90 + 0.10 * cardEnter) * (1.0 - 0.08 * exit);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(34 * (1.0 - headerEnter) - 34 * exit, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ARENA RUNS',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Contest Highlights',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  reportData.numContestParticipated > 0
                      ? 'You jumped into ${reportData.numContestParticipated} contests.'
                      : 'No contest runs this year. The arena awaits.',
                  style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Opacity(
              opacity: cardEnter,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                child: Container(
                  width: cardWidth,
                  constraints: const BoxConstraints(maxHeight: 160),
                  child: reportData.numContestParticipated > 0
                      ? SubMetricCard(
                          whatsinside: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Best Placement: #${reportData.highestContestRanking}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF89F2FF),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Top Contest: ${reportData.highestRankingContestName ?? "--"}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : const SubMetricCard(
                          whatsinside: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Best Placement: --'),
                              SizedBox(height: 4),
                              Text('Top Contest: --'),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// TimelinePage (第七页：错峰斜角旋转卡片落入，斜向飘散退场)
class TimelinePage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const TimelinePage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final activeMonth = monthNames[reportData.mostActiveMonth] ?? '--';
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.75, 480.0);
    final headerEnter = _stagger(enter, 0.0, 0.55);

    final items = [
      _TimelineData(
        title: 'Most Active Day',
        subtitle: '$reportYear.${reportData.mostActiveDate ?? "--"}',
        details: '${reportData.mostActiveDateSolved} solves, ${reportData.mostActiveDatePoint} points',
        note: 'You were really on the grind that day',
      ),
      _TimelineData(
        title: 'Most Active Month',
        subtitle: activeMonth,
        details: '${reportData.mostActiveMonthSolved} solves, ${reportData.mostActiveMonthPoint} points',
        note: 'What an exciting month!',
      ),
      _TimelineData(
        title: 'Earliest Win',
        subtitle: 'At ${reportData.earliestSubmission ?? "--"}',
        details: reportData.earliestSubmitProblemName ?? 'No early submission highlight logged.',
        note: 'That\'s an early hit!',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(0, -16 * (1.0 - headerEnter) - 20 * exit),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TIMELINE',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Your Most Electric Moments',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'A timestamped record of your peak momentum moments.',
                  style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(items.length, (index) {
                  final isLeft = index % 2 == 0;
                  final item = items[index];
                  final itemEnter =
                      _stagger(enter, 0.08 + index * 0.14, 0.66 + index * 0.14);
                  final sign = isLeft ? -1.0 : 1.0;
                  final angle =
                      sign * 0.10 * (1.0 - itemEnter) - sign * 0.08 * exit;
                  final dx = sign * 52.0 * (1.0 - itemEnter) + sign * 64.0 * exit;
                  final dy = 56.0 * (1.0 - itemEnter) - 42.0 * exit;
                  final scale = (0.78 + 0.22 * itemEnter) * (1.0 - 0.10 * exit);

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Align(
                      alignment: Alignment(isLeft ? -0.22 : 0.22, 0),
                      child: Opacity(
                        opacity: itemEnter,
                        child: Transform.translate(
                          offset: Offset(dx, dy),
                          child: Transform.rotate(
                            angle: angle,
                            child: Transform.scale(
                              scale: scale,
                              child: Container(
                                width: cardWidth,
                                constraints: const BoxConstraints(maxHeight: 130),
                                child: SubMetricCard(
                                  whatsinside: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.subtitle,
                                        style: const TextStyle(
                                          color: Color(0xFF89F2FF),
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        item.details,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        item.note,
                                        style: const TextStyle(
                                          color: Color(0xB3FFFFFF),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineData {
  final String title;
  final String subtitle;
  final String details;
  final String note;

  _TimelineData({
    required this.title,
    required this.subtitle,
    required this.details,
    required this.note,
  });
}

// SummaryPage (第八页：终章景深放大与轻透视展开入场)
class SummaryPage extends StatelessWidget {
  final AnnualReportData reportData;
  final double enter;
  final double exit;

  const SummaryPage({
    super.key,
    required this.reportData,
    this.enter = 1.0,
    this.exit = 0.0,
  });

  String getSummary() {
    final badge = getSolverBadge(reportData.problemSolved);
    return 'TopsOJ Wrapped $reportYear: ${badge.title}. ${reportData.problemSolved} problems solved, ${reportData.pointGained} points, ${reportData.daysSpent} active days. Peak rating ${reportData.highestRating > 0 ? reportData.highestRating.toString() : "unrated"}.';
  }

  @override
  Widget build(BuildContext context) {
    final summary = getSummary();
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = min(screenWidth * 0.85, 650.0);

    final headerEnter = _stagger(enter, 0.0, 0.55);
    final summaryEnter = _stagger(enter, 0.14, 0.78);
    final highlightsEnter = _stagger(enter, 0.28, 0.96);

    Matrix4 depthMatrix(double p) {
      final s = (0.76 + 0.24 * p) * (1.0 - 0.10 * exit);
      return Matrix4.identity()
        ..setEntry(3, 2, 0.001)
        ..rotateX((1.0 - p) * 0.24)
        ..scale(s, s, 1.0);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: headerEnter,
          child: Transform.translate(
            offset: Offset(0, -18 * (1.0 - headerEnter)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WRAP UP',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.8,
                    color: Color(0xFF89F2FF),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Your Wrapped Summary',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE84C78),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: summary));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Summary copied!')),
                          );
                        }
                      },
                      child: const Text('Copy Summary', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE84C78),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Back', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Center(
              child: Column(
                children: [
                  Opacity(
                    opacity: summaryEnter,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: depthMatrix(summaryEnter),
                      child: Container(
                        width: cardWidth,
                        child: SubMetricCard(
                          whatsinside: Text(
                            summary,
                            style: const TextStyle(fontSize: 15, height: 1.4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Opacity(
                    opacity: highlightsEnter,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: depthMatrix(highlightsEnter),
                      child: Container(
                        width: cardWidth,
                        child: SubMetricCard(
                          whatsinside: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'All Highlights',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF89F2FF),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text('Problems Solved: ${reportData.problemSolved} (${(reportData.problemSolvedPercent * 100).round()}% percentile)'),
                              Text('Points Collected: ${reportData.pointGained} (${(reportData.pointGainedPercent * 100).round()}% percentile)'),
                              Text('Days Activated: ${reportData.daysSpent}'),
                              Text('Most Attempted: ${reportData.mostAttemptedProblemName ?? "--"} (${reportData.numAttemptsMostAttempted} attempts)'),
                              Text('Highest Rating: ${reportData.highestRating > 0 ? reportData.highestRating : "Unrated"}'),
                              Text('Highest Rating Contest: ${reportData.highestRatingContestName ?? "--"}'),
                              Text('Highest Rating Ranking: #${reportData.highestRatingRanking}'),
                              Text('Contests Participated: ${reportData.numContestParticipated}'),
                              Text('Highest Contest Ranking: #${reportData.highestContestRanking}'),
                              Text('Highest Ranking Contest: ${reportData.highestRankingContestName ?? "--"}'),
                              Text('Most Active Day: $reportYear.${reportData.mostActiveDate ?? "--"} (${reportData.mostActiveDateSolved} solves, ${reportData.mostActiveDatePoint} points)'),
                              Text('Most Active Month: ${monthNames[reportData.mostActiveMonth] ?? "--"} (${reportData.mostActiveMonthSolved} solves, ${reportData.mostActiveMonthPoint} points)'),
                              Text('Earliest Win: At ${reportData.earliestSubmission ?? "--"}, solved ${reportData.earliestSubmitProblemName ?? "--"}'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
