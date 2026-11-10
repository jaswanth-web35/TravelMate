import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:latlong2/latlong.dart' as ll;

import '../data/destinations_data.dart';
import '../models/destination.dart';
import '../navigation/app_navigator.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_config.dart';
import '../utils/geo.dart';
import '../utils/helpers.dart';
import '../widgets/favourite_button.dart';

/// Interactive map with markers for tourist places.
/// Android (if enabled in AppConfig): Google Maps. Everything else: OpenStreetMap.
class MapScreen extends StatefulWidget {
  final Destination? destination;
  final Place? place;
  final bool showBack;

  const MapScreen({
    super.key,
    this.destination,
    this.place,
    this.showBack = false,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _fm = MapController();
  gm.GoogleMapController? _gm;

  Destination? _filter;
  Place? _selected;
  ll.LatLng? _myPos;
  bool _locating = false;

  bool get _useGoogle =>
      AppConfig.useGoogleMapsOnAndroid && !kIsWeb && Platform.isAndroid;

  List<Place> get _places => _filter?.places ?? allPlaces;

  @override
  void initState() {
    super.initState();
    _selected = widget.place;
    _filter =
        widget.destination ??
        (widget.place != null
            ? destinationById(widget.place!.destinationId)
            : null);
  }

  ll.LatLng get _initialCenter {
    if (_selected != null) return ll.LatLng(_selected!.lat, _selected!.lng);
    if (_filter != null) return ll.LatLng(_filter!.lat, _filter!.lng);
    return ll.LatLng(21.0, 78.5);
  }

  double get _initialZoom {
    if (_selected != null) return 14;
    if (_filter != null) return 11;
    return 4.5;
  }

  void _moveTo(double lat, double lng, double zoom) {
    if (_useGoogle) {
      _gm?.animateCamera(
        gm.CameraUpdate.newLatLngZoom(gm.LatLng(lat, lng), zoom),
      );
    } else {
      try {
        _fm.move(ll.LatLng(lat, lng), zoom);
      } catch (_) {}
    }
  }

  void _select(Place p) {
    setState(() => _selected = p);
    _moveTo(p.lat, p.lng, 14);
  }

  void _setFilter(Destination? d) {
    setState(() {
      _filter = d;
      _selected = null;
    });
    if (d == null) {
      _moveTo(21.0, 78.5, 4.5);
    } else {
      _moveTo(d.lat, d.lng, 11);
    }
  }

  void _zoom(double delta) {
    try {
      final cam = _fm.camera;
      _fm.move(cam.center, (cam.zoom + delta).clamp(2.0, 18.0).toDouble());
    } catch (_) {}
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    final result = await LocationService.getCurrent();
    if (!mounted) return;
    setState(() => _locating = false);

    if (result.position == null) {
      showSnack(context, result.error ?? 'Could not get your location.');
      return;
    }
    final pos = result.position!;
    setState(() => _myPos = ll.LatLng(pos.latitude, pos.longitude));
    _moveTo(pos.latitude, pos.longitude, 14);
  }

  Widget _buildOsmMap() {
    return FlutterMap(
      mapController: _fm,
      options: MapOptions(
        initialCenter: _initialCenter,
        initialZoom: _initialZoom,
        onTap: (_, _) => setState(() => _selected = null),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: AppConfig.userAgent,
        ),
        MarkerLayer(
          markers: [
            for (final p in _places)
              Marker(
                point: ll.LatLng(p.lat, p.lng),
                width: 46,
                height: 46,
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: () => _select(p),
                  child: Icon(
                    Icons.location_on,
                    size: _selected?.id == p.id ? 46 : 38,
                    color: _selected?.id == p.id
                        ? AppColors.orange
                        : Colors.red,
                  ),
                ),
              ),
            if (_myPos != null)
              Marker(
                point: _myPos!,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4),
                    ],
                  ),
                ),
              ),
          ],
        ),
        RichAttributionWidget(
          attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
        ),
      ],
    );
  }

  Widget _buildGoogleMap() {
    final c = _initialCenter;
    return gm.GoogleMap(
      initialCameraPosition: gm.CameraPosition(
        target: gm.LatLng(c.latitude, c.longitude),
        zoom: _initialZoom,
      ),
      onMapCreated: (controller) => _gm = controller,
      onTap: (_) => setState(() => _selected = null),
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      markers: {
        for (final p in _places)
          gm.Marker(
            markerId: gm.MarkerId(p.id),
            position: gm.LatLng(p.lat, p.lng),
            infoWindow: gm.InfoWindow(title: p.name),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
              _selected?.id == p.id
                  ? gm.BitmapDescriptor.hueOrange
                  : gm.BitmapDescriptor.hueRed,
            ),
            onTap: () => _select(p),
          ),
        if (_myPos != null)
          gm.Marker(
            markerId: const gm.MarkerId('me'),
            position: gm.LatLng(_myPos!.latitude, _myPos!.longitude),
            infoWindow: const gm.InfoWindow(title: 'You are here'),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
              gm.BitmapDescriptor.hueAzure,
            ),
          ),
      },
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _placeCard(Place p) {
    final dest = destinationById(p.destinationId);
    String? away;
    if (_myPos != null) {
      away = formatDistance(
        haversineKm(_myPos!.latitude, _myPos!.longitude, p.lat, p.lng),
      );
    }
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${dest?.name ?? ''} • ${p.category}${away != null ? ' • $away away' : ''}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                FavouriteButton(id: p.id),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _selected = null),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => openDirections(context, p.lat, p.lng),
                    icon: const Icon(Icons.directions),
                    label: const Text('Directions'),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: 'Weather',
                  onPressed: () =>
                      AppNav.openWeather(context, destination: dest),
                  icon: const Icon(Icons.wb_sunny),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final google = _useGoogle;
    return Scaffold(
      appBar: widget.showBack
          ? AppBar(title: Text(_filter?.name ?? 'Map'))
          : null,
      body: Stack(
        children: [
          Positioned.fill(child: google ? _buildGoogleMap() : _buildOsmMap()),
          // Destination filter chips
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  children: [
                    _filterChip(
                      'All places',
                      _filter == null,
                      () => _setFilter(null),
                    ),
                    for (final d in kDestinations)
                      _filterChip(
                        d.name,
                        _filter?.id == d.id,
                        () => _setFilter(d),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Zoom + my location buttons
          Positioned(
            right: 12,
            top: widget.showBack ? 70 : 100,
            child: Column(
              children: [
                if (!google) ...[
                  FloatingActionButton.small(
                    heroTag: 'zoom_in_${widget.hashCode}',
                    onPressed: () => _zoom(1),
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'zoom_out_${widget.hashCode}',
                    onPressed: () => _zoom(-1),
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(height: 8),
                ],
                FloatingActionButton.small(
                  heroTag: 'locate_${widget.hashCode}',
                  tooltip: 'My location',
                  onPressed: _locating ? null : _locate,
                  child: _locating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
          // Selected place details
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _selected != null
                        ? _placeCard(_selected!)
                        : Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Text(
                                'Tap a red marker to see place details',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
