import 'package:flutter/material.dart';
import '../services/mock_flight_service.dart';
import '../model/flight_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = MockFlightService();
  List<FlightModel> flights = [];

  void searchFlight() async {
    final result = await service.getFlight("6E234");

    setState(() {
      flights = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Flight Tracker")),

      body: Column(
        children: [
          ElevatedButton(
            onPressed: searchFlight,
            child: const Text("Search Flight"),
          ),

          Expanded(
            child: ListView(
              children: flights.map((flight) {
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(flight.airline),
                    subtitle: Text(
                      "${flight.departure} → ${flight.arrival}",
                    ),
                    trailing: Text(flight.status),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}