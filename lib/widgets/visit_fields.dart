import 'package:flutter/material.dart';

/// Visit inputs shared by the new spot form and the new visit form:
/// a date picker, a numeric price field and a yes/no switch.
class VisitFields extends StatelessWidget {
  final DateTime visitDate;
  final VoidCallback onPickDate;
  final TextEditingController priceController;
  final bool wouldReturn;
  final ValueChanged<bool> onWouldReturnChanged;

  const VisitFields({
    super.key,
    required this.visitDate,
    required this.onPickDate,
    required this.priceController,
    required this.wouldReturn,
    required this.onWouldReturnChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_today),
          title: const Text('Visit date'),
          subtitle: Text(visitDate.toIso8601String().substring(0, 10)),
          trailing: TextButton(onPressed: onPickDate, child: const Text('Change')),
        ),
        TextFormField(
          controller: priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Price paid (MXN)',
            prefixText: '\$ ',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            final price = double.tryParse((value ?? '').trim());
            if (price == null || price < 0) {
              return 'Enter a valid price, for example 85 or 85.50';
            }
            return null;
          },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Would you come back?'),
          value: wouldReturn,
          onChanged: onWouldReturnChanged,
        ),
      ],
    );
  }
}
