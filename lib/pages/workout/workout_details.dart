import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../design/colors.dart';
import '../../design/strings.dart';
import '../../providers/workout_provider.dart';
import 'add_workout.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  final String workoutId;

  const WorkoutDetailsScreen({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final workout = provider.getWorkoutById(workoutId);

    if (workout == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: Text(
            'Workout not found',
            style: TextStyle(fontFamily: 'Lexend'),
          ),
        ),
      );
    }

    final dateFormat = DateFormat('MMMM d, yyyy');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          AppStrings.workoutDetails,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            AppStrings.date,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dateFormat.format(workout.date),
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Lexend',
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            AppStrings.exerciseType,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            workout.exerciseType,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Lexend',
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            AppStrings.measurements,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          const SizedBox(height: 16),

          if (workout.measurements.weight != null ||
              workout.measurements.waist != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  if (workout.measurements.weight != null)
                    Expanded(
                      child: _buildMeasurementCard(
                        AppStrings.weight,
                        '${workout.measurements.weight!.toStringAsFixed(0)} ${AppStrings.kg}',
                      ),
                    ),
                  if (workout.measurements.weight != null &&
                      workout.measurements.waist != null)
                    const SizedBox(width: 16),
                  if (workout.measurements.waist != null)
                    Expanded(
                      child: _buildMeasurementCard(
                        AppStrings.waist,
                        '${workout.measurements.waist!.toStringAsFixed(0)} ${AppStrings.cm}',
                      ),
                    ),
                ],
              ),
            ),

          if (workout.measurements.chest != null ||
              workout.measurements.arms != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  if (workout.measurements.chest != null)
                    Expanded(
                      child: _buildMeasurementCard(
                        AppStrings.chest,
                        '${workout.measurements.chest!.toStringAsFixed(0)} ${AppStrings.cm}',
                      ),
                    ),
                  if (workout.measurements.chest != null &&
                      workout.measurements.arms != null)
                    const SizedBox(width: 16),
                  if (workout.measurements.arms != null)
                    Expanded(
                      child: _buildMeasurementCard(
                        AppStrings.arms,
                        '${workout.measurements.arms!.toStringAsFixed(0)} ${AppStrings.cm}',
                      ),
                    ),
                ],
              ),
            ),

          if (workout.measurements.legs != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildMeasurementCard(
                AppStrings.legs,
                '${workout.measurements.legs!.toStringAsFixed(0)} ${AppStrings.cm}',
              ),
            ),

          const SizedBox(height: 8),

          // Photos
          if (workout.photoUrl != null) ...[
            const Text(
              AppStrings.photos,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: NetworkImage(workout.photoUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (workout.notes != null && workout.notes!.isNotEmpty) ...[
            const Text(
              AppStrings.notes,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Lexend',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              workout.notes!,
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'Lexend',
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
          ],

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddWorkoutScreen(workout: workout),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: secondaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      AppStrings.edit,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: ElevatedButton(
                    onPressed: () {
                      _showDeleteDialog(context, workout.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      AppStrings.delete,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMeasurementCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontFamily: 'Lexend',
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String workoutId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Delete Workout',
            style: TextStyle(fontFamily: 'Lexend', fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to delete this workout?',
            style: TextStyle(fontFamily: 'Lexend'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(fontFamily: 'Lexend', color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<WorkoutProvider>().deleteWorkout(workoutId);
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.workoutDeleted)),
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Lexend',
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
