import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_spot.dart';
import '../models/remote_spot.dart';
import '../models/visit.dart';

/// Talks to the Food Spot Journal web service (FastAPI + PostgreSQL).
class ApiService {
  // 10.0.2.2 is how the Android emulator reaches the computer's localhost.
  static const String _baseUrl = 'http://10.0.2.2:8000/api/v1';
  static const Duration _timeout = Duration(seconds: 8);
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  final http.Client _client;

  ApiService([http.Client? client]) : _client = client ?? http.Client();

  /// Uploads a spot with its first visit. Returns the id the server gave it.
  Future<int> uploadSpot(FoodSpot spot, Visit firstVisit) async {
    final body = spot.toJson()..['first_visit'] = firstVisit.toJson();
    final data = await _send(() => _client.post(
          Uri.parse('$_baseUrl/spots'),
          headers: _headers,
          body: jsonEncode(body),
        ), expectedStatus: 201) as Map<String, dynamic>;
    return data['id'] as int;
  }

  /// Uploads one more visit of a spot that is already on the server.
  Future<void> uploadVisit(int remoteSpotId, Visit visit) async {
    await _send(() => _client.post(
          Uri.parse('$_baseUrl/spots/$remoteSpotId/visits'),
          headers: _headers,
          body: jsonEncode(visit.toJson()),
        ), expectedStatus: 201);
  }

  /// Downloads every shared spot, newest first.
  Future<List<RemoteSpot>> fetchSpots() async {
    final data = await _send(() => _client.get(
          Uri.parse('$_baseUrl/spots?limit=100'),
          headers: _headers,
        ), expectedStatus: 200) as List<dynamic>;
    return data.map((json) => RemoteSpot.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// Runs a request, checks the status code and decodes the JSON body.
  /// Every failure becomes an Exception with a message the user can read.
  Future<dynamic> _send(Future<http.Response> Function() request, {required int expectedStatus}) async {
    try {
      final response = await request().timeout(_timeout);
      if (response.statusCode != expectedStatus) {
        throw Exception('Server error ${response.statusCode}: ${response.body}');
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on SocketException {
      throw Exception('Cannot reach the server. Is the web service running?');
    } on TimeoutException {
      throw Exception('The server took too long to answer.');
    } on FormatException {
      throw Exception('The server sent an invalid response.');
    }
  }
}
