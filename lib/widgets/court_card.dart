import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../screens/event_details_screen.dart';

class CourtCard extends StatelessWidget {
  final Court court;

  const CourtCard({super.key, required this.court});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final appState = Provider.of<AppState>(context, listen: false);
        final courtEvents = appState.events.where((e) => e.courtId == court.id).toList();
        
        if (courtEvents.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EventDetailsScreen(event: courtEvents.first, court: court),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('На цьому майданчику поки немає активних ігор.'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        }
      },
      child: Container(
        width: 320,
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0D1B2A).withOpacity(0.08),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      court.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: Icon(Icons.image_not_supported, color: Colors.grey.shade400),
                      ),
                    ),
                    // Gradient overlay for text readability
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      height: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 15,
                      right: 15,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8, height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _getStatusColor(court.status),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _getStatusLabel(court.status),
                              style: TextStyle(
                                color: const Color(0xFF0D1B2A),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(_getSportIcon(court.type), size: 20, color: const Color(0xFF415A77)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              court.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600, 
                                fontSize: 18,
                                color: Color(0xFF0D1B2A),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              court.address,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w300),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(CourtStatus status) {
    switch (status) {
      case CourtStatus.free:
        return const Color(0xFF4CAF50);
      case CourtStatus.busy:
        return const Color(0xFFFF9800);
      case CourtStatus.repair:
        return const Color(0xFFF44336);
    }
  }

  String _getStatusLabel(CourtStatus status) {
    switch (status) {
      case CourtStatus.free:
        return 'ВІЛЬНО';
      case CourtStatus.busy:
        return 'ЗАЙНЯТО';
      case CourtStatus.repair:
        return 'РЕМОНТ';
    }
  }

  IconData _getSportIcon(SportType type) {
    switch (type) {
      case SportType.football:
        return Icons.sports_soccer_outlined;
      case SportType.basketball:
        return Icons.sports_basketball_outlined;
      case SportType.tennis:
        return Icons.sports_tennis_outlined;
      case SportType.volleyball:
        return Icons.sports_volleyball_outlined;
    }
  }
}
