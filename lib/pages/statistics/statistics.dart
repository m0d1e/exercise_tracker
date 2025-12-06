import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../design/colors.dart';
import '../../design/strings.dart';
import '../../providers/workout_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          AppStrings.statistics,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            fontFamily: 'Lexend',
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<WorkoutProvider>(
        builder: (context, provider, child) {
          if (provider.state == WorkoutLoadingState.loading) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (provider.workouts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No statistics yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Lexend',
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Current Weight Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.currentWeight,
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Lexend',
                              color: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            provider.currentWeight != null
                                ? '${provider.currentWeight!.toStringAsFixed(0)} ${AppStrings.kg}'
                                : 'N/A',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lexend',
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '${AppStrings.lastUpdated}: ${AppStrings.today}',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Lexend',
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.monitor_weight,
                        size: 48,
                        color: Color(0xFFFF9B7C),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: secondaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${provider.workoutsThisMonth} ${AppStrings.workouts}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lexend',
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            AppStrings.thisMonth,
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Lexend',
                              color: secondaryTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.fitness_center,
                        size: 48,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                AppStrings.essentialInformation,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                ),
              ),

              const SizedBox(height: 16),
              const Divider(),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      AppStrings.totalDuration,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Lexend',
                        color: secondaryTextColor,
                      ),
                    ),
                    Text(
                      '${provider.totalDuration.toStringAsFixed(0)} ${AppStrings.hours}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      AppStrings.mostFrequent,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Lexend',
                        color: secondaryTextColor,
                      ),
                    ),
                    Text(
                      provider.mostFrequentExercise ?? 'N/A',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Average Duration
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      AppStrings.averageDuration,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Lexend',
                        color: secondaryTextColor,
                      ),
                    ),
                    Text(
                      _formatDuration(provider.averageDuration),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Lexend',
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  String _formatDuration(double hours) {
    if (hours < 1) {
      return '${(hours * 60).toStringAsFixed(0)} ${AppStrings.minutes}';
    }
    final h = hours.floor();
    final m = ((hours - h) * 60).toStringAsFixed(0);
    return '$h ${h == 1 ? AppStrings.hour : AppStrings.hours} $m ${AppStrings.minutes}';
  }
}
