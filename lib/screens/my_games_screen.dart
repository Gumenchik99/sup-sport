import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../widgets/animated_pressable.dart';
import '../widgets/aurora_background.dart';
import '../widgets/empty_state_view.dart';
import 'event_details_screen.dart';
import 'rate_players_screen.dart';

class MyGamesScreen extends StatelessWidget {
  const MyGamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.user;
    
    if (user == null) return const Center(child: Text('Please log in'));

    final myEvents = appState.events.where((e) => e.participants.contains(user.uid)).toList();
    final now = DateTime.now();

    final activeEvents = myEvents.where((e) => e.dateTime.isAfter(now)).toList();
    final pastEvents = myEvents.where((e) => e.dateTime.isBefore(now)).toList();

    // Sort: active closest first, past most recent first
    activeEvents.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    pastEvents.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          if (myEvents.isEmpty)
            _buildEmptyState()
          else ...[
            if (activeEvents.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 20, 24, 10),
                  child: Text('Майбутні ігри', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildEventCard(context, activeEvents[index], appState, isActive: true),
                    childCount: activeEvents.length,
                  ),
                ),
              ),
            ],
            if (pastEvents.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 30, 24, 10),
                  child: Text('Минулі ігри', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildEventCard(context, pastEvents[index], appState, isActive: false),
                    childCount: pastEvents.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)), // Bottom padding
            ],
          ]
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 150,
      pinned: true,
      backgroundColor: const Color(0xFF0D1B2A),
      flexibleSpace: FlexibleSpaceBar(
        background: AuroraBackground(
          child: const Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Мої Ігри', 
                  style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const SliverFillRemaining(
      child: EmptyStateView(
        icon: Icons.sports_basketball_outlined,
        title: 'Ви ще не приєдналися до жодної гри.',
        subtitle: 'Знайдіть цікаву подію на мапі або у списку',
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, SportEvent event, AppState appState, {required bool isActive}) {
    // Safety check for court
    final court = appState.getCourtById(event.courtId);
    
    return AnimatedPressable(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsScreen(event: event, court: court))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(court.imageUrl, width: 60, height: 60, fit: BoxFit.cover, 
                  color: isActive ? null : Colors.grey, colorBlendMode: isActive ? null : BlendMode.saturation,
                  errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200, width: 60, height: 60, child: const Icon(Icons.image_not_supported)),
                ),
              ),
              title: Text(event.title, style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? Colors.black : Colors.grey)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(child: Text(court.name, style: const TextStyle(color: Colors.grey, fontSize: 12), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${event.dateTime.day}.${event.dateTime.month} о ${event.dateTime.hour}:${event.dateTime.minute.toString().padLeft(2, '0')}', 
                        style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ],
              ),
              trailing: isActive ? const Icon(Icons.chevron_right) : null,
            ),
            if (!isActive)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      Navigator.push(context, MaterialPageRoute(builder: (context) => RatePlayersScreen(event: event)));
                    },
                    icon: const Icon(Icons.star_outline),
                    label: const Text('ОЦІНИТИ ГРАВЦІВ'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0D1B2A),
                      side: const BorderSide(color: Color(0xFF0D1B2A)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
