import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/workout.dart';

class WorkoutRepository {
  final CollectionReference _workoutsCollection = FirebaseFirestore.instance.collection('workouts');
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<List<Workout>> getWorkouts() async {
    try {
      final querySnapshot = await _workoutsCollection.get();
      return querySnapshot.docs
          .map((doc) => Workout.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load workouts: $e');
    }
  }

  Future<void> addWorkout(Workout workout) async {
    try {
      await _workoutsCollection.doc(workout.id).set(workout.toMap());
    } catch (e) {
      throw Exception('Failed to add workout: $e');
    }
  }

  Future<void> updateWorkout(Workout workout) async {
    try {
      await _workoutsCollection.doc(workout.id).update(workout.toMap());
    } catch (e) {
      throw Exception('Failed to update workout: $e');
    }
  }

  Future<void> deleteWorkout(String id) async {
    try {
      await _workoutsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete workout: $e');
    }
  }

  Future<String> uploadImage(File imageFile, String workoutId) async {
    try {
      final ref = _storage.ref().child('workout_images/$workoutId.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }
}
