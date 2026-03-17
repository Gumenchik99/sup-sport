import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/app_state.dart';
import '../models/models.dart';

class RatePlayersScreen extends StatefulWidget {
  final SportEvent event;

  const RatePlayersScreen({super.key, required this.event});

  @override
  State<RatePlayersScreen> createState() => _RatePlayersScreenState();
}

class _RatePlayersScreenState extends State<RatePlayersScreen> {
  final Map<String, int> _ratings = {};

  Future<List<Map<String, dynamic>>> _fetchParticipants(String currentUserId) async {
    final participantIds = widget.event.participants.where((id) => id != currentUserId).toList();
    if (participantIds.isEmpty) return [];

    // Firestore whereIn max 10 elements. To keep it simple, limit to 10 for now.
    final idsToFetch = participantIds.take(10).toList();

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: idsToFetch)
        .get();

    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  void _submitRatings(AppState appState) async {
    for (var entry in _ratings.entries) {
      if (entry.value != 0) {
        await appState.rateUser(entry.key, entry.value);
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Оцінки збережено. Дякуємо!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.user;

    if (user == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Оцінити гравців'),
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchParticipants(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Немає інших учасників для оцінювання.', style: TextStyle(color: Colors.grey)));
          }

          final participants = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: participants.length,
            itemBuilder: (context, index) {
              final p = participants[index];
              final pid = p['id'] as String;
              final name = p['name'] ?? 'Гравець';
              final currentRating = _ratings[pid] ?? 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 2,
                shadowColor: Colors.black.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF415A77),
                        child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(width: 15),
                      Expanded(child: Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.thumb_down, color: currentRating == -1 ? Colors.redAccent : Colors.grey.shade400),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              setState(() => _ratings[pid] = currentRating == -1 ? 0 : -1);
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.thumb_up, color: currentRating == 1 ? Colors.green : Colors.grey.shade400),
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              setState(() => _ratings[pid] = currentRating == 1 ? 0 : 1);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: ElevatedButton(
            onPressed: () {
              HapticFeedback.heavyImpact();
              _submitRatings(appState);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D1B2A),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('ЗБЕРЕГТИ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ),
    );
  }
}
