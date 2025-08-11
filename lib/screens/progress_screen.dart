import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/storage_service.dart';
import '../models/workout.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late List<Workout> _workouts;

  @override
  void initState() {
    super.initState();
    _workouts = StorageService.getWorkouts();
  }

  Map<DateTime, double> _mapDatesToX(List<DateTime> dates) {
    if (dates.isEmpty) return {};
    final sorted = dates.toSet().toList()..sort();
    final firstDate = sorted.first;
    final map = <DateTime, double>{};
    for (var date in sorted) {
      map[date] = date.difference(firstDate).inDays.toDouble();
    }
    return map;
  }

  List<FlSpot> _getStrengthSpots() {
    final Map<DateTime, double> totals = {};

    for (var workout in _workouts.where((w) => w.type == "Strength")) {
      final date =
          DateTime(workout.date.year, workout.date.month, workout.date.day);
      double volume = 0;
      for (var ex in workout.exercises) {
        for (int i = 0; i < ex.weights.length; i++) {
          volume += (ex.weights[i] * ex.reps[i]);
        }
      }
      totals[date] = (totals[date] ?? 0) + volume;
    }

    final dateToX = _mapDatesToX(totals.keys.toList());
    return totals.entries.map((e) => FlSpot(dateToX[e.key]!, e.value)).toList()
      ..sort((a, b) => a.x.compareTo(b.x));
  }

  List<FlSpot> _getCardioSpots() {
    final Map<DateTime, double> totals = {};

    for (var workout in _workouts.where((w) => w.type == "Cardio")) {
      final date =
          DateTime(workout.date.year, workout.date.month, workout.date.day);
      double durationTotal = 0;
      for (var ex in workout.exercises) {
        for (var dur in ex.durations) {
          durationTotal += dur.toDouble();
        }
      }
      totals[date] = (totals[date] ?? 0) + durationTotal;
    }

    final dateToX = _mapDatesToX(totals.keys.toList());
    return totals.entries.map((e) => FlSpot(dateToX[e.key]!, e.value)).toList()
      ..sort((a, b) => a.x.compareTo(b.x));
  }

  Widget _bottomTitleWidgets(double value, TitleMeta meta,
      Map<double, DateTime> xToDate, TextStyle style) {
    final date = xToDate[value];
    if (date == null) return const SizedBox.shrink();
    final text = DateFormat('MM/dd').format(date);
    return SideTitleWidget(
        axisSide: meta.axisSide, child: Text(text, style: style));
  }

  @override
  Widget build(BuildContext context) {
    final strengthSpots = _getStrengthSpots();
    final cardioSpots = _getCardioSpots();

    Map<double, DateTime> strengthXToDate = {};
    if (strengthSpots.isNotEmpty) {
      final firstDate = _workouts
          .where((w) => w.type == "Strength")
          .map((w) => DateTime(w.date.year, w.date.month, w.date.day))
          .toSet()
          .toList()
        ..sort();
      final dateToX = _mapDatesToX(firstDate);
      strengthXToDate = {
        for (var entry in dateToX.entries) entry.value: entry.key
      };
    }

    Map<double, DateTime> cardioXToDate = {};
    if (cardioSpots.isNotEmpty) {
      final firstDate = _workouts
          .where((w) => w.type == "Cardio")
          .map((w) => DateTime(w.date.year, w.date.month, w.date.day))
          .toSet()
          .toList()
        ..sort();
      final dateToX = _mapDatesToX(firstDate);
      cardioXToDate = {
        for (var entry in dateToX.entries) entry.value: entry.key
      };
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Charts'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            'assets/images/progress.png', // Ensure asset is declared in pubspec.yaml
            fit: BoxFit.cover,
          ),

          // Foreground content
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Strength Progress (Total Volume)",
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: strengthSpots.isEmpty
                      ? Center(
                          child: Text("No strength workouts logged yet.",
                              style: theme.textTheme.bodyMedium))
                      : LineChart(
                          LineChartData(
                            minX: strengthSpots.first.x,
                            maxX: strengthSpots.last.x,
                            lineBarsData: [
                              LineChartBarData(
                                spots: strengthSpots,
                                isCurved: true,
                                color: theme.colorScheme.primary,
                                barWidth: 3,
                                dotData: FlDotData(show: true),
                              )
                            ],
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) =>
                                      _bottomTitleWidgets(
                                          value,
                                          meta,
                                          strengthXToDate,
                                          theme.textTheme.bodySmall!),
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: null,
                                ),
                              ),
                              rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(show: true),
                            borderData: FlBorderData(show: true),
                          ),
                        ),
                ),
                const SizedBox(height: 32),
                Text(
                  "Cardio Progress (Total Duration in Minutes)",
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: cardioSpots.isEmpty
                      ? Center(
                          child: Text("No cardio workouts logged yet.",
                              style: theme.textTheme.bodyMedium))
                      : LineChart(
                          LineChartData(
                            minX: cardioSpots.first.x,
                            maxX: cardioSpots.last.x,
                            lineBarsData: [
                              LineChartBarData(
                                spots: cardioSpots,
                                isCurved: true,
                                color: Colors.green[700] ?? Colors.green,
                                barWidth: 3,
                                dotData: FlDotData(show: true),
                              )
                            ],
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) =>
                                      _bottomTitleWidgets(
                                          value,
                                          meta,
                                          cardioXToDate,
                                          theme.textTheme.bodySmall!),
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                    showTitles: true, interval: null),
                              ),
                              rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false)),
                            ),
                            gridData: FlGridData(show: true),
                            borderData: FlBorderData(show: true),
                          ),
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
