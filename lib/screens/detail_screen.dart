import 'package:flutter/material.dart';
import '../data/activity_log.dart';
import '../data/database_helper.dart';
import '../models/food_spot.dart';
import '../models/visit.dart';
import '../services/api_service.dart';
import '../widgets/food_spot_map.dart';
import '../widgets/spot_image.dart';

/// Shows every detail of one food spot received through route arguments.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  FoodSpot? _spot;
  Future<List<Visit>>? _visitsFuture;
  bool _isSharing = false;

  /// Uploads a spot that is not on the web service yet, with all its visits.
  Future<void> _share() async {
    final spot = _spot!;
    if (spot.categoryName == null) {
      _showMessage('This spot has no category, so it cannot be shared.');
      return;
    }
    setState(() => _isSharing = true);
    try {
      final visits = await DatabaseHelper.instance.getVisits(spot.id!);
      if (visits.isEmpty) {
        throw Exception('Add a visit first: every shared spot needs at least one.');
      }
      final oldestFirst = visits.reversed.toList();
      final remoteId = await ApiService().uploadSpot(spot, oldestFirst.first);
      for (final visit in oldestFirst.skip(1)) {
        await ApiService().uploadVisit(remoteId, visit);
      }
      await DatabaseHelper.instance.setRemoteId(spot.id!, remoteId);
      await ActivityLog().write('Shared "${spot.name}" with the web service (id $remoteId)');
      if (!mounted) return;
      setState(() => _spot = spot.withRemoteId(remoteId));
      _showMessage('Shared with the community.');
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_spot == null) {
      _spot = ModalRoute.of(context)!.settings.arguments as FoodSpot;
      _visitsFuture = DatabaseHelper.instance.getVisits(_spot!.id!);
    }
  }

  /// Opens the new visit form and reloads the visits if one was saved.
  Future<void> _openAddVisit() async {
    final saved = await Navigator.pushNamed(context, '/visit', arguments: _spot);
    if (saved == true) {
      setState(() => _visitsFuture = DatabaseHelper.instance.getVisits(_spot!.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final spot = _spot!;
    final bool hasLocation = spot.latitude != null && spot.longitude != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(spot.name),
        actions: [
          if (spot.remoteId == null)
            IconButton(
              onPressed: _isSharing ? null : _share,
              tooltip: 'Share with the community',
              icon: _isSharing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cloud_upload_outlined),
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.cloud_done, color: Colors.green),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddVisit,
        icon: const Icon(Icons.add),
        label: const Text('Add visit'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'spot-image-${spot.id}',
            child: SpotImage(imagePath: spot.imagePath, height: 200),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(
                  spot.name,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('${spot.categoryName ?? 'No category'}  ·  Saved on ${spot.createdAt.substring(0, 10)}'),
                if (hasLocation)
                  Text(
                    'Lat ${spot.latitude!.toStringAsFixed(5)}, '
                    'Lng ${spot.longitude!.toStringAsFixed(5)}',
                  ),
                const SizedBox(height: 12),
                Text(spot.review, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 16),
                const Text('Visits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                FutureBuilder<List<Visit>>(
                  future: _visitsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.all(8),
                        child: LinearProgressIndicator(),
                      );
                    }
                    if (snapshot.hasError) {
                      return Text('Error loading visits: ${snapshot.error}');
                    }
                    final visits = snapshot.data ?? [];
                    if (visits.isEmpty) return const Text('No visits yet.');
                    return Column(
                      children: visits.map((v) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          v.wouldReturn ? Icons.thumb_up : Icons.thumb_down,
                          color: v.wouldReturn ? Colors.green : Colors.red,
                        ),
                        title: Text(v.visitDate),
                        subtitle: Text(v.wouldReturn ? 'Would come back' : 'Would not come back'),
                        trailing: Text('\$${v.price.toStringAsFixed(2)}'),
                      )).toList(),
                    );
                  },
                ),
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
                    child: const Text('No location saved for this spot.'),
                  ),
          ),
        ],
      ),
    );
  }
}
