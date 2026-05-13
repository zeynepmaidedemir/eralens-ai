import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class ValidationApiException implements Exception {
  ValidationApiException(this.message, this.fieldMessages);

  final String message;
  final List<String> fieldMessages;

  @override
  String toString() => message;
}

class ServerApiException implements Exception {
  ServerApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({required this.baseUrl});

  final String baseUrl;

  Future<SimulationResponse> generateSimulation(SimulationRequest request) async {
    final uri = Uri.parse('$baseUrl/generate-simulation');

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(request.toJson()),
        )
        .timeout(
          const Duration(seconds: 120),
          onTimeout: () => throw ServerApiException(
            'The server took too long to respond. If using AI, generation can exceed one minute.',
          ),
        );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return SimulationResponse.fromJson(decoded);
    }

    Map<String, dynamic>? body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = null;
    }

    if (response.statusCode == 422 && body != null && body['error'] == 'validation_error') {
      final rawDetails = body['details'];
      final lines = <String>[];
      if (rawDetails is List) {
        for (final item in rawDetails) {
          if (item is Map<String, dynamic>) {
            final field = item['field']?.toString() ?? 'field';
            final msg = item['message']?.toString() ?? 'invalid';
            lines.add('$field: $msg');
          }
        }
      }
      throw ValidationApiException(
        body['message']?.toString() ?? 'Validation failed.',
        lines,
      );
    }

    if (response.statusCode == 503 &&
        body != null &&
        body['error']?.toString() == 'ai_unavailable') {
      throw ServerApiException(body['message']?.toString() ?? 'AI service unavailable.');
    }

    if (response.statusCode >= 500 && body != null && body['error'] == 'internal_error') {
      throw ServerApiException(body['message']?.toString() ?? 'Server error.');
    }

    final fallback = body?['message']?.toString();
    throw ServerApiException(fallback ?? 'Request failed (${response.statusCode}).');
  }
}
