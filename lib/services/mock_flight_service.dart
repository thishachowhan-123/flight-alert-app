import '../model/flight_model.dart';

class MockFlightService {
  Future<List<FlightModel>> getFlight(String flightNumber) async {
    await Future.delayed(const Duration(seconds: 1));

    return [
      FlightModel(
        flightNumber: flightNumber,
        airline: "IndiGo",
        status: "ON TIME",
        departure: "Hyderabad",
        arrival: "Delhi",
        departureTime: "10:30 AM",
        arrivalTime: "12:45 PM",
      ),
    ];
  }
}