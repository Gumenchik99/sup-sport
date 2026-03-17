import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/app_state.dart';
import '../widgets/aurora_background.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final user = appState.user;

    if (user == null) return const Center(child: Text('Not logged in'));

    // Count past games where user was a participant
    final pastGamesCount = appState.events.where((e) => e.participants.contains(user.uid) && e.dateTime.isBefore(DateTime.now())).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          int karma = 0;
          if (snapshot.hasData && snapshot.data!.exists) {
            karma = snapshot.data!.data().toString().contains('karma') 
                ? (snapshot.data!.get('karma') as num).toInt() 
                : 0;
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: const Color(0xFF0D1B2A),
                flexibleSpace: FlexibleSpaceBar(
                  background: AuroraBackground(
                    child: Center( // Center everything in AuroraBackground
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40), // Offset for status bar
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                                ),
                                child: const CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Color(0xFF415A77),
                                  child: Icon(Icons.person, size: 50, color: Colors.white),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.blue, 
                                  shape: BoxShape.circle, 
                                  border: Border.all(color: const Color(0xFF0D1B2A), width: 3)
                                ),
                                child: const Icon(Icons.edit, size: 14, color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            appState.currentUser ?? 'Гравець', 
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                            child: Text(
                              karma >= 5 ? 'Рівень • Надійний' : 'Рівень • Новачок', 
                              style: const TextStyle(color: Colors.white70, fontSize: 12)
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildStatCard('Зіграно ігор', '$pastGamesCount', Icons.sports_soccer)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildStatCard('Карма', '$karma', Icons.thumb_up, iconColor: karma >= 0 ? Colors.green : Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      
                      _buildPremiumCard(),
                      const SizedBox(height: 30),
                      
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
                        ),
                        child: Column(
                          children: [
                            _buildOption(Icons.history, 'Історія ігор'),
                            const Divider(height: 1, indent: 60),
                            _buildOption(Icons.emoji_events_outlined, 'Досягнення'),
                            const Divider(height: 1, indent: 60),
                            _buildOption(Icons.settings_outlined, 'Налаштування'),
                            const Divider(height: 1, indent: 60),
                            _buildOption(Icons.logout, 'Вийти', color: Colors.red, onTap: () => appState.logout()),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, {Color iconColor = Colors.blue}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0D1B2A))),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildPremiumCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0D1B2A), Color(0xFF415A77)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: const Color(0xFF0D1B2A).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.workspace_premium, color: Colors.amber),
              ),
              const SizedBox(width: 15),
              const Text('SportMate PRO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 15),
          const Text('Отримуйте доступ до закритої аналітики, пріоритет у пошуку та створення турнірів.', style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.5)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0D1B2A),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('ПІДКЛЮЧИТИ ЗА 99₴/МІС', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(IconData icon, String title, {Color color = const Color(0xFF0D1B2A), VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
        child: Icon(icon, size: 22, color: color),
      ),
      title: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color)),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
    );
  }
}
