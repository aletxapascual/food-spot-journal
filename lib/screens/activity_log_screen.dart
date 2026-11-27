import 'package:flutter/material.dart';
import '../data/activity_log.dart';

/// Shows the lines of the plain-text activity log file.
class ActivityLogScreen extends StatefulWidget {
  const ActivityLogScreen({super.key});

  @override
  State<ActivityLogScreen> createState() => _ActivityLogScreenState();
}

class _ActivityLogScreenState extends State<ActivityLogScreen> {
  late Future<List<String>> _linesFuture;

  @override
  void initState() {
    super.initState();
    _linesFuture = ActivityLog().readAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity log')),
      body: FutureBuilder<List<String>>(
        future: _linesFuture,
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.none:
            case ConnectionState.waiting:
            case ConnectionState.active:
              return const Center(child: CircularProgressIndicator());
            case ConnectionState.done:
              if (snapshot.hasError) {
                return Center(child: Text('Could not read the log file: ${snapshot.error}'));
              }
              final lines = snapshot.data ?? [];
              if (lines.isEmpty) {
                return const Center(child: Text('The log is empty. Save a spot to see it here.'));
              }
              return ListView.separated(
                itemCount: lines.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) => ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(lines[index], style: const TextStyle(fontSize: 14)),
                ),
              );
          }
        },
      ),
    );
  }
}
