import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'diaryhistory.dart';

class DiaryPage extends StatefulWidget {
  static const String id = '/diary';
  const DiaryPage({Key? key}) : super(key: key);

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  final TextEditingController _controller = TextEditingController();
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref('diary_entries');

  Future<void> _saveEntry() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final timestamp = DateTime.now().toIso8601String();

    try {
      await dbRef.push().set({
        'content': text,
        'timestamp': timestamp,
      });

      _controller.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry saved successfully!')),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const DiaryHistoryPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving entry: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromRGBO(79, 126, 106, 1), Color(0xFF2F5C4B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.6,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 144, 177, 145),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white70, width: 2),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.5,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Dear Diary,\nStart typing your thoughts...',
                      hintStyle: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _saveEntry,
                  icon: const Icon(Icons.save),
                  label: const Text("Save Entry"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 71, 136, 111),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DiaryHistoryPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.history),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 71, 136, 111),
                    foregroundColor: Colors.white,
                  ),
                  label: const Text("See More"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
