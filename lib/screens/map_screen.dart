import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/app_state.dart';
import '../models/models.dart';
import 'event_details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;
  final LatLng _defaultCenter = const LatLng(50.4501, 30.5234); // Kyiv

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _userLocation = LatLng(position.latitude, position.longitude);
      });
      _mapController.move(_userLocation!, 14.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final events = appState.events;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _defaultCenter,
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.sportmate',
              ),
              MarkerLayer(
                markers: [
                  // User Location Marker
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 50,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withOpacity(0.3),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.my_location,
                            color: Colors.blue,
                            size: 25,
                          ),
                        ),
                      ),
                    ),
                  // Event Markers
                  ...events.map((event) {
                    final court = appState.getCourtById(event.courtId);
                    return Marker(
                      point: LatLng(court.lat, court.lng),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context, 
                            MaterialPageRoute(
                              builder: (context) => EventDetailsScreen(event: event, court: court)
                            )
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getSportColor(event.sport),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            _getSportIcon(event.sport),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          Positioned(
            left: 20, // Moved to left since the main FAB is on the right
            bottom: 20,
            child: FloatingActionButton(
              heroTag: 'locate_me_fab',
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0D1B2A),
              mini: true,
              onPressed: () {
                if (_userLocation != null) {
                  _mapController.move(_userLocation!, 15.0);
                } else {
                  _determinePosition();
                }
              },
              child: const Icon(Icons.my_location),
            ),
          )
        ],
      ),
    );
  }

  Color _getSportColor(SportType type) {
    switch (type) {
      case SportType.football: return Colors.green;
      case SportType.tennis: return Colors.orange;
      case SportType.basketball: return Colors.orange.shade800;
      case SportType.volleyball: return Colors.blue;
    }
  }

  IconData _getSportIcon(SportType type) {
    switch (type) {
      case SportType.football: return Icons.sports_soccer;
      case SportType.tennis: return Icons.sports_tennis;
      case SportType.basketball: return Icons.sports_basketball;
      case SportType.volleyball: return Icons.sports_volleyball;
    }
  }
}
