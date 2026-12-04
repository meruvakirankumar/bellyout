import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class WorkoutProvider extends ChangeNotifier {
  static const _progressKey = 'belly_burn_progress';
  static const _settingsKey = 'belly_burn_settings';

  ProgressData _progress = ProgressData();
  ProgressData get progress => _progress;

  // Settings
  String userName = '';
  String fitnessLevel = 'beginner';
  int restTimeSeconds = 15;
  bool soundEnabled = true;
  bool vibrateEnabled = true;

  WorkoutProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    // Load settings
    userName = prefs.getString('user_name') ?? '';
    fitnessLevel = prefs.getString('fitness_level') ?? 'beginner';
    restTimeSeconds = prefs.getInt('rest_time') ?? 15;
    soundEnabled = prefs.getBool('sound_enabled') ?? true;
    vibrateEnabled = prefs.getBool('vibrate_enabled') ?? true;

    // Load progress
    final json = prefs.getString(_progressKey);
    if (json != null) {
      try {
        final map = jsonDecode(json) as Map<String, dynamic>;
        _progress = ProgressData(
          totalWorkouts: map['totalWorkouts'] ?? 0,
          totalCalories: map['totalCalories'] ?? 0,
          totalMinutes: map['totalMinutes'] ?? 0,
          bestStreak: map['bestStreak'] ?? 0,
          currentStreak: map['currentStreak'] ?? 0,
          lastWorkoutDate: map['lastWorkoutDate'],
          completedDates: List<String>.from(map['completedDates'] ?? []),
          measurements: (map['measurements'] as List?)
                  ?.map((m) => Measurement.fromJson(m))
                  .toList() ??
              [],
          weeklyCalories: List<int>.from(map['weeklyCalories'] ?? List.filled(7, 0)),
        );
      } catch (_) {}
    }
    _updateStreak();
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final map = {
      'totalWorkouts': _progress.totalWorkouts,
      'totalCalories': _progress.totalCalories,
      'totalMinutes': _progress.totalMinutes,
      'bestStreak': _progress.bestStreak,
      'currentStreak': _progress.currentStreak,
      'lastWorkoutDate': _progress.lastWorkoutDate,
      'completedDates': _progress.completedDates,
      'measurements': _progress.measurements.map((m) => m.toJson()).toList(),
      'weeklyCalories': _progress.weeklyCalories,
    };
    await prefs.setString(_progressKey, jsonEncode(map));
  }

  Future<void> saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    switch (key) {
      case 'name':
        userName = value as String;
        await prefs.setString('user_name', userName);
      case 'level':
        fitnessLevel = value as String;
        await prefs.setString('fitness_level', fitnessLevel);
      case 'restTime':
        restTimeSeconds = value as int;
        await prefs.setInt('rest_time', restTimeSeconds);
      case 'sound':
        soundEnabled = value as bool;
        await prefs.setBool('sound_enabled', soundEnabled);
      case 'vibrate':
        vibrateEnabled = value as bool;
        await prefs.setBool('vibrate_enabled', vibrateEnabled);
    }
    notifyListeners();
  }

  void completeWorkout({required int calories, required int minutes}) {
    final today = DateTime.now().toIso8601String().split('T')[0];

    _progress.totalWorkouts++;
    _progress.totalCalories += calories;
    _progress.totalMinutes += minutes;

    if (!_progress.completedDates.contains(today)) {
      _progress.completedDates.add(today);
    }
    _progress.lastWorkoutDate = today;

    // Weekly calories
    final dayIndex = DateTime.now().weekday % 7; // 0=Sun
    _progress.weeklyCalories[dayIndex] += calories;

    _updateStreak();
    _saveProgress();
    notifyListeners();
  }

  void addMeasurement(Measurement m) {
    final dateStr = m.date.toIso8601String().split('T')[0];
    _progress.measurements.removeWhere(
        (x) => x.date.toIso8601String().split('T')[0] == dateStr);
    _progress.measurements.add(m);
    _progress.measurements.sort((a, b) => b.date.compareTo(a.date));
    _saveProgress();
    notifyListeners();
  }

  void _updateStreak() {
    final dates = _progress.completedDates.toList()..sort();
    if (dates.isEmpty) {
      _progress.currentStreak = 0;
      return;
    }

    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayStr =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

    if (!dates.contains(todayStr) && !dates.contains(yesterdayStr)) {
      _progress.currentStreak = 0;
      return;
    }

    int streak = 0;
    var checkDate = today;
    for (int i = 0; i < 365; i++) {
      final ds =
          '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
      if (dates.contains(ds)) {
        streak++;
      } else if (i > 0) {
        break;
      }
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    _progress.currentStreak = streak;
    if (streak > _progress.bestStreak) {
      _progress.bestStreak = streak;
    }
  }

  Future<void> resetProgress() async {
    _progress = ProgressData();
    await _saveProgress();
    notifyListeners();
  }
}
