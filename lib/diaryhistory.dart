import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class DiaryHistoryPage extends StatefulWidget {
  const DiaryHistoryPage({Key? key}) : super(key: key);

  static const String id = '/diaryhistory';

  @override
  State<DiaryHistoryPage> createState() => _DiaryHistoryPageState();
}

class _DiaryHistoryPageState extends State<DiaryHistoryPage> {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref(
    'diary_entries',
  );

  // Format date and time
  String formatDateTime(String timestamp) {
    final dateTime = DateTime.tryParse(timestamp);
    if (dateTime == null) return timestamp;
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} "
        "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  // Delete entry
  Future<void> _deleteEntry(String id) async {
    await dbRef.child(id).remove();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Entry deleted')));
  }

  // Update entry
  Future<void> _updateEntry(String id, String newContent) async {
    await dbRef.child(id).update({'content': newContent});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Entry updated')));
  }

  // Open edit page
  void _openEditPage(String id, String content, String timestamp) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenDiaryPage(
          entryId: id,
          initialContent: content,
          timestamp: timestamp,
          onSave: (newContent) => _updateEntry(id, newContent),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Diary History"),
        backgroundColor: const Color.fromARGB(255, 71, 136, 111),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromRGBO(79, 126, 106, 1), Color(0xFF2F5C4B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<DatabaseEvent>(
          stream: dbRef.onValue,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
              return const Center(
                child: Text(
                  "No diary entries yet.",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              );
            }

            final data = Map<String, dynamic>.from(
              snapshot.data!.snapshot.value as Map,
            );

            final entries = data.entries.toList()
              ..sort((a, b) {
                final atime = a.value['timestamp'] ?? '';
                final btime = b.value['timestamp'] ?? '';
                return btime.toString().compareTo(atime.toString());
              });
  
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final id = entries[index].key;
                final content = entries[index].value['content'] ?? '';
                final timestamp = entries[index].value['timestamp'] ?? '';

                return Card(
                  color: const Color.fromARGB(255, 144, 177, 145),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(
                      content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    subtitle: Text(
                      formatDateTime(timestamp),
                      style: const TextStyle(color: Colors.white70),
                    ),
                    onTap: () => _openEditPage(id, content, timestamp),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: () => _deleteEntry(id),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ====== Full Screen Edit Page ======
class FullScreenDiaryPage extends StatefulWidget {
  final String entryId;
  final String initialContent;
  final String timestamp;
  final Function(String) onSave;

  const FullScreenDiaryPage({
    Key? key,
    required this.entryId,
    required this.initialContent,
    required this.timestamp,
    required this.onSave,
  }) : super(key: key);

  @override
  State<FullScreenDiaryPage> createState() => _FullScreenDiaryPageState();
}

class _FullScreenDiaryPageState extends State<FullScreenDiaryPage> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  String formatDateTime(String timestamp) {
    final dateTime = DateTime.tryParse(timestamp);
    if (dateTime == null) return timestamp;
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} "
        "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }

  void _save() {
    widget.onSave(_controller.text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 104, 172, 142),
      appBar: AppBar(
        title: const Text('Edit Diary Entry'),
        backgroundColor: const Color.fromARGB(255, 104, 172, 142),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formatDateTime(widget.timestamp),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.6,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Write your diary entry...",
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text("Save"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2F5C4B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
