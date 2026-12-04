import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/exercise_data.dart';
import '../models/models.dart';
import '../providers/workout_provider.dart';
import '../theme.dart';
import 'workout_player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(String name) {
    final hour = DateTime.now().hour;
    var base = 'Good evening!';
    if (hour < 12) {
      base = 'Good morning!';
    } else if (hour < 17) {
      base = 'Good afternoon!';
    }
    if (name.trim().isNotEmpty) {
      return base.replaceFirst('!', ', ${name.trim()}!');
    }
    return base;
  }

  void _launchQuick(BuildContext context, String quickId) {
    final workout = workouts.firstWhere((w) => w.quickId == quickId);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(workout: workout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final progress = provider.progress;
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final completedToday = progress.completedDates.contains(todayStr);

    final todayWorkouts = completedToday ? 1 : 0;
    final avgCals = progress.totalWorkouts > 0
        ? (progress.totalCalories / progress.totalWorkouts).round()
        : 0;
    final avgMins = progress.totalWorkouts > 0
        ? (progress.totalMinutes / progress.totalWorkouts).round()
        : 0;

    final quote =
        motivationQuotes[now.day % motivationQuotes.length];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(provider.userName),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Let's Burn 🔥",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        '${progress.currentStreak}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Today's Stats
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: '⚡',
                    value: '${completedToday ? avgCals : 0}',
                    label: 'CALORIES',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: '⏱️',
                    value: '${completedToday ? avgMins : 0}',
                    label: 'MINUTES',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: '🏋️',
                    value: '$todayWorkouts',
                    label: 'WORKOUTS',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // Quick Start
            const Text(
              'Quick Start',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
              children: [
                _QuickCard(
                  emoji: '🎯',
                  name: 'Belly Blaster',
                  time: '15 min',
                  topColor: AppColors.accent,
                  onTap: () => _launchQuick(context, 'belly'),
                ),
                _QuickCard(
                  emoji: '🔄',
                  name: 'Love Handle Killer',
                  time: '12 min',
                  topColor: AppColors.accent2,
                  onTap: () => _launchQuick(context, 'love'),
                ),
                _QuickCard(
                  emoji: '⚡',
                  name: 'HIIT Core Burn',
                  time: '20 min',
                  topColor: AppColors.accent3,
                  onTap: () => _launchQuick(context, 'hiit'),
                ),
                _QuickCard(
                  emoji: '🔥',
                  name: 'Full Core Assault',
                  time: '30 min',
                  topColor: AppColors.purple,
                  onTap: () => _launchQuick(context, 'full'),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // This Week
            const Text(
              'This Week',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            _WeekCalendar(completedDates: progress.completedDates),

            const SizedBox(height: 26),

            // Motivation
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accent.withValues(alpha: 0.12),
                    AppColors.accent2.withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      quote,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final String emoji;
  final String name;
  final String time;
  final Color topColor;
  final VoidCallback onTap;

  const _QuickCard({
    required this.emoji,
    required this.name,
    required this.time,
    required this.topColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: topColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 28)),
                    const Spacer(),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekCalendar extends StatelessWidget {
  final List<String> completedDates;

  const _WeekCalendar({required this.completedDates});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayOfWeek = now.weekday % 7; // 0 = Sun
    const labels = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    return Row(
      children: List.generate(7, (i) {
        final date = now.subtract(Duration(days: dayOfWeek - i));
        final dateStr =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        final isToday = i == dayOfWeek;
        final isDone = completedDates.contains(dateStr);

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 6 ? 6 : 0),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.green.withValues(alpha: 0.15)
                  : isToday
                      ? AppColors.accent.withValues(alpha: 0.12)
                      : AppColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDone
                    ? AppColors.green.withValues(alpha: 0.4)
                    : isToday
                        ? AppColors.accent
                        : Colors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Column(
              children: [
                Text(
                  labels[i],
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${date.day}${isDone ? '✓' : ''}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isDone ? AppColors.green : AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
