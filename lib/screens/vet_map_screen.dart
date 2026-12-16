import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../core/app_theme.dart';
import '../models/pet_models.dart';
import '../services/api_service.dart';

class VetMapScreen extends StatefulWidget {
  const VetMapScreen({super.key, this.useApi = false});

  final bool useApi;

  @override
  State<VetMapScreen> createState() => _VetMapScreenState();
}

class _VetMapScreenState extends State<VetMapScreen> {
  final MapController _mapController = MapController();
  LatLng _userPos = const LatLng(-6.2088, 106.8456); // Default fallback
  String _gpsStatus = 'Memuat GPS...';
  int _selectedIdx = 0;

  List<VetClinic> _clinics = const [
    VetClinic(
      id: 'v1',
      name: 'Klinik Hewan SunnyVet',
      address: 'Jl. Melati No. 14',
      openStatus: 'Buka • Tutup 21:00',
      rating: 4.9,
      latOffset: 0.005,
      lngOffset: 0.004,
    ),
    VetClinic(
      id: 'v2',
      name: 'PawCare Vet 24 Jam',
      address: 'Jl. Sudirman Kav. 8',
      openStatus: 'Buka 24 Jam • IGD',
      rating: 4.8,
      latOffset: -0.004,
      lngOffset: 0.008,
    ),
    VetClinic(
      id: 'v3',
      name: 'Drh. Maya Pet Clinic',
      address: 'Jl. Anggrek Raya 22',
      openStatus: 'Buka • Tutup 19:00',
      rating: 4.7,
      latOffset: 0.007,
      lngOffset: -0.006,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _locateUser();
    if (widget.useApi) {
      _loadClinicsFromApi();
    }
  }

  Future<void> _loadClinicsFromApi() async {
    try {
      final clinics = await ApiService.instance.fetchClinics();
      if (mounted && clinics.isNotEmpty) {
        setState(() {
          _clinics = clinics;
          _selectedIdx = 0;
        });
      }
    } catch (_) {
      // Tetap gunakan daftar klinik cadangan jika server belum aktif
    }
  }

  Future<void> _locateUser() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        setState(() => _gpsStatus = 'GPS nonaktif (mode simulasi)');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        setState(() => _gpsStatus = 'Izin lokasi ditolak (mode simulasi)');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() {
        _userPos = LatLng(pos.latitude, pos.longitude);
        _gpsStatus = 'GPS Aktif';
      });
      _mapController.move(_userPos, 14.5);
    } catch (_) {
      if (mounted) setState(() => _gpsStatus = 'Mode Simulasi Lokasi');
    }
  }

  String _distanceKm(VetClinic c) {
    final meters = Geolocator.distanceBetween(
      _userPos.latitude,
      _userPos.longitude,
      _userPos.latitude + c.latOffset,
      _userPos.longitude + c.lngOffset,
    );
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final selected = _clinics[_selectedIdx];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dokter Hewan Terdekat',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(_gpsStatus,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                ],
              ),
              IconButton.filled(
                onPressed: _locateUser,
                style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.ink),
                icon: const Icon(Icons.my_location_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Map Box
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(initialCenter: _userPos, initialZoom: 14.2),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.namakamu.mypetcare',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _userPos,
                        width: 36,
                        height: 36,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0284C7),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                      ...List.generate(_clinics.length, (i) {
                        final c = _clinics[i];
                        final active = i == _selectedIdx;
                        return Marker(
                          point: LatLng(_userPos.latitude + c.latOffset,
                              _userPos.longitude + c.lngOffset),
                          width: 96,
                          height: 40,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedIdx = i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppColors.ink, width: 1.5),
                              ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.local_hospital_rounded,
                                      size: 14,
                                      color: active
                                          ? AppColors.ink
                                          : AppColors.medicine,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(_distanceKm(c),
                                        style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800)),
                                  ],
                                ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Clinic Detail Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 4),
                      Text('${selected.rating} • ${_distanceKm(selected)}',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(selected.name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                Text('${selected.address} • ${selected.openStatus}',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
