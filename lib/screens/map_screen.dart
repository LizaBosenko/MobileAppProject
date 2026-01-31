import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../generated/app_localizations.dart';
import '../providers/location_provider.dart';
import '../providers/todo_providers.dart';

class MapScreenArgs {
  const MapScreenArgs({this.selectionMode = false, this.initialLocation});

  final bool selectionMode;
  final LatLng? initialLocation;
}

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.args});

  final MapScreenArgs? args;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  LatLng? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.args?.initialLocation;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locationAsync = ref.watch(currentLocationProvider);
    final todosAsync = ref.watch(todoListProvider);
    final selectionMode = widget.args?.selectionMode ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(currentLocationProvider),
            icon: const Icon(Icons.my_location_outlined),
            tooltip: l10n.useCurrentLocation,
          ),
        ],
      ),
      body: locationAsync.when(
        data: (location) {
          final center =
              _selected ?? location ?? const LatLng(52.2297, 21.0122);
          final markers = <Marker>[];

          if (location != null) {
            markers.add(
              Marker(
                point: location,
                width: 48,
                height: 48,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.blue,
                  size: 32,
                ),
              ),
            );
          }

          final todos = todosAsync.valueOrNull ?? [];
          for (final todo in todos) {
            final lat = todo.latitude;
            final lon = todo.longitude;
            if (lat == null || lon == null) {
              continue;
            }
            markers.add(
              Marker(
                point: LatLng(lat, lon),
                width: 48,
                height: 48,
                child: GestureDetector(
                  onTap: () => context.pushNamed(
                    'todo',
                    pathParameters: {'id': todo.id.toString()},
                  ),
                  child: Icon(
                    Icons.location_pin,
                    color: todo.completed ? Colors.green : Colors.red,
                    size: 36,
                  ),
                ),
              ),
            );
          }

          if (_selected != null && selectionMode) {
            markers.add(
              Marker(
                point: _selected!,
                width: 48,
                height: 48,
                child: const Icon(
                  Icons.place,
                  color: Colors.orange,
                  size: 36,
                ),
              ),
            );
          }

          return Column(
            children: [
              if (location == null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.locationUnavailable),
                ),
              if (selectionMode)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(l10n.selectOnMap),
                ),
              Expanded(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 13,
                    onTap: (tapPosition, point) {
                      if (!selectionMode) {
                        return;
                      }
                      setState(() => _selected = point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.mobileapp',
                    ),
                    MarkerLayer(markers: markers),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('$error')),
      ),
      floatingActionButton: selectionMode
          ? FloatingActionButton.extended(
              onPressed: _selected == null
                  ? null
                  : () => Navigator.of(context).pop(_selected),
              icon: const Icon(Icons.check),
              label: Text(l10n.useThisLocation),
            )
          : null,
    );
  }
}
