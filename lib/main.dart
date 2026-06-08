import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/flight_service.dart';
import 'model/flight_model.dart';
import 'services/notification_service.dart';
import 'services/voice_service.dart';
import 'services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  runApp(const FlightApp());
}

class FlightApp extends StatelessWidget {
  const FlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FlightHome(),
    );
  }
}

class FlightHome extends StatefulWidget {
  const FlightHome({super.key});

  @override
  State<FlightHome> createState() => _FlightHomeState();
}

class _FlightHomeState extends State<FlightHome>
    with SingleTickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();
  final FlightService service = FlightService();
  final WeatherService weatherService = WeatherService();


  String flight = "";
  String from = "HYD";
  String to = "DEL";
  String status = "";

  String airline = "";
  String departureTime = "";
  String arrivalTime = "";

  String departureWeather ="";
  String arrivalWeather ="";

  bool loading = false;

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    controller.dispose();
    super.dispose();
  }

  void smartCheck(String status) {
    if (!mounted) return;

    if (status == "DELAYED") {
      NotificationService.showNotification(
        "⚠ Flight Delayed",
        "Your flight $flight is delayed",
      );

      VoiceService.speak(
        "Attention. Flight $flight is delayed.",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠ Flight is DELAYED"),
          backgroundColor: Colors.red,
        ),
      );

    } else if (status == "ON ROUTE") {
      NotificationService.showNotification(
        "✈ Flight On Time",
        "Your flight $flight is on schedule",
      );

      VoiceService.speak(
        "Good news. Flight $flight is on time.",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✔ Flight is ON TIME"),
          backgroundColor: Colors.green,
        ),
      );

    }
  }

  Future<void> search() async {
    final input = controller.text.trim().toUpperCase();


    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a flight number"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    final List<FlightModel> result = await service.getFlight(input);

    setState(() {
      loading = false;

      if (result.isNotEmpty) {
        flight = result[0].flightNumber;
        from = result[0].departure;
        to = result[0].arrival;
        status = result[0].status;

        airline = result[0].airline;
        departureTime = result[0].departureTime;
        arrivalTime = result[0].arrivalTime;
        arrivalTime = result[0].arrivalTime;
      } else {
        flight = "";
        from = "HYD";
        to = "DEL";
        status = "NOT FOUND";

        airline = "";
        departureTime = "";
        arrivalTime = "";
      }
    });

    smartCheck(status);
    try {
      final depWeather =
      await weatherService.getWeather(result[0].departure);

      final arrWeather =
      await weatherService.getWeather(result[0].arrival);

      departureWeather =
      "${depWeather['main']['temp']}°C, ${depWeather['weather'][0]['main']}";

      arrivalWeather =
      "${arrWeather['main']['temp']}°C, ${arrWeather['weather'][0]['main']}";
    } catch (e) {
      departureWeather = "Weather unavailable";
      arrivalWeather = "Weather unavailable";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "✈ Flight Tracker Pro",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Enter Flight No (AI101)",
                    hintStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: search,
                    child: const Text("TRACK FLIGHT"),
                  ),
                ),

                const SizedBox(height: 30),

                if (loading)
                  const Center(child: CircularProgressIndicator()),

                if (!loading && flight.isNotEmpty)
                  Column(
                    children: [

                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(from,
                                style: const TextStyle(color: Colors.white)),
                            const Expanded(
                              child: Divider(
                                color: Colors.white38,
                                thickness: 2,
                              ),
                            ),
                            const Icon(Icons.flight, color: Colors.white),
                            const Expanded(
                              child: Divider(
                                color: Colors.white38,
                                thickness: 2,
                              ),
                            ),
                            Text(to,
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: status == "ON ROUTE"
                              ? Colors.green
                              : Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              airline,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text("Flight: $flight",
                                style: const TextStyle(color: Colors.white)),
                            Text("From: $from",
                                style: const TextStyle(color: Colors.white)),
                            Text("To: $to",
                                style: const TextStyle(color: Colors.white)),
                            Text("Departure: $departureTime",
                                style: const TextStyle(color: Colors.white)),
                            Text("Arrival: $arrivalTime",
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}