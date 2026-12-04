import 'package:flutter/material.dart';
import '../data/exercise_data.dart';
import '../models/models.dart';
import '../theme.dart';
import 'workout_player_screen.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  Difficulty? _selectedDifficulty;

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedDifficulty == null
        ? workouts
        : workouts.where((w) => w.difficulty == _selectedDifficulty).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text(
              'Workout Plans',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 14),
            child: Text(
              'Choose your burn level',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ),

          // Difficulty filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _selectedDifficulty == null,
                  onTap: () => setState(() => _selectedDifficulty = null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Beginner',
                  selected: _selectedDifficulty == Difficulty.beginner,
                  onTap: () =>
                      setState(() => _selectedDifficulty = Difficulty.beginner),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Intermediate',
                  selected: _selectedDifficulty == Difficulty.intermediate,
                  onTap: () => setState(
                      () => _selectedDifficulty = Difficulty.intermediate),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Advanced',
                  selected: _selectedDifficulty == Difficulty.advanced,
                  onTap: () =>
                      setState(() => _selectedDifficulty = Difficulty.advanced),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final w = filtered[index];
                final totalCals = w.exerciseIds.fold<int>(
                  0,
                  (sum, id) => sum + getExerciseById(id).caloriesBurned,
                );

                return _WorkoutCard(
                  workout: w,
                  estimatedCalories: totalCals,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkoutPlayerScreen(workout: w),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final Workout workout;
  final int estimatedCalories;
  final VoidCallback onTap;

  const _WorkoutCard({
    required this.workout,
    required this.estimatedCalories,
    required this.onTap,
  });

  Color get _diffColor => switch (workout.difficulty) {
        Difficulty.beginner => AppColors.green,
        Difficulty.intermediate => AppColors.yellow,
        Difficulty.advanced => AppColors.accent2,
      };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(workout.emoji, style: const TextStyle(fontSize: 32)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _diffColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    workout.difficulty.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: _diffColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              workout.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              workout.description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _MetaText('⏱️ ${workout.estimatedMinutes} min'),
                const SizedBox(width: 16),
                _MetaText('🏋️ ${workout.exerciseIds.length} exercises'),
                const SizedBox(width: 16),
                _MetaText('🔥 ~$estimatedCalories cal'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  final String text;
  const _MetaText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
    );
  }
}
