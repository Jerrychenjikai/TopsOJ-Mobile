import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:TopsOJ/basic_func.dart';
import 'package:TopsOJ/login_page.dart';
import 'package:TopsOJ/basic/ui_basic.dart';

import 'annual_wrap_background.dart';
import 'annual_wrap_subpages.dart';

// Assume the base URL for API, replace with actual domain
const String baseUrl = 'https://topsoj.com'; // Replace with actual domain
const int reportYear = 2025; // Or get from context, here hardcoded as example
String username = 'YourUsername'; // Replace with actual session username
const bool isPreview = false; // Set based on context

// Model for API data
class AnnualReportData {
  final int problemSolved;
  final int pointGained;
  final int daysSpent;
  final double problemSolvedPercent;
  final double pointGainedPercent;
  final int numAttemptsMostAttempted;
  final String? mostAttemptedProblemName;
  final String? mostAttemptedProblemId;
  final int highestRating;
  final String? highestRatingContestName;
  final int highestRatingRanking;
  final int numContestParticipated;
  final int highestContestRanking;
  final String? highestRankingContestName;
  final String? mostActiveDate;
  final int mostActiveDateSolved;
  final int mostActiveDatePoint;
  final int mostActiveMonth;
  final int mostActiveMonthSolved;
  final int mostActiveMonthPoint;
  final String? earliestSubmission;
  final String? earliestSubmitProblemName;
  final String? earliestSubmitProblemId;

  AnnualReportData({
    required this.problemSolved,
    required this.pointGained,
    required this.daysSpent,
    required this.problemSolvedPercent,
    required this.pointGainedPercent,
    required this.numAttemptsMostAttempted,
    this.mostAttemptedProblemName,
    this.mostAttemptedProblemId,
    required this.highestRating,
    this.highestRatingContestName,
    required this.highestRatingRanking,
    required this.numContestParticipated,
    required this.highestContestRanking,
    this.highestRankingContestName,
    this.mostActiveDate,
    required this.mostActiveDateSolved,
    required this.mostActiveDatePoint,
    required this.mostActiveMonth,
    required this.mostActiveMonthSolved,
    required this.mostActiveMonthPoint,
    this.earliestSubmission,
    this.earliestSubmitProblemName,
    this.earliestSubmitProblemId,
  });

  factory AnnualReportData.fromJson(Map<String, dynamic> json) {
    return AnnualReportData(
      problemSolved: json['problem solved'] ?? 0,
      pointGained: json['point gained'] ?? 0,
      daysSpent: json['days spent'] ?? 0,
      problemSolvedPercent: (json['problem solved %'] ?? 0.0).toDouble(),
      pointGainedPercent: (json['point gained %'] ?? 0.0).toDouble(),
      numAttemptsMostAttempted: json['# of attempts on most attempted problem'] ?? 0,
      mostAttemptedProblemName: json['most attempted problem name'],
      mostAttemptedProblemId: json['most attempted problem id'],
      highestRating: json['highest rating'] ?? 0,
      highestRatingContestName: json['highest rating contest name'],
      highestRatingRanking: json['highest rating ranking'] ?? 0,
      numContestParticipated: json['# of contest participated'] ?? 0,
      highestContestRanking: json['highest contest ranking'] ?? 0,
      highestRankingContestName: json['highest ranking contest name'],
      mostActiveDate: json['most active date'],
      mostActiveDateSolved: json['most active date solved'] ?? 0,
      mostActiveDatePoint: json['most active date point'] ?? 0,
      mostActiveMonth: json['most active month'] ?? 0,
      mostActiveMonthSolved: json['most active month solved'] ?? 0,
      mostActiveMonthPoint: json['most active month point'] ?? 0,
      earliestSubmission: json['earliest submission'],
      earliestSubmitProblemName: json['earliest submit problem name'],
      earliestSubmitProblemId: json['earliest submit problem id'],
    );
  }
}

// Solver Badge logic
class SolverBadge {
  final String title;
  final List<String> tags;

  SolverBadge(this.title, this.tags);
}

SolverBadge getSolverBadge(int count) {
  if (count >= 1200) {
    return SolverBadge('Legendary Problem Conqueror', ['Boss-level consistency', 'All-out grind', 'Stacked W streak']);
  } else if (count >= 800) {
    return SolverBadge('Relentless Solver', ['Heavy volume', 'High discipline', 'Momentum merchant']);
  } else if (count >= 500) {
    return SolverBadge('Precision Pace Setter', ['Smart efficiency', 'Tactical streaks', 'Problem hunter']);
  } else if (count >= 200) {
    return SolverBadge('Rising Strategist', ['Growth arc', 'Intentional practice', 'Momentum builder']);
  } else {
    return SolverBadge('Curious Challenger', ['Exploration mode', 'First sparks', 'Story just starting']);
  }
}

String getMomentumLabel(int intensity) {
  if (intensity >= 45) return 'Galaxy-bright momentum';
  if (intensity >= 30) return 'Steady cosmic drift';
  if (intensity >= 15) return 'Momentum warming up';
  return 'Every journey starts small — next year is yours';
}

const Map<int, String> monthNames = {
  1: 'January', 2: 'February', 3: 'March', 4: 'April',
  5: 'May', 6: 'June', 7: 'July', 8: 'August',
  9: 'September', 10: 'October', 11: 'November', 12: 'December',
};

class AnnualReportPage extends StatefulWidget {
  const AnnualReportPage({super.key});

  @override
  State<AnnualReportPage> createState() => _AnnualReportPageState();
}

class _AnnualReportPageState extends State<AnnualReportPage> with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  double _scrollOffset = 0.0;
  Future<Map<String, dynamic>?>? _dataFuture;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(() {
      setState(() {
        _scrollOffset = _pageController.offset;
      });
    });
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _dataFuture = fetchData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>?> fetchData() async {
    var s = await checkLogin();
    if(s == null){
      final success = await popLogin(context);
      if (success != true) {
        return null;
      }
      s = await checkLogin();
    }
    String apiKey = s['apikey'];
    username = s['username'];
    var headers = {'Authorization': 'Bearer $apiKey'};

    try {
      final response = await http.get(Uri.parse('$baseUrl/api/annualreport/$reportYear'), headers: headers);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == 'success') {
          return json['data'];
        }
      }
    } catch (e) {
      print("error");
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DefaultTextStyle(
        style: const TextStyle(color: Colors.white70),
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromRGBO(107, 38, 37, 1.0),
              brightness: Brightness.dark,
            ).copyWith(
              onSurface: Colors.white70,
              onBackground: Colors.white70,
            ),
            textTheme: Theme.of(context).textTheme.copyWith(
              bodyLarge: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
              bodyMedium: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
              bodySmall: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
              displayLarge: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white70),
              headlineLarge: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white70),
              headlineMedium: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white70),
              labelMedium: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white70),
              titleMedium: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white70),
            ),
            chipTheme: Theme.of(context).chipTheme.copyWith(
              labelStyle: Theme.of(context).chipTheme.labelStyle?.copyWith(color: Colors.white70),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white70,
              ),
            ),
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              color: Colors.white70,
            ),
          ),
          child: FutureBuilder<Map<String, dynamic>?>(
            future: _dataFuture,
            builder: (context, snapshot) {
              final Widget content;
              if (snapshot.connectionState == ConnectionState.waiting) {
                content = LoadingPage(
                  key: const ValueKey('loading'),
                  animation: _animationController,
                );
              } else {
                final data = snapshot.data;
                if (data == null || (data['problem solved'] ?? 0) <= 0) {
                  content = InactivePage(
                    key: const ValueKey('inactive'),
                    animation: _animationController,
                  );
                } else {
                  final reportData = AnnualReportData.fromJson(data);
                  final backgroundPainter = BackgroundPainter(
                    animation: _animationController,
                    scrollOffset: _scrollOffset,
                  );

                  content = LiquidGlassScope(
                    key: const ValueKey('report'),
                    painter: backgroundPainter,
                    snapshotConfig: SnapshotConfig(contrastReduction: 0.0),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(painter: backgroundPainter),
                        ),
                        PageView(
                          controller: _pageController,
                          scrollDirection: Axis.vertical,
                          children: [
                            HeroPage(reportData: reportData),
                            SolverPersonaPage(reportData: reportData),
                            TopPercentilePage(reportData: reportData),
                            MostAttemptedPage(reportData: reportData),
                            RatingHighsPage(reportData: reportData),
                            ContestHighlightsPage(reportData: reportData),
                            TimelinePage(reportData: reportData),
                            SummaryPage(reportData: reportData),
                          ],
                        ),
                      ],
                    ),
                  );
                }
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 700),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final scaleAnimation = Tween<double>(
                    begin: 0.96,
                    end: 1.0,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  );
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: scaleAnimation,
                      child: child,
                    ),
                  );
                },
                child: content,
              );
            },
          ),
        ),
      ),
    );
  }
}
