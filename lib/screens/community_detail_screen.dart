import 'package:flutter/material.dart';
import '../models/remote_spot.dart';
import '../widgets/food_spot_map.dart';

/// Detail of a shared spot received through route arguments.
class CommunityDetailScreen extends StatelessWidget {
  const CommunityDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RemoteSpot spot = ModalRoute.of(context)!.settings.arguments as RemoteSpot;
    final bool hasLocation = spot.latitude != null && spot.longitude != null;

    return Scaffold(
      appBar: AppBar(title: Text(spot.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(spot.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text('${spot.categoryName}  ·  Shared on ${spot.createdAt.substring(0, 10)}'),
                const SizedBox(height: 12),
                Text(spot.review, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 16),
                const Text('Visits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ...spot.visits.map((v) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        v.wouldReturn ? Icons.thumb_up : Icons.thumb_down,
                        color: v.wouldReturn ? Colors.green : Colors.red,
                      ),
                      title: Text(v.visitDate),
                      trailing: Text('\$${v.price.toStringAsFixed(2)}'),
                    )),
              ],
            ),
          ),
          SizedBox(
            height: 220,
            child: hasLocation
                ? FoodSpotMap(latitude: spot.latitude!, longitude: spot.longitude!)
                : Container(
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Text('This spot was shared without a location.'),
                  ),
          ),
        ],
      ),
    );
  }
}
