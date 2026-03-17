import 'package:cloud_firestore/cloud_firestore.dart';

enum SportType { football, tennis, basketball, volleyball }

enum CourtStatus { free, busy, repair }

enum SkillLevel { beginner, intermediate, professional }

class Court {
  final String id;
  final String name;
  final String address;
  final SportType type;
  final CourtStatus status;
  final double lat;
  final double lng;
  final String imageUrl;

  Court({
    required this.id,
    required this.name,
    required this.address,
    required this.type,
    required this.status,
    required this.lat,
    required this.lng,
    required this.imageUrl,
  });

  factory Court.fromFirestore(Map<String, dynamic> data, String id) {
    return Court(
      id: id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      type: SportType.values.firstWhere((e) => e.name == data['type'], orElse: () => SportType.football),
      status: CourtStatus.values.firstWhere((e) => e.name == data['status'], orElse: () => CourtStatus.free),
      lat: (data['lat'] ?? 0.0).toDouble(),
      lng: (data['lng'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
    );
  }
}

class SportEvent {
  final String id;
  final String courtId;
  final String title;
  final String description;
  final DateTime dateTime;
  final SportType sport;
  final SkillLevel skillLevel;
  final String organizerId;
  final List<String> participants;
  final int maxParticipants;

  SportEvent({
    required this.id,
    required this.courtId,
    required this.title,
    required this.description,
    required this.dateTime,
    required this.sport,
    required this.skillLevel,
    required this.organizerId,
    required this.participants,
    required this.maxParticipants,
  });

  factory SportEvent.fromFirestore(Map<String, dynamic> data, String id) {
    return SportEvent(
      id: id,
      courtId: data['courtId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      sport: SportType.values.firstWhere((e) => e.name == data['sport'], orElse: () => SportType.football),
      skillLevel: SkillLevel.values.firstWhere((e) => e.name == data['skillLevel'], orElse: () => SkillLevel.beginner),
      organizerId: data['organizerId'] ?? '',
      participants: List<String>.from(data['participants'] ?? []),
      maxParticipants: data['maxParticipants'] ?? 10,
    );
  }
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final String level;
  final int karma;
  final List<String> badges;
  final int gamesPlayed;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.level,
    this.karma = 0,
    this.badges = const [],
    this.gamesPlayed = 0,
  });

  factory AppUser.fromFirestore(Map<String, dynamic> data, String id) {
    return AppUser(
      id: id,
      name: data['name'] ?? 'Анонім',
      email: data['email'] ?? '',
      level: data['level'] ?? 'Beginner',
      karma: data['karma'] ?? 0,
      badges: List<String>.from(data['badges'] ?? []),
      gamesPlayed: data['gamesPlayed'] ?? 0,
    );
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessage.fromFirestore(Map<String, dynamic> data, String id) {
    return ChatMessage(
      id: id,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? 'Unknown',
      text: data['text'] ?? '',
      timestamp: data['timestamp'] != null ? (data['timestamp'] as Timestamp).toDate() : DateTime.now(),
    );
  }
}
