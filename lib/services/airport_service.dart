import '../model/airport_model.dart';

class AirportService {
  List<AirportModel> getAirports(String query) {
    List<AirportModel> airports = [
      AirportModel(name: "RGIA Airport", code: "HYD", city: "Hyderabad"),
      AirportModel(name: "Delhi Airport", code: "DEL", city: "Delhi"),
      AirportModel(name: "Mumbai Airport", code: "BOM", city: "Mumbai"),
    ];

    return airports
        .where((a) =>
    a.city.toLowerCase().contains(query.toLowerCase()) ||
        a.code.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}