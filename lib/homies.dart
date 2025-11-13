import 'package:flutter/material.dart';
import 'weather_service.dart';

// ✅ Shared task storage (starts empty)
List<String> tasks = [];

class NewsFeedPage extends StatefulWidget {
  const NewsFeedPage({super.key});
  static const String id = '/newsfeed';

  @override
  State<NewsFeedPage> createState() => _NewsFeedPageState();
}

class _NewsFeedPageState extends State<NewsFeedPage> {
  Map<String, dynamic>? data;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWeather("Tarlac"); // fetch weather when page opens
  }

  void fetchWeather(String city) {
    setState(() => isLoading = true);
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

  void _markTaskDone(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.dashboard, size: 80, color: Colors.green),
            const SizedBox(height: 20),

            const Text(
              'Welcome to your Dashboard!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Here you can see your daily summary.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            // 🌦 Weather Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Colors.green[100],
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: isLoading
                    ? const CircularProgressIndicator()
                    : data == null
                        ? const Text("Weather not available")
                        : Column(
                            children: [
                              Text(
                                data!['name'],
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "${data!['main']['temp']}°C | ${data!['weather'][0]['description']}",
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Humidity: ${data!['main']['humidity']}%",
                                style: const TextStyle(fontSize: 16),
                              ),
                              Text(
                                "Wind: ${data!['wind']['speed']} km/h",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
              ),
            ),

            const SizedBox(height: 30),

            // ✅ Task List
            const Text(
              "Your Tasks",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            tasks.isEmpty
                ? const Text("No tasks available 🎉")
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 20),
                        child: ListTile(
                          title: Text(tasks[index]),
                          trailing: ElevatedButton(
                            onPressed: () => _markTaskDone(index),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text("Done"),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
