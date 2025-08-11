import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/workout_template.dart';
import 'log_workout_screen.dart';

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  void _promptTemplateNameAndCreate() {
    String tempName = '';
    showDialog(
      context: context,
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Enter Template Name', style: textTheme.titleLarge),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Template Name',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => tempName = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (tempName.trim().isNotEmpty) {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LogWorkoutScreen(
                        isTemplateMode: true,
                        templateName: tempName.trim(),
                      ),
                    ),
                  ).then((_) => setState(() {}));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter a template name')),
                  );
                }
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final templates = StorageService.getTemplates();
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Workout Templates")),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ==== Background image ====
          Image.asset(
            'assets/images/template.png', // Ensure declared in pubspec.yaml
            fit: BoxFit.cover,
          ),

          // ==== Foreground content ====
          templates.isEmpty
              ? Center(
                  child: Text(
                    "No templates yet. Tap + to add one.",
                    style: textTheme.bodyMedium!.copyWith(
                      backgroundColor: Colors.white70,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: templates.length,
                  itemBuilder: (context, index) {
                    final t = templates[index];
                    return Dismissible(
                      key: ValueKey(t.name + index.toString()),
                      background: Container(
                        color: colors.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) {
                        StorageService.deleteTemplate(index);
                        setState(() {});
                      },
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          title: Text(t.name, style: textTheme.titleLarge),
                          subtitle: Text(t.type, style: textTheme.bodyMedium),
                          trailing:
                              const Icon(Icons.arrow_forward_ios, size: 18),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    LogWorkoutScreen(initialTemplate: t),
                              ),
                            ).then((_) => setState(() {}));
                          },
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _promptTemplateNameAndCreate,
        child: const Icon(Icons.add),
      ),
    );
  }
}
