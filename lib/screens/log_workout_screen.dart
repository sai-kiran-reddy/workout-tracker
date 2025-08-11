import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/workout_template.dart';
import '../services/storage_service.dart';

class LogWorkoutScreen extends StatefulWidget {
  final bool isTemplateMode;
  final WorkoutTemplate? initialTemplate;
  final String? templateName; // ✅ Added to receive custom name

  const LogWorkoutScreen({
    super.key,
    this.isTemplateMode = false,
    this.initialTemplate,
    this.templateName,
  });

  @override
  State<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends State<LogWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<ExerciseInput> _exercises = [];

  String _selectedType = "Strength";
  DateTime _selectedDate = DateTime.now();
  final List<String> _types = ["Strength", "Cardio", "Mobility", "Other"];

  @override
  void initState() {
    super.initState();

    if (widget.initialTemplate != null) {
      _selectedType = widget.initialTemplate!.type;
      for (var ex in widget.initialTemplate!.exercises) {
        final input = ExerciseInput(showWeights: _selectedType != "Cardio");
        input._nameController.text = ex.name;
        input._sets = ex.reps.length;

        for (int i = 0; i < ex.reps.length; i++) {
          input._repsControllers
              .add(TextEditingController(text: ex.reps[i].toString()));
          input._weightsControllers
              .add(TextEditingController(text: ex.weights[i].toString()));
          input._durationControllers
              .add(TextEditingController(text: ex.durations[i].toString()));
          input._notesControllers.add(TextEditingController(text: ex.notes[i]));
        }

        _exercises.add(input);
      }
    }
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: _selectedDate,
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _addExercise() {
    setState(() =>
        _exercises.add(ExerciseInput(showWeights: _selectedType != "Cardio")));
  }

  void _updateWeightFields() {
    for (final ex in _exercises) {
      ex.showWeights = _selectedType != "Cardio";
    }
  }

  void _save() {
    if (_formKey.currentState!.validate() && _exercises.isNotEmpty) {
      final exercises = _exercises.map((input) => input.toExercise()).toList();

      if (widget.isTemplateMode) {
        final nameToSave = widget.templateName ??
            "Template ${DateTime.now().millisecondsSinceEpoch}";
        StorageService.addTemplate(
          WorkoutTemplate(
            name: nameToSave,
            type: _selectedType,
            exercises: exercises,
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Template saved!")),
        );
      } else {
        StorageService.addWorkout(
          Workout(
            type: _selectedType,
            exercises: exercises,
            date: _selectedDate,
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Workout saved!")),
        );
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isTemplateMode ? "Create Template" : "Log Workout"),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ==== Background image ====
          Image.asset(
            'assets/images/workout.png', // make sure this file exists
            fit: BoxFit.cover,
          ),

          // ==== Foreground content ====
          SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    items: _types
                        .map((type) =>
                            DropdownMenuItem(value: type, child: Text(type)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedType = v!;
                        _updateWeightFields();
                      });
                    },
                    decoration: const InputDecoration(labelText: "Type"),
                  ),
                  if (!widget.isTemplateMode) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        "Date: ${_selectedDate.toLocal().toString().split(' ')[0]}",
                        style: t.textTheme.bodyMedium,
                      ),
                      onPressed: _pickDate,
                    ),
                  ],
                  const SizedBox(height: 16),
                  ..._exercises.asMap().entries.map((entry) {
                    final idx = entry.key;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text("Exercise #${idx + 1}",
                                    style: t.textTheme.titleLarge),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () =>
                                      setState(() => _exercises.removeAt(idx)),
                                ),
                              ],
                            ),
                            entry.value,
                          ],
                        ),
                      ),
                    );
                  }),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("Add Exercise"),
                    onPressed: _addExercise,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(
                      widget.isTemplateMode ? "Save Template" : "Save Workout",
                      style: t.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExerciseInput extends StatefulWidget {
  final _nameController = TextEditingController();
  bool showWeights;
  int _sets = 1;

  ExerciseInput({this.showWeights = true});

  final List<TextEditingController> _repsControllers = [];
  final List<TextEditingController> _weightsControllers = [];
  final List<TextEditingController> _durationControllers = [];
  final List<TextEditingController> _notesControllers = [];

  Exercise toExercise() {
    final reps = <int>[];
    final weights = <double>[];
    final durations = <int>[];
    final notes = <String>[];

    for (int i = 0; i < _sets; i++) {
      reps.add(int.tryParse(_repsControllers[i].text) ?? 0);
      weights.add(
          showWeights ? double.tryParse(_weightsControllers[i].text) ?? 0 : 0);
      durations.add(int.tryParse(_durationControllers[i].text) ?? 0);
      notes.add(_notesControllers[i].text);
    }
    return Exercise(
      name: _nameController.text,
      reps: reps,
      weights: weights,
      durations: durations,
      notes: notes,
    );
  }

  @override
  State<ExerciseInput> createState() => _ExerciseInputState();
}

class _ExerciseInputState extends State<ExerciseInput> {
  @override
  void initState() {
    super.initState();
    _setSetCount(widget._sets);
  }

  void _setSetCount(int count) {
    setState(() {
      widget._sets = count;
      while (widget._repsControllers.length < count) {
        widget._repsControllers.add(TextEditingController());
        widget._weightsControllers.add(TextEditingController());
        widget._durationControllers.add(TextEditingController());
        widget._notesControllers.add(TextEditingController());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: widget._nameController,
          decoration: const InputDecoration(labelText: "Exercise Name"),
          validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: widget._sets,
          items: List.generate(10, (i) => i + 1)
              .map((n) => DropdownMenuItem(value: n, child: Text('$n Sets')))
              .toList(),
          onChanged: (v) => _setSetCount(v ?? 1),
          decoration: const InputDecoration(labelText: "Sets"),
        ),
        const SizedBox(height: 8),
        ...List.generate(widget._sets, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: widget._repsControllers[i],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText:
                              widget.showWeights ? "Reps" : "Distance / Reps",
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? "Required" : null,
                      ),
                    ),
                    if (widget.showWeights) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: widget._weightsControllers[i],
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: "Weight (kg)"),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: widget._durationControllers[i],
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: "Duration (min)"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: widget._notesControllers[i],
                        decoration: const InputDecoration(labelText: "Notes"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
