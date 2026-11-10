import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../navigation/app_navigator.dart';
import '../services/app_state.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

/// Create a new trip or edit an existing one.
class TripEditorScreen extends StatefulWidget {
  final Trip? trip;
  final String? destinationId;
  const TripEditorScreen({super.key, this.trip, this.destinationId});

  @override
  State<TripEditorScreen> createState() => _TripEditorScreenState();
}

class _TripEditorScreenState extends State<TripEditorScreen> {
  static const int _maxDays = 30;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  String? _destId;
  bool _destError = false;
  late DateTime _start;
  late DateTime _end;
  late List<List<String>> _days;

  bool get _isEdit => widget.trip != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    if (t != null) {
      _nameCtrl = TextEditingController(text: t.name);
      _destId = t.destinationId;
      _start = t.startDate;
      _end = t.endDate;
      _days = t.days.map((d) => List<String>.from(d)).toList();
    } else {
      final today = DateUtils.dateOnly(DateTime.now());
      _nameCtrl = TextEditingController();
      _destId = widget.destinationId;
      _start = today;
      _end = today.add(const Duration(days: 1));
      _days = <List<String>>[<String>[], <String>[]];
      final d = destinationById(_destId ?? '');
      if (d != null) _nameCtrl.text = '${d.name} Trip';
    }
    _syncDays();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  int get _dayCount {
    final n = Trip.countDays(_start, _end);
    return n > _maxDays ? _maxDays : n;
  }

  /// Makes the number of day-boxes match the selected dates.
  void _syncDays() {
    final n = _dayCount;
    while (_days.length < n) {
      _days.add(<String>[]);
    }
    while (_days.length > n) {
      _days.removeLast();
    }
  }

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Select start date',
    );
    if (picked == null) return;
    setState(() {
      _start = DateUtils.dateOnly(picked);
      if (_end.isBefore(_start)) _end = _start;
      _syncDays();
    });
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _end.isBefore(_start) ? _start : _end,
      firstDate: _start,
      lastDate: DateTime(2100),
      helpText: 'Select end date',
    );
    if (picked == null) return;
    setState(() {
      _end = DateUtils.dateOnly(picked);
      _syncDays();
    });
  }

  void _chooseDestination(Destination d) {
    setState(() {
      if (_destId != d.id) {
        final hadPlaces = _days.any((day) => day.isNotEmpty);
        _destId = d.id;
        for (final day in _days) {
          day.clear();
        }
        if (hadPlaces) {
          showSnack(context, 'Destination changed - places were cleared.');
        }
      }
      _destError = false;
      if (_nameCtrl.text.trim().isEmpty) _nameCtrl.text = '${d.name} Trip';
    });
  }

  Future<void> _addPlace(int dayIndex) async {
    final dest = destinationById(_destId ?? '');
    if (dest == null) {
      setState(() => _destError = true);
      showSnack(context, 'Please choose a destination first.');
      return;
    }
    final picked = await showModalBottomSheet<Place>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Add a place to Day ${dayIndex + 1}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            for (final p in dest.places)
              ListTile(
                leading: const Icon(Icons.place),
                title: Text(p.name),
                subtitle: Text(p.category),
                enabled: !_days[dayIndex].contains(p.id),
                trailing: _days[dayIndex].contains(p.id)
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
                onTap: () => Navigator.pop(ctx, p),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() => _days[dayIndex].add(picked.id));
    }
  }

  void _save() {
    final formOk = _formKey.currentState!.validate();
    setState(() => _destError = _destId == null);
    if (!formOk || _destId == null) return;

    if (Trip.countDays(_start, _end) > _maxDays) {
      showSnack(context, 'A trip can be at most $_maxDays days long.');
      return;
    }

    final trip = Trip(
      id: widget.trip?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      destinationId: _destId!,
      startDate: _start,
      endDate: _end,
      days: _days.map((d) => List<String>.from(d)).toList(),
    );
    appState.saveTrip(trip);
    showSnack(context, _isEdit ? 'Trip updated' : 'Trip saved');

    if (_isEdit) {
      Navigator.of(context).pop(true);
    } else {
      AppNav.goToTab(context, 2); // show Saved Trips
    }
  }

  @override
  Widget build(BuildContext context) {
    final dest = destinationById(_destId ?? '');
    final placeCount = _days.fold<int>(0, (s, d) => s + d.length);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Trip' : 'My Trip Plan')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(_isEdit ? 'Save Changes' : 'Save Trip'),
                ),
              ),
            ),
          ),
        ),
      ),
      body: ResponsiveBody(
        maxWidth: 700,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Trip name',
                  hintText: 'e.g. Vizag Trip',
                  prefixIcon: Icon(Icons.edit_note),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Please enter a trip name';
                  }
                  if (v.trim().length < 3) return 'Name is too short';
                  return null;
                },
              ),
              const SizedBox(height: 18),
              const Text('Destination',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final d in kDestinations)
                    ChoiceChip(
                      label: Text(d.name),
                      selected: _destId == d.id,
                      onSelected: (_) => _chooseDestination(d),
                    ),
                ],
              ),
              if (_destError)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text('Please choose a destination',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12)),
                ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _DateTile(
                        label: 'Start date',
                        date: _start,
                        onTap: _pickStart),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child:
                        _DateTile(label: 'End date', date: _end, onTap: _pickEnd),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '${dest?.name ?? 'Trip'} • ${plural(_dayCount, 'Day')} • ${plural(placeCount, 'Place')}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _days.length; i++) _dayCard(i),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayCard(int i) {
    final ids = _days[i];
    final date = _start.add(Duration(days: i));
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Day ${i + 1}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Text(formatShortDate(date),
                    style: const TextStyle(color: Colors.grey)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _addPlace(i),
                  icon: const Icon(Icons.add_location_alt),
                  label: const Text('Add place'),
                ),
              ],
            ),
            if (ids.isEmpty)
              const Text('No places added yet',
                  style: TextStyle(color: Colors.grey))
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (var j = 0; j < ids.length; j++)
                    Chip(
                      avatar: const Icon(Icons.place, size: 16),
                      label: Text(
                          '${timeSlot(j)}: ${placeById(ids[j])?.name ?? 'Unknown'}'),
                      onDeleted: () => setState(() => ids.removeAt(j)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _DateTile(
      {required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(formatDate(date),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
