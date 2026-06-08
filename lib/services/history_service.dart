import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/flight_model.dart';

class HistoryService {
  static const String key = "flight_history";

  Future<void> saveFlight(FlightModel flight) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> history = prefs.getStringList(key) ?? [];

    history.add(jsonEncode({
      "flightNumber": flight.flightNumber,
      "airline": flight.airline,
      "status": flight.status,
      "departure": flight.departure,
      "arrival": flight.arrival,
      "departureTime": flight.departureTime,
      "arrivalTime": flight.arrivalTime,
    }));

    await prefs.setStringList(key, history);
  }

  Future<List<FlightModel>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = prefs.getStringList(key) ?? [];

    return history.map((item) {
      final data = jsonDecode(item);

      return FlightModel(
        flightNumber: data["flightNumber"],
        airline: data["airline"],
        status: data["status"],
        departure: data["departure"],
        arrival: data["arrival"],
        departureTime: data["departureTime"],
        arrivalTime: data["arrivalTime"],
      );
    }).toList();
  }
}