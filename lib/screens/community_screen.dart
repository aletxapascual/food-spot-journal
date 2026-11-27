import 'package:flutter/material.dart';
import '../models/remote_spot.dart';
import '../services/api_service.dart';

/// Spots shared by every user, read from the web service and shown in a grid.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<RemoteSpot>> _spotsFuture;

  @override
  void initState() {
    super.initState();
    _spotsFuture = _apiService.fetchSpots();
  }

  /// Downloads the list again (pull to refresh or Retry button).
  Future<void> _reload() async {
    setState(() => _spotsFuture = _apiService.fetchSpots());
    try {
      await _spotsFuture;
    } catch (_) {
      // The FutureBuilder shows the error.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community spots')),
      body: FutureBuilder<List<RemoteSpot>>(
        future: _spotsFuture,
        builder: (context, snapshot) {
          switch (snapshot.connectionState) {
            case ConnectionState.none:
            case ConnectionState.waiting:
            case ConnectionState.active:
              return const Center(child: CircularProgressIndicator());
            case ConnectionState.done:
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(snapshot.error.toString().replaceFirst('Exception: ', ''), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _reload, child: const Text('Retry')),
                      ],
                    ),
                  ),
                );
              }
              final spots = snapshot.data ?? [];
              return RefreshIndicator(
                onRefresh: _reload,
                child: spots.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 200),
                        Center(child: Text('No shared spots yet. Pull down to refresh.')),
                      ])
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: spots.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemBuilder: (context, index) => _CommunityCard(spot: spots[index]),
                      ),
              );
          }
        },
      ),
    );
  }
}

/// One grid cell: category, name, average price and visit count.
class _CommunityCard extends StatelessWidget {
  final RemoteSpot spot;

  const _CommunityCard({required this.spot});

  @override
  Widget build(BuildContext context) {
    final average = spot.averagePrice;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, '/community-detail', arguments: spot),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: Colors.orange.shade100,
                child: const Icon(Icons.restaurant, color: Colors.deepOrange),
              ),
              const SizedBox(height: 8),
              Text(spot.categoryName, style: const TextStyle(color: Colors.deepOrange, fontSize: 12)),
              Text(
                spot.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              Text(average == null ? 'No price' : 'Avg \$${average.toStringAsFixed(0)}'),
              Text('${spot.visits.length} visit${spot.visits.length == 1 ? '' : 's'}',
                  style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
