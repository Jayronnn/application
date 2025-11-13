import 'package:flutter/material.dart';
import 'weather_service.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  static const String id = '/weather';

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  Map<String, dynamic>? data;
  bool isLoading = true;
  final TextEditingController _controller = TextEditingController(text: "Tarlac");

  @override
  void initState() {
    super.initState();
    fetchWeather("Tarlac");
  }

  void fetchWeather(String city) {
    setState(() {
      isLoading = true;
    });
    WeatherService.fetchWeather(city).then((res) {
      setState(() {
        data = res;
        isLoading = false;
      });
    }).catchError((error) {
      print("Error: $error");
      setState(() {
        isLoading = false;
        data = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4F7E6A), Color(0xFF2F5C4B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // 🔍 Search Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter city name",
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white24,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        fetchWeather(value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      fetchWeather(_controller.text);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.search),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🌦 Weather Display
            Expanded(
              child: Center(
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : data == null
                        ? const Text(
                            "City not found",
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                data!['name'],
                                style: const TextStyle(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Icon(
                                Icons.cloud,
                                size: 100,
                                color: Colors.white.withOpacity(0.9),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${data!['main']['temp']}°C',
                                style: const TextStyle(
                                  fontSize: 50,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                data!['weather'][0]['description'],
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 30),
                              Card(
                                color: Colors.white24,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Column(
                                        children: [
                                          const Icon(Icons.water_drop, color: Colors.white),
                                          const SizedBox(height: 5),
                                          Text(
                                            "${data!['main']['humidity']}%",
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                          const Text(
                                            "Humidity",
                                            style: TextStyle(color: Colors.white70, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          const Icon(Icons.air, color: Colors.white),
                                          const SizedBox(height: 5),
                                          Text(
                                            "${data!['wind']['speed']} km/h",
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                          const Text(
                                            "Wind",
                                            style: TextStyle(color: Colors.white70, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
