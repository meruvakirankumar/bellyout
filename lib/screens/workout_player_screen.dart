import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../data/exercise_data.dart';
import '../models/models.dart';
import '../providers/workout_provider.dart';
import '../theme.dart';
import '../widgets/exercise_animation.dart';

enum _PlayerPhase { ready, exercise, rest, complete }

class WorkoutPlayerScreen extends StatefulWidget {
  final Workout workout;

  const WorkoutPlayerScreen({super.key, required this.workout});

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  late final List<Exercise> _exercises;
  int _currentIndex = 0;
  _PlayerPhase _phase = _PlayerPhase.ready;
  Timer? _timer;
  int _timeLeft = 5;
  int _totalDuration = 5;
  bool _isPaused = false;
  late final DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _exercises = widget.workout.exerciseIds.map(getExerciseById).toList();
    _startTime = DateTime.now();
    _startReadyPhase();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _feedback({bool heavy = false}) {
    final provider = context.read<WorkoutProvider>();
    if (provider.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
    if (provider.vibrateEnabled) {
      heavy ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
    }
  }

  void _startReadyPhase() {
    _timer?.cancel();
    setState(() {
      _phase = _PlayerPhase.ready;
      _timeLeft = 5;
      _totalDuration = 5;
    });
    _runTimer(() {
      _feedback(heavy: true);
      _startExercisePhase();
    });
  }

  void _startExercisePhase() {
    _timer?.cancel();
    final ex = _exercises[_currentIndex];
    setState(() {
      _phase = _PlayerPhase.exercise;
      _timeLeft = ex.durationSeconds;
      _totalDuration = ex.durationSeconds;
    });
    _runTimer(() {
      _feedback(heavy: true);
      if (_currentIndex >= _exercises.length - 1) {
        _completeWorkout();
      } else {
        _startRestPhase();
      }
    });
  }

  void _startRestPhase() {
    _timer?.cancel();
    final restSeconds = context.read<WorkoutProvider>().restTimeSeconds;
    setState(() {
      _phase = _PlayerPhase.rest;
      _timeLeft = restSeconds;
      _totalDuration = restSeconds;
    });
    _runTimer(() {
      _currentIndex++;
      _startReadyPhase();
    });
  }

  void _completeWorkout() {
    _timer?.cancel();
    final elapsedSeconds = DateTime.now().difference(_startTime).inSeconds;
    final minutes = math.max(1, (elapsedSeconds / 60).round());
    final calories = _exercises.fold<int>(0, (sum, e) => sum + e.caloriesBurned);

    context.read<WorkoutProvider>().completeWorkout(
          calories: calories,
          minutes: minutes,
        );
    _feedback(heavy: true);
    setState(() {
      _phase = _PlayerPhase.complete;
    });
  }

  void _runTimer(VoidCallback onDone) {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_isPaused) return;
      if (_timeLeft <= 1) {
        t.cancel();
        onDone();
      } else {
        setState(() => _timeLeft--);
        if (_timeLeft <= 3) _feedback();
      }
    });
  }

  void _next() {
    _timer?.cancel();
    if (_currentIndex < _exercises.length - 1) {
      setState(() => _currentIndex++);
      _startReadyPhase();
    } else {
      _completeWorkout();
    }
  }

  void _prev() {
    if (_currentIndex <= 0) return;
    _timer?.cancel();
    setState(() => _currentIndex--);
    _startReadyPhase();
  }

  void _skipRest() {
    _timer?.cancel();
    setState(() => _currentIndex++);
    _startReadyPhase();
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final currentEx = _exercises[_currentIndex];
    final progress = (_currentIndex + 1) / _exercises.length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.08),
                    ),
                    icon: const Icon(Icons.close, color: AppColors.text),
                  ),
                  Expanded(
                    child: Text(
                      widget.workout.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${_currentIndex + 1}/${_exercises.length}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: switch (_phase) {
                    _PlayerPhase.ready => _buildReady(currentEx),
                    _PlayerPhase.exercise => _buildExercise(currentEx),
                    _PlayerPhase.rest => _buildRest(),
                    _PlayerPhase.complete => _buildComplete(),
                  },
                ),
              ),
            ),

            // Controls
            if (_phase != _PlayerPhase.complete)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ControlCircle(
                      icon: Icons.skip_previous_rounded,
                      onTap: _currentIndex > 0 ? _prev : null,
                    ),
                    const SizedBox(width: 24),
                    _ControlCircle(
                      icon: _isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      size: 64,
                      isPrimary: true,
                      onTap: () => setState(() => _isPaused = !_isPaused),
                    ),
                    const SizedBox(width: 24),
                    _ControlCircle(
                      icon: Icons.skip_next_rounded,
                      onTap: _next,
                    ),
                  ],
                ),
              ),

            // Bottom progress bar
            LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReady(Exercise ex) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Get Ready!',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        ExerciseAnimationWidget(exerciseId: ex.id, size: 120),
        const SizedBox(height: 12),
        Text(
          ex.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 32),
        _RingTimer(
          secondsLeft: _timeLeft,
          totalSeconds: _totalDuration,
          size: 130,
          fontSize: 42,
        ),
      ],
    );
  }

  Widget _buildExercise(Exercise ex) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExerciseAnimationWidget(exerciseId: ex.id, size: 132),
        const SizedBox(height: 12),
        Text(
          ex.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'TARGETS: ${ex.target.label.toUpperCase()}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 18),
        _RingTimer(
          secondsLeft: _timeLeft,
          totalSeconds: _totalDuration,
          size: 165,
          fontSize: 48,
          subtitle: 'SECONDS',
        ),
        const SizedBox(height: 18),
        Text(
          ex.tip,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildRest() {
    final nextEx = _exercises[_currentIndex + 1];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('😮‍💨', style: TextStyle(fontSize: 52)),
        const SizedBox(height: 8),
        const Text(
          'Rest',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 24),
        _RingTimer(
          secondsLeft: _timeLeft,
          totalSeconds: _totalDuration,
          size: 130,
          fontSize: 42,
        ),
        const SizedBox(height: 24),
        const Text(
          'Up Next:',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          '${nextEx.emoji} ${nextEx.name}',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.tonal(
          onPressed: _skipRest,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            foregroundColor: AppColors.text,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('Skip Rest →'),
        ),
      ],
    );
  }

  Widget _buildComplete() {
    final elapsed = DateTime.now().difference(_startTime).inSeconds;
    final calories = _exercises.fold<int>(0, (sum, e) => sum + e.caloriesBurned);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🎉', style: TextStyle(fontSize: 72)),
        const SizedBox(height: 16),
        const Text(
          'Workout Complete!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _CompleteStat(value: _formatDuration(elapsed), label: 'DURATION'),
            _CompleteStat(value: '$calories', label: 'CALORIES'),
            _CompleteStat(value: '${_exercises.length}', label: 'EXERCISES'),
          ],
        ),
        const SizedBox(height: 36),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Done 💪',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

class _RingTimer extends StatelessWidget {
  final int secondsLeft;
  final int totalSeconds;
  final double size;
  final double fontSize;
  final String? subtitle;

  const _RingTimer({
    required this.secondsLeft,
    required this.totalSeconds,
    required this.size,
    required this.fontSize,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0 ? secondsLeft / totalSeconds : 0.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$secondsLeft',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ControlCircle extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool isPrimary;
  final VoidCallback? onTap;

  const _ControlCircle({
    required this.icon,
    this.size = 50,
    this.isPrimary = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPrimary
              ? AppColors.accent
              : Colors.white.withValues(alpha: onTap == null ? 0.03 : 0.08),
        ),
        child: Icon(
          icon,
          size: isPrimary ? 32 : 24,
          color: onTap == null ? AppColors.textMuted : Colors.white,
        ),
      ),
    );
  }
}

class _CompleteStat extends StatelessWidget {
  final String value;
  final String label;

  const _CompleteStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
