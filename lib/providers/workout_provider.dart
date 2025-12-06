import 'dart:io';
import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/workout_repository.dart';

enum WorkoutLoadingState {
  initial,
  loading,
  loaded,
  error,
}

class WorkoutProvider extends ChangeNotifier {
  final WorkoutRepository _repository = WorkoutRepository();
  List<Workout> _workouts = [];
  WorkoutLoadingState _state = WorkoutLoadingState.initial;
  String? _errorMessage;

  List<Workout> get workouts => _workouts;
  WorkoutLoadingState get state => _state;
  String? get errorMessage => _errorMessage;

  List<Workout> get sortedWorkouts {
    final sorted = List<Workout>.from(_workouts);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  int get totalWorkouts => _workouts.length;

  double? get currentWeight {
    if (_workouts.isEmpty) return null;
    final sorted = sortedWorkouts;
    for (var workout in sorted) {
      if (workout.measurements.weight != null) {
        return workout.measurements.weight;
      }
    }
    return null;
  }

  int get workoutsThisMonth {
    final now = DateTime.now();
    return _workouts.where((w) {
      return w.date.year == now.year && w.date.month == now.month;
    }).length;
  }

  double get totalDuration {
    return _workouts.length * 1.25;
  }

  String? get mostFrequentExercise {
    if (_workouts.isEmpty) return null;

    final counts = <String, int>{};
    for (var workout in _workouts) {
      counts[workout.exerciseType] = (counts[workout.exerciseType] ?? 0) + 1;
    }

    String? maxType;
    int maxCount = 0;
    counts.forEach((type, count) {
      if (count > maxCount) {
        maxCount = count;
        maxType = type;
      }
    });

    return maxType;
  }

  double get averageDuration {
    if (_workouts.isEmpty) return 0;
    return totalDuration / _workouts.length;
  }

  Future<void> loadWorkouts() async {
    _state = WorkoutLoadingState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _workouts = await _repository.getWorkouts();
      _state = WorkoutLoadingState.loaded;
      notifyListeners();
    } catch (e) {
      _state = WorkoutLoadingState.error;
      _errorMessage = 'Failed to load workouts: $e';
      notifyListeners();
    }
  }

  Future<void> loadWorkoutsWithError() async {
    _state = WorkoutLoadingState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));
      throw Exception('Test error: Unable to fetch workouts');
    } catch (e) {
      _state = WorkoutLoadingState.error;
      _errorMessage = 'An unexpected error occurred: $e';
      notifyListeners();
    }
  }

  Future<void> addWorkout(Workout workout, [File? imageFile]) async {
    try {
      Workout workoutToSave = workout;
      if (imageFile != null) {
        final imageUrl = await _repository.uploadImage(imageFile, workout.id);
        workoutToSave = workout.copyWith(photoUrl: imageUrl);
      }

      await _repository.addWorkout(workoutToSave);
      _workouts.add(workoutToSave);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to add workout: $e';
      notifyListeners();
    }
  }

  Future<void> updateWorkout(String id, Workout workout, [File? imageFile]) async {
    try {
      Workout workoutToSave = workout;
      if (imageFile != null) {
        final imageUrl = await _repository.uploadImage(imageFile, workout.id);
        workoutToSave = workout.copyWith(photoUrl: imageUrl);
      }

      await _repository.updateWorkout(workoutToSave);
      final index = _workouts.indexWhere((w) => w.id == id);
      if (index != -1) {
        _workouts[index] = workoutToSave;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to update workout: $e';
      notifyListeners();
    }
  }

  Future<void> deleteWorkout(String id) async {
    try {
      await _repository.deleteWorkout(id);
      _workouts.removeWhere((w) => w.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to delete workout: $e';
      notifyListeners();
    }
  }

  Workout? getWorkoutById(String id) {
    try {
      return _workouts.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }
}
