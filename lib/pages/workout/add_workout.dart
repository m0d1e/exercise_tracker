import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../design/colors.dart';
import '../../design/strings.dart';
import '../../models/workout.dart';
import '../../providers/workout_provider.dart';

class AddWorkoutScreen extends StatefulWidget {
  final Workout? workout;

  const AddWorkoutScreen({super.key, this.workout});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  DateTime? _selectedDate;
  String? _selectedExerciseType;
  File? _imageFile;
  final _weightController = TextEditingController();
  final _waistController = TextEditingController();
  final _chestController = TextEditingController();
  final _armsController = TextEditingController();
  final _legsController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _exerciseTypes = [
    AppStrings.strengthTraining,
    AppStrings.cardio,
    AppStrings.yoga,
    AppStrings.running,
    AppStrings.cycling,
    AppStrings.swimming,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.workout != null) {
      _selectedDate = widget.workout!.date;
      _selectedExerciseType = widget.workout!.exerciseType;
      _weightController.text = widget.workout!.measurements.weight?.toString() ?? '';
      _waistController.text = widget.workout!.measurements.waist?.toString() ?? '';
      _chestController.text = widget.workout!.measurements.chest?.toString() ?? '';
      _armsController.text = widget.workout!.measurements.arms?.toString() ?? '';
      _legsController.text = widget.workout!.measurements.legs?.toString() ?? '';
      _notesController.text = widget.workout!.notes ?? '';
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _waistController.dispose();
    _chestController.dispose();
    _armsController.dispose();
    _legsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveWorkout() {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a date')),
      );
      return;
    }

    if (_selectedExerciseType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an exercise type')),
      );
      return;
    }

    final workout = Workout(
      id: widget.workout?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      date: _selectedDate!,
      exerciseType: _selectedExerciseType!,
      measurements: Measurements(
        weight: _weightController.text.isEmpty ? null : double.tryParse(_weightController.text),
        waist: _waistController.text.isEmpty ? null : double.tryParse(_waistController.text),
        chest: _chestController.text.isEmpty ? null : double.tryParse(_chestController.text),
        arms: _armsController.text.isEmpty ? null : double.tryParse(_armsController.text),
        legs: _legsController.text.isEmpty ? null : double.tryParse(_legsController.text),
      ),
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      photoUrl: widget.workout?.photoUrl,
    );

    if (widget.workout != null) {
      context.read<WorkoutProvider>().updateWorkout(workout.id, workout, _imageFile);
    } else {
      context.read<WorkoutProvider>().addWorkout(workout, _imageFile);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.workoutSaved)),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          widget.workout != null ? AppStrings.edit : AppStrings.addWorkout,
          style: const TextStyle(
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
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _selectDate(context),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _selectedDate != null
                    ? dateFormat.format(_selectedDate!)
                    : AppStrings.selectDate,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Lexend',
                  color: _selectedDate != null ? Colors.black : secondaryTextColor,
                ),
              ),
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
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: secondaryColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedExerciseType,
                hint: const Text(
                  AppStrings.select,
                  style: TextStyle(
                    fontFamily: 'Lexend',
                    color: secondaryTextColor,
                  ),
                ),
                icon: const Icon(Icons.keyboard_arrow_down, color: secondaryTextColor),
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: 'Lexend',
                  color: Colors.black,
                ),
                items: _exerciseTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedExerciseType = newValue;
                  });
                },
              ),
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
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildMeasurementField(
                  '${AppStrings.weight} (${AppStrings.kg})',
                  _weightController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMeasurementField(
                  '${AppStrings.waist} (${AppStrings.cm})',
                  _waistController,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildMeasurementField(
                  '${AppStrings.chest} (${AppStrings.cm})',
                  _chestController,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMeasurementField(
                  '${AppStrings.arms} (${AppStrings.cm})',
                  _armsController,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildMeasurementField(
            '${AppStrings.legs} (${AppStrings.cm})',
            _legsController,
          ),

          const SizedBox(height: 24),

          const Text(
            AppStrings.photos,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(16),
                image: _imageFile != null
                    ? DecorationImage(
                        image: FileImage(_imageFile!),
                        fit: BoxFit.cover,
                      )
                    : (widget.workout?.photoUrl != null
                        ? DecorationImage(
                            image: NetworkImage(widget.workout!.photoUrl!),
                            fit: BoxFit.cover,
                          )
                        : null),
              ),
              height: 200,
              child: _imageFile == null && widget.workout?.photoUrl == null
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, color: secondaryTextColor),
                        SizedBox(width: 8),
                        Text(
                          AppStrings.addPhoto,
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Lexend',
                            color: secondaryTextColor,
                          ),
                        ),
                      ],
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            AppStrings.notes,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lexend',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: AppStrings.addNotesAboutWorkout,
              hintStyle: const TextStyle(
                fontFamily: 'Lexend',
                color: secondaryTextColor,
              ),
              filled: true,
              fillColor: secondaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(20),
            ),
            style: const TextStyle(
              fontFamily: 'Lexend',
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: _saveWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
              child: const Text(
                AppStrings.save,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Lexend',
                  color: Colors.black,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMeasurementField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: label,
        hintStyle: const TextStyle(
          fontFamily: 'Lexend',
          color: secondaryTextColor,
        ),
        filled: true,
        fillColor: secondaryColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(20),
      ),
      style: const TextStyle(
        fontFamily: 'Lexend',
        fontSize: 16,
      ),
    );
  }
}
