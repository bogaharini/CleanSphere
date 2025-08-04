import 'package:flutter/material.dart';

class LogbookScreen extends StatefulWidget {
  const LogbookScreen({super.key});

  @override
  State<LogbookScreen> createState() => _LogbookScreenState();
}

class _LogbookScreenState extends State<LogbookScreen> {
  final _formKey = GlobalKey<FormState>();
  final activityController = TextEditingController();
  final dateController = TextEditingController();
  final remarksController = TextEditingController();

  void saveLog() {
    if (_formKey.currentState!.validate()) {
      // In real apps, save to a file or database
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity saved locally!')),
      );
      activityController.clear();
      dateController.clear();
      remarksController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Activity Log')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: activityController, decoration: const InputDecoration(labelText: 'Activity Performed'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: dateController, decoration: const InputDecoration(labelText: 'Date'), validator: (v) => v!.isEmpty ? 'Required' : null),
              TextFormField(controller: remarksController, decoration: const InputDecoration(labelText: 'Remarks (optional)')),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: saveLog, child: const Text('Submit'))
            ],
          ),
        ),
      ),
    );
  }
}
