import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../models/destination.dart';
import '../widgets/common_widgets.dart';
import '../widgets/destination_widgets.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;
  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _ctrl;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery.trim().toLowerCase();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    setState(() => _query = value.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final List<Destination> dests = _query.isEmpty
        ? kDestinations
        : kDestinations.where((d) => d.matches(_query)).toList();
    final List<Place> places = _query.isEmpty
        ? <Place>[]
        : allPlaces.where((p) => p.matches(_query)).toList();
    final noResults = _query.isNotEmpty && dests.isEmpty && places.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Destinations')),
      body: ResponsiveBody(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: _setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search places...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _ctrl.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _ctrl.clear();
                            _setQuery('');
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final d in kDestinations)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(d.name),
                        onPressed: () {
                          _ctrl.text = d.name;
                          _setQuery(d.name);
                        },
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: noResults
                  ? EmptyState(
                      icon: Icons.search_off,
                      title: 'No results found',
                      message:
                          'We could not find "${_ctrl.text.trim()}". Try another city or destination name.',
                      buttonLabel: 'Clear search',
                      onPressed: () {
                        _ctrl.clear();
                        _setQuery('');
                      },
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        if (dests.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text('Destinations (${dests.length})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                        for (final d in dests) DestinationTile(destination: d),
                        if (places.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text('Tourist places (${places.length})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                        for (final p in places)
                          PlaceTile(
                            place: p,
                            subtitle:
                                '${destinationById(p.destinationId)?.name ?? ''} • ${p.category}',
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
