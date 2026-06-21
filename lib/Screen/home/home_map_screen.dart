import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../constant/app_colors.dart';
import '../../helper/custom/app_empty_state.dart';
import '../../helper/lang/dictionary_map.dart';
import '../../helper/location/location_service.dart';
import '../request/model/blood_request_model.dart';
import 'widgets/home_map_request_card.dart';

enum _MapFilter { all, critical }

class HomeMapScreen extends StatefulWidget {
  const HomeMapScreen({
    super.key,
    required this.requests,
    required this.canDonate,
  });

  final List<BloodRequestModel> requests;
  final bool canDonate;

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  static const LatLng _defaultCenter = LatLng(31.9539, 35.9106);

  final LocationService _locationService = LocationService();
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController(viewportFraction: 0.92);

  GoogleMapController? _mapController;
  LatLng? _userLocation;
  _MapFilter _filter = _MapFilter.all;
  String _searchQuery = '';
  int _selectedIndex = 0;
  bool _isLoadingLocation = true;

  List<BloodRequestModel> get _locatedRequests =>
      widget.requests.where((request) => request.hasLocation).toList();

  List<BloodRequestModel> get _visibleRequests {
    var items = _locatedRequests;

    if (_filter == _MapFilter.critical) {
      items = items
          .where(
            (request) => request.isCritical || request.urgency == 'CRITICAL',
          )
          .toList();
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return items;

    return items.where((request) {
      final haystack = [
        request.hospitalName,
        request.patientName,
        request.locationAddress,
        request.bloodType,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final query = _searchController.text;
      if (query == _searchQuery) return;
      setState(() {
        _searchQuery = query;
        _selectedIndex = 0;
      });
      unawaited(_syncSelectionToMap(animate: false));
    });
    unawaited(_loadUserLocation());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadUserLocation() async {
    try {
      final location = await _locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _userLocation = LatLng(location.latitude, location.longitude);
        _isLoadingLocation = false;
      });
      await _fitVisibleMarkers();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingLocation = false);
      await _fitVisibleMarkers();
    }
  }

  Set<Marker> get _markers {
    final items = _visibleRequests;
    return items.asMap().entries.map((entry) {
      final index = entry.key;
      final request = entry.value;
      final isSelected = index == _selectedIndex;
      final isCritical = request.isCritical || request.urgency == 'CRITICAL';

      return Marker(
        markerId: MarkerId(request.id),
        position: LatLng(request.latitude, request.longitude),
        onTap: () => _selectIndex(index),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isSelected
              ? BitmapDescriptor.hueRose
              : isCritical
                  ? BitmapDescriptor.hueRed
                  : BitmapDescriptor.hueAzure,
        ),
        zIndexInt: isSelected ? 2 : 1,
      );
    }).toSet();
  }

  Future<void> _onMapCreated(GoogleMapController controller) async {
    _mapController = controller;
    await _fitVisibleMarkers();
  }

  Future<void> _fitVisibleMarkers() async {
    final controller = _mapController;
    if (controller == null) return;

    final items = _visibleRequests;
    if (items.isEmpty) {
      final target = _userLocation ?? _defaultCenter;
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(target, 12),
      );
      return;
    }

    if (items.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(items.first.latitude, items.first.longitude),
          14,
        ),
      );
      return;
    }

    final bounds = _boundsFor(items);
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 72));
  }

  LatLngBounds _boundsFor(List<BloodRequestModel> items) {
    var minLat = items.first.latitude;
    var maxLat = items.first.latitude;
    var minLng = items.first.longitude;
    var maxLng = items.first.longitude;

    for (final request in items.skip(1)) {
      minLat = minLat < request.latitude ? minLat : request.latitude;
      maxLat = maxLat > request.latitude ? maxLat : request.latitude;
      minLng = minLng < request.longitude ? minLng : request.longitude;
      maxLng = maxLng > request.longitude ? maxLng : request.longitude;
    }

    if (_userLocation != null) {
      minLat = minLat < _userLocation!.latitude ? minLat : _userLocation!.latitude;
      maxLat = maxLat > _userLocation!.latitude ? maxLat : _userLocation!.latitude;
      minLng = minLng < _userLocation!.longitude ? minLng : _userLocation!.longitude;
      maxLng = maxLng > _userLocation!.longitude ? maxLng : _userLocation!.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  Future<void> _selectIndex(int index) async {
    if (index < 0 || index >= _visibleRequests.length) return;

    setState(() => _selectedIndex = index);

    if (_pageController.hasClients) {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }

    await _syncSelectionToMap();
  }

  Future<void> _syncSelectionToMap({bool animate = true}) async {
    final controller = _mapController;
    if (controller == null) return;

    final items = _visibleRequests;
    if (items.isEmpty) {
      if (animate) await _fitVisibleMarkers();
      return;
    }

    final safeIndex = _selectedIndex.clamp(0, items.length - 1);
    if (safeIndex != _selectedIndex) {
      setState(() => _selectedIndex = safeIndex);
    }

    final request = items[safeIndex];
    final update = CameraUpdate.newLatLng(
      LatLng(request.latitude, request.longitude),
    );

    if (animate) {
      await controller.animateCamera(update);
    } else {
      await controller.moveCamera(update);
    }
  }

  Future<void> _centerOnUser() async {
    final controller = _mapController;
    if (controller == null || _userLocation == null) return;

    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(_userLocation!, 14),
    );
  }

  void _setFilter(_MapFilter filter) {
    if (_filter == filter) return;
    setState(() {
      _filter = filter;
      _selectedIndex = 0;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
    unawaited(_fitVisibleMarkers());
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleRequests;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _userLocation ?? _defaultCenter,
              zoom: 12,
            ),
            onMapCreated: _onMapCreated,
            markers: _markers,
            mapType: MapType.hybrid,
            myLocationEnabled: _userLocation != null,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),
          Positioned(
            top: topPadding + 8,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      onPressed: Get.back,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: 'Search requests on map'.lang,
                                  border: InputBorder.none,
                                  isDense: true,
                                  hintStyle: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 14,
                                  ),
                                ),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: 'All requests'.lang,
                        isSelected: _filter == _MapFilter.all,
                        onTap: () => _setFilter(_MapFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Critical only'.lang,
                        isSelected: _filter == _MapFilter.critical,
                        onTap: () => _setFilter(_MapFilter.critical),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isLoadingLocation)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primary,
                backgroundColor: Colors.transparent,
              ),
            ),
          Positioned(
            left: 16,
            bottom: items.isEmpty ? 120 : 190,
            child: _CircleIconButton(
              icon: Icons.my_location_rounded,
              onPressed: _userLocation == null ? null : _centerOnUser,
            ),
          ),
          if (items.isEmpty)
            Positioned(
              left: 24,
              right: 24,
              bottom: 40,
              child: AppEmptyState(
                message: _locatedRequests.isEmpty
                    ? 'No locations on map'.lang
                    : 'No requests found'.lang,
                icon: Icons.location_off_outlined,
              ),
            )
          else
            Positioned(
              left: 0,
              right: 0,
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
              height: 168,
              child: PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                onPageChanged: (index) {
                  setState(() => _selectedIndex = index);
                  unawaited(_syncSelectionToMap());
                },
                itemBuilder: (context, index) {
                  return HomeMapRequestCard(
                    request: items[index],
                    canDonate: widget.canDonate,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: const Color(0x33000000),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: onPressed == null ? AppColors.textMuted : AppColors.primary,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
