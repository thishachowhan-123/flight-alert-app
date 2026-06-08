import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../model/flight_model.dart';

class RealFlightService {
  final String apiKey = dotenv.env['FLIGHT_API_KEY'] ?? '';
  final String baseUrl = dotenv.env['BASE_URL'] ?? '';

  Future<List<FlightModel>> getFlight(String flightNumber) async {
    final url =
        "$baseUrl/flights?access_key=$apiKey&flight_iata=$flightNumber";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['data'] == null || data['data'].isEmpty) {
        return [];
      }

      final flight = data['data'][0];

      return [
        FlightModel(
          flightNumber: flightNumber,
          airline: flight['airline']?['name'] ?? 'Unknown Airline',
          status: flight['flight_status'] ?? 'UNKNOWN',
          departure: flight['departure']?['iata'] ?? 'N/A',
          arrival: flight['arrival']?['iata'] ?? 'N/A',

          // ✅ FIX: required new fields
          departureTime: flight['departure']?['scheduled'] ?? 'N/A',
          arrivalTime: flight['arrival']?['scheduled'] ?? 'N/A',
        ),
      ];
    }

    return [];
  }
}