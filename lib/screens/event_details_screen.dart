import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import 'chat_screen.dart';

import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class EventDetailsScreen extends StatelessWidget {
  final SportEvent event;
  final Court court;

  const EventDetailsScreen({super.key, required this.event, required this.court});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.user;
    final isJoined = user != null && event.participants.contains(user.uid);
    final isFull = event.participants.length >= event.maxParticipants;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            leading: IconButton(
              icon: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.arrow_back, color: Colors.black)),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'event_image_${event.id}',
                    child: Image.network(court.imageUrl, fit: BoxFit.cover),
                  ),
                  Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.8), Colors.transparent]))),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(event.sport.name.toUpperCase(), style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      Text(DateFormat('dd MMM, HH:mm').format(event.dateTime), style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(event.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text(court.address, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text('Локація', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), border: Border.all(color: Colors.grey.shade200)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: FlutterMap(
                        options: MapOptions(initialCenter: LatLng(court.lat, court.lng), initialZoom: 15),
                        children: [
                          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(court.lat, court.lng),
                                child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text('Про гру', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(event.description, style: const TextStyle(color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 30),
                  const Text('Учасники', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 10,
                    children: event.participants.map((p) => CircleAvatar(radius: 25, backgroundColor: Colors.blue.shade100, child: Text(p[0].toUpperCase()))).toList(),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))]),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: (isJoined || isFull) ? null : () async {
                  HapticFeedback.heavyImpact();
                  await appState.joinEvent(event.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ви приєдналися до гри!')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D1B2A), 
                  foregroundColor: Colors.white, 
                  minimumSize: const Size(double.infinity, 55), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                ),
                child: Text(isJoined ? 'ВИ В ГРІ' : (isFull ? 'ГРУПА ПОВНА' : 'ПРИЄДНАТИСЯ'), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 15),
            IconButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(event: event)));
              },
              icon: const Icon(Icons.chat_bubble_outline),
              padding: const EdgeInsets.all(15),
              style: IconButton.styleFrom(backgroundColor: Colors.grey.shade100, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            ),
          ],
        ),
      ),
    );
  }
}
