import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user;
  bool _isLoading = false;
  List<Court> _courts = [];
  List<SportEvent> _events = [];
  List<AppUser> _topUsers = [];

  AppState() {
    _auth.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });

    // Listen to Courts
    _db.collection('courts').snapshots().listen((snapshot) {
      _courts = snapshot.docs.map((doc) => Court.fromFirestore(doc.data(), doc.id)).toList();
      notifyListeners();
    });

    // Listen to Events
    _db.collection('events').snapshots().listen((snapshot) {
      _events = snapshot.docs.map((doc) => SportEvent.fromFirestore(doc.data(), doc.id)).toList();
      notifyListeners();
    });

    // Listen to Top Users (Leaderboard)
    _db.collection('users').orderBy('karma', descending: true).limit(10).snapshots().listen((snapshot) {
      _topUsers = snapshot.docs.map((doc) => AppUser.fromFirestore(doc.data(), doc.id)).toList();
      notifyListeners();
    });
  }

  bool get isLoggedIn => _user != null;
  User? get user => _user;
  bool get isLoading => _isLoading;
  List<AppUser> get topUsers => _topUsers;

  String? get currentUser => _user?.email?.split('@').first;

  // Real Registration
  Future<String?> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await _db.collection('users').doc(result.user!.uid).set({
        'name': name,
        'email': email,
        'level': 'Beginner',
        'karma': 0,
        'badges': [],
        'gamesPlayed': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  // Real Login
  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  void logout() async {
    await _auth.signOut();
    notifyListeners();
  }

  // Add Event to Firestore
  Future<void> addEvent(SportEvent event) async {
    await _db.collection('events').add({
      'courtId': event.courtId,
      'title': event.title,
      'description': event.description,
      'dateTime': Timestamp.fromDate(event.dateTime),
      'sport': event.sport.name,
      'skillLevel': event.skillLevel.name,
      'organizerId': _user?.uid,
      'participants': [_user?.uid ?? 'anon'],
      'maxParticipants': event.maxParticipants,
    });

    // Award badge for first organized game
    if (_user != null) {
      _awardBadge(_user!.uid, 'Надійний капітан');
    }
  }

  Future<void> joinEvent(String eventId) async {
    if (_user == null) return;
    
    await _db.collection('events').doc(eventId).update({
      'participants': FieldValue.arrayUnion([_user!.uid]),
    });

    // Update stats
    final userRef = _db.collection('users').doc(_user!.uid);
    await _db.runTransaction((transaction) async {
      final snap = await transaction.get(userRef);
      if (!snap.exists) return;
      int count = (snap.data()?['gamesPlayed'] ?? 0) + 1;
      transaction.update(userRef, {'gamesPlayed': count});
      
      // Award badge for first game
      if (count == 1) {
        _awardBadge(_user!.uid, 'Перша гра');
      } else if (count >= 10) {
        _awardBadge(_user!.uid, 'Майстер спорту');
      }
    });
  }

  Future<void> _awardBadge(String userId, String badgeName) async {
    await _db.collection('users').doc(userId).update({
      'badges': FieldValue.arrayUnion([badgeName]),
    });
  }

  Future<void> rateUser(String targetUserId, int ratingValue) async {
    final docRef = _db.collection('users').doc(targetUserId);
    
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;
      
      final currentKarma = snapshot.data()?['karma'] ?? 0;
      transaction.update(docRef, {'karma': currentKarma + ratingValue});
    });
  }

  List<Court> get courts {
    final List<Court> fakeCourts = [
      Court(id: 'c_foot', name: 'Олімпійський Двір', address: 'вул. Велика Васильківська, 55', type: SportType.football, status: CourtStatus.free, lat: 50.4333, lng: 30.5219, imageUrl: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?q=80&w=1000'),
      Court(id: 'c_basket', name: 'SportLife Arena', address: 'пр-т Степана Бандери, 20', type: SportType.basketball, status: CourtStatus.busy, lat: 50.4888, lng: 30.4911, imageUrl: 'https://images.unsplash.com/photo-1546519638-68e109498ffc?q=80&w=1000'),
      Court(id: 'c_tennis', name: 'Центральні Корти', address: 'Парк Шевченка', type: SportType.tennis, status: CourtStatus.free, lat: 50.4418, lng: 30.5129, imageUrl: 'https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?q=80&w=1000'),
      Court(id: 'c_volly', name: 'Пляжна Зона', address: 'Гідропарк, Венеціанський острів', type: SportType.volleyball, status: CourtStatus.free, lat: 50.4455, lng: 30.5772, imageUrl: 'https://images.unsplash.com/photo-1612872087720-bb876e2e67d1?q=80&w=1000'),
    ];
    return [..._courts, ...fakeCourts];
  }

  List<SportEvent> get events => _events;

  List<SportEvent> get dashboardEvents {
    final List<SportEvent> fakeEvents = [
      SportEvent(
        id: 'f1',
        courtId: 'c_basket',
        title: 'Ранковий баскетбол 3х3',
        description: 'Збираємось на розминку, рівень будь-який.',
        dateTime: DateTime.now().add(const Duration(hours: 2)),
        sport: SportType.basketball,
        skillLevel: SkillLevel.beginner,
        organizerId: 'system',
        participants: ['u1', 'u2'],
        maxParticipants: 6,
      ),
      SportEvent(
        id: 'f2',
        courtId: 'c_foot',
        title: 'Футбол: Вечірній матч',
        description: 'Інтенсивна гра, шукаємо сильних гравців.',
        dateTime: DateTime.now().add(const Duration(days: 1, hours: 5)),
        sport: SportType.football,
        skillLevel: SkillLevel.professional,
        organizerId: 'system',
        participants: ['u3', 'u4', 'u5'],
        maxParticipants: 10,
      ),
      SportEvent(
        id: 'f3',
        courtId: 'c_tennis',
        title: 'Теніс (пари)',
        description: 'Дружня зустріч, маємо ракетки.',
        dateTime: DateTime.now().add(const Duration(days: 2)),
        sport: SportType.tennis,
        skillLevel: SkillLevel.intermediate,
        organizerId: 'system',
        participants: ['u6'],
        maxParticipants: 4,
      ),
      SportEvent(
        id: 'f4',
        courtId: 'c_volly',
        title: 'Волейбол на пляжі',
        description: 'Граємо до заходу сонця.',
        dateTime: DateTime.now().add(const Duration(hours: 8)),
        sport: SportType.volleyball,
        skillLevel: SkillLevel.beginner,
        organizerId: 'system',
        participants: ['u7', 'u8', 'u9', 'u10'],
        maxParticipants: 12,
      ),
      SportEvent(
        id: 'f5',
        courtId: 'c_foot',
        title: 'Нічний футбол 5х5',
        description: 'Гра під прожекторами.',
        dateTime: DateTime.now().add(const Duration(days: 1, hours: 10)),
        sport: SportType.football,
        skillLevel: SkillLevel.intermediate,
        organizerId: 'system',
        participants: ['u11', 'u12'],
        maxParticipants: 10,
      ),
    ];

    return [..._events, ...fakeEvents];
  }

  Court getCourtById(String id) {
    try {
      return courts.firstWhere((c) => c.id == id);
    } catch (e) {
      return Court(
        id: 'unknown',
        name: 'Спортивний майданчик',
        address: 'Локація уточнюється',
        type: SportType.football,
        status: CourtStatus.free,
        lat: 50.4501,
        lng: 30.5234,
        imageUrl: 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?q=80&w=1000',
      );
    }
  }
}
