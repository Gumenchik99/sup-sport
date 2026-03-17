import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import '../widgets/animated_pressable.dart';
import '../widgets/aurora_background.dart';
import '../widgets/empty_state_view.dart';
import 'create_event_screen.dart';
import 'event_details_screen.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SportType? _selectedSport;
  SkillLevel? _selectedLevel;
  String _selectedTime = 'Всі'; // 'Сьогодні', 'Цього тижня', 'Всі'

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    // Advanced filtering logic
    final filteredEvents = appState.dashboardEvents.where((e) {
      if (_selectedSport != null && e.sport != _selectedSport) return false;
      if (_selectedLevel != null && e.skillLevel != _selectedLevel) return false;
      
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final eventDate = DateTime(e.dateTime.year, e.dateTime.month, e.dateTime.day);

      if (_selectedTime == 'Сьогодні') {
        if (eventDate != today) return false;
      } else if (_selectedTime == 'Цього тижня') {
        final endOfWeek = today.add(const Duration(days: 7));
        if (eventDate.isBefore(today) || eventDate.isAfter(endOfWeek)) return false;
      }

      // Hide past events on Home screen
      if (e.dateTime.isBefore(now)) return false;

      return true;
    }).toList();

    // Sort by date (closest first)
    filteredEvents.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(appState),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Фільтри', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      if (_selectedSport != null || _selectedLevel != null || _selectedTime != 'Всі')
                        TextButton(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            setState(() {
                              _selectedSport = null;
                              _selectedLevel = null;
                              _selectedTime = 'Всі';
                            });
                          },
                          child: const Text('Скинути', style: TextStyle(color: Colors.redAccent)),
                        )
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Вид спорту:', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  _buildSportFilters(),
                  
                  const SizedBox(height: 15),
                  const Text('Рівень гравців:', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  _buildLevelFilters(),

                  const SizedBox(height: 15),
                  const Text('Коли граємо:', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  _buildTimeFilters(),

                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Активні ігри', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('${filteredEvents.length} знайдено', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (filteredEvents.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                title: 'Нічого не знайдено',
                subtitle: 'Спробуйте змінити фільтри пошуку, щоб знайти гру.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildEventCard(filteredEvents[index], appState),
                  childCount: filteredEvents.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.lightImpact();
          Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateEventScreen()));
        },
        backgroundColor: const Color(0xFF0D1B2A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Створити гру'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildSliverAppBar(AppState appState) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: const Color(0xFF0D1B2A),
      actions: [
        IconButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.push(context, MaterialPageRoute(builder: (context) => const LeaderboardScreen()));
          },
          icon: const Icon(Icons.emoji_events_outlined, color: Colors.white, size: 28),
          tooltip: 'Топ гравців',
        ),
        const SizedBox(width: 10),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: AuroraBackground(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Привіт, ${appState.user?.email?.split('@').first ?? "Гравець"}!', 
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16)),
                const Text('Знайди свою гру', 
                  style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSportFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('Всі', null, _selectedSport == null, (val) => setState(() => _selectedSport = null)),
          _buildFilterChip('Футбол', SportType.football, _selectedSport == SportType.football, (val) => setState(() => _selectedSport = SportType.football)),
          _buildFilterChip('Теніс', SportType.tennis, _selectedSport == SportType.tennis, (val) => setState(() => _selectedSport = SportType.tennis)),
          _buildFilterChip('Баскетбол', SportType.basketball, _selectedSport == SportType.basketball, (val) => setState(() => _selectedSport = SportType.basketball)),
          _buildFilterChip('Волейбол', SportType.volleyball, _selectedSport == SportType.volleyball, (val) => setState(() => _selectedSport = SportType.volleyball)),
        ],
      ),
    );
  }

  Widget _buildLevelFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('Будь-який', null, _selectedLevel == null, (val) => setState(() => _selectedLevel = null)),
          _buildFilterChip('Аматори', SkillLevel.beginner, _selectedLevel == SkillLevel.beginner, (val) => setState(() => _selectedLevel = SkillLevel.beginner)),
          _buildFilterChip('Середній', SkillLevel.intermediate, _selectedLevel == SkillLevel.intermediate, (val) => setState(() => _selectedLevel = SkillLevel.intermediate)),
          _buildFilterChip('Профі', SkillLevel.professional, _selectedLevel == SkillLevel.professional, (val) => setState(() => _selectedLevel = SkillLevel.professional)),
        ],
      ),
    );
  }

  Widget _buildTimeFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('Будь-коли', 'Всі', _selectedTime == 'Всі', (val) => setState(() => _selectedTime = 'Всі')),
          _buildFilterChip('Сьогодні', 'Сьогодні', _selectedTime == 'Сьогодні', (val) => setState(() => _selectedTime = 'Сьогодні')),
          _buildFilterChip('Цього тижня', 'Цього тижня', _selectedTime == 'Цього тижня', (val) => setState(() => _selectedTime = 'Цього тижня')),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, dynamic value, bool isSelected, Function(bool) onSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 10.0),
      child: FilterChip(
        label: Text(label, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        selected: isSelected,
        onSelected: (val) {
          HapticFeedback.selectionClick();
          onSelected(val);
        },
        backgroundColor: Colors.white,
        selectedColor: const Color(0xFF0D1B2A),
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.grey.shade300)),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      ),
    );
  }

  Widget _buildEventCard(SportEvent event, AppState appState) {
    final court = appState.getCourtById(event.courtId);
    final fillPercentage = event.participants.length / event.maxParticipants;
    
    return AnimatedPressable(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsScreen(event: event, court: court))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
        ),
        child: Column(
          children: [
            Hero(
              tag: 'event_image_${event.id}',
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                child: Image.network(court.imageUrl, height: 150, width: double.infinity, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(event.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 10),
                      _buildSkillBadge(event.skillLevel),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Expanded(child: Text(court.name, style: const TextStyle(color: Colors.grey, fontSize: 14), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: Colors.blueAccent),
                      const SizedBox(width: 5),
                      Text('${event.dateTime.day}.${event.dateTime.month} о ${event.dateTime.hour}:${event.dateTime.minute.toString().padLeft(2, '0')}', 
                        style: const TextStyle(color: Colors.blueAccent, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStackedAvatars(event.participants),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${event.participants.length}/${event.maxParticipants} гравців', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 5),
                          SizedBox(
                            width: 100,
                            child: LinearProgressIndicator(
                              value: fillPercentage,
                              backgroundColor: Colors.grey.shade200,
                              color: fillPercentage >= 1.0 ? Colors.red : const Color(0xFF0D1B2A),
                              borderRadius: BorderRadius.circular(10),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillBadge(SkillLevel level) {
    Color color;
    String text;
    switch (level) {
      case SkillLevel.beginner: color = Colors.green; text = 'АМАТОР'; break;
      case SkillLevel.intermediate: color = Colors.orange; text = 'СЕРЕДНІЙ'; break;
      case SkillLevel.professional: color = Colors.purple; text = 'ПРОФІ'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildStackedAvatars(List<String> participants) {
    final displayCount = participants.length > 3 ? 3 : participants.length;
    return Row(
      children: [
        SizedBox(
          width: 25.0 + (displayCount - 1) * 15.0 + (participants.length > 3 ? 30 : 0),
          height: 30,
          child: Stack(
            children: [
              for (int i = 0; i < displayCount; i++)
                Positioned(
                  left: i * 15.0,
                  child: Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFF1B263B),
                      child: Text(participants[i][0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  ),
                ),
              if (participants.length > 3)
                Positioned(
                  left: displayCount * 15.0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    child: Text('+${participants.length - 3}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
