import 'package:flutter/material.dart';
import '../data/activity_log.dart';
import '../data/database_helper.dart';
import '../models/food_spot.dart';
import '../models/visit.dart';
import '../services/api_service.dart';
import '../widgets/visit_fields.dart';

/// Form to register a new visit to a spot received through route arguments.
class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({super.key});

  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _priceController = TextEditingController();
  final ActivityLog _log = ActivityLog();
  final ApiService _apiService = ApiService();
  DateTime _visitDate = DateTime.now();
  bool _wouldReturn = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  /// Opens the Material date picker for the visit date.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _visitDate = picked);
  }

  /// Validates the form, saves the visit and returns to the detail screen.
  Future<void> _save(FoodSpot spot) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final visit = Visit(
        spotId: spot.id!,
        visitDate: _visitDate.toIso8601String().substring(0, 10),
        price: double.parse(_priceController.text.trim()),
        wouldReturn: _wouldReturn,
      );
      await DatabaseHelper.instance.insertVisit(visit);
      await _log.write('Added visit to "${spot.name}" on ${visit.visitDate}');

      // Spots already on the web service also get the new visit there.
      if (spot.remoteId != null) {
        try {
          await _apiService.uploadVisit(spot.remoteId!, visit);
          await _log.write('Shared visit of "${spot.name}" with the web service');
        } catch (e) {
          final reason = e.toString().replaceFirst('Exception: ', '');
          await _log.write('Could not share visit of "${spot.name}": $reason');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Visit saved on this phone. Not shared: $reason')),
            );
          }
        }
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save the visit: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final FoodSpot spot = ModalRoute.of(context)!.settings.arguments as FoodSpot;

    return Scaffold(
      appBar: AppBar(title: Text('New visit: ${spot.name}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              VisitFields(
                visitDate: _visitDate,
                onPickDate: _pickDate,
                priceController: _priceController,
                wouldReturn: _wouldReturn,
                onWouldReturnChanged: (value) => setState(() => _wouldReturn = value),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : () => _save(spot),
                  icon: const Icon(Icons.save),
                  label: Text(_isSaving ? 'Saving...' : 'Save visit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
