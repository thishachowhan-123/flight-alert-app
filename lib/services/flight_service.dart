import 'mock_flight_service.dart';
import 'real_flight_service.dart';
import '../model/flight_model.dart';

class FlightService {

  final bool useMock = true;

  final MockFlightService mock = MockFlightService();
  final RealFlightService real = RealFlightService();

  Future<List<FlightModel>> getFlight(String flightNumber) async {
    if (useMock) {
      return await mock.getFlight(flightNumber);
    } else {
      return await real.getFlight(flightNumber);
    }
  }
}