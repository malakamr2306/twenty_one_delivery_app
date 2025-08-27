import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color signatureRed = Color(0xFFBB1010);

class FeedbackNotesScreen extends StatefulWidget {
  const FeedbackNotesScreen({super.key});

  @override
  State<FeedbackNotesScreen> createState() => _FeedbackNotesScreenState();
}

class _FeedbackNotesScreenState extends State<FeedbackNotesScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _feedbackList = [];

  @override
  void initState() {
    super.initState();
    _loadFeedback();
  }

  Future<void> _loadFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    final savedFeedback = prefs.getStringList('feedbackList') ?? [];
    setState(() {
      _feedbackList.addAll(savedFeedback);
    });
  }

  Future<void> _saveFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('feedbackList', _feedbackList);
  }

  void _submitFeedback() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        _feedbackList.add('${DateTime.now().toString().split(' ')[0]}: ${_controller.text}');
        _controller.clear();
      });
      _saveFeedback();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Feedback or Notes"),
        backgroundColor: signatureRed,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Write your feedback or notes",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: signatureRed,
              ),
              child: const Text("Submit", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _feedbackList.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: const Icon(Icons.comment, color: signatureRed),
                      title: Text(_feedbackList[index]),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _feedbackList.removeAt(index);
                          });
                          _saveFeedback();
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}