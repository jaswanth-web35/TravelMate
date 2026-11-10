import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/trip.dart';
import '../services/app_state.dart';

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> weekdayShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String plural(int n, String word) => '$n $word${n == 1 ? '' : 's'}';

/// 150000 -> ₹1,50,000 (Indian number style)
String formatRupees(int value) {
  final s = value.abs().toString();
  String out;
  if (s.length <= 3) {
    out = s;
  } else {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    out = '${parts.join(',')},$last3';
  }
  final sign = value < 0 ? '-' : '';
  return '₹$sign$out';
}

/// Morning / Afternoon / Evening label for the n-th place of a day.
String timeSlot(int index) {
  const slots = ['Morning', 'Afternoon', 'Evening', 'Night'];
  return index < slots.length ? slots[index] : 'Later';
}

void showSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

/// Opens turn-by-turn directions in Google Maps (app on Android, browser on Windows).
Future<void> openDirections(
    BuildContext context, double lat, double lng) async {
  final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      showSnack(context, 'Could not open directions on this device.');
    }
  } catch (_) {
    if (context.mounted) {
      showSnack(context, 'Could not open directions on this device.');
    }
  }
}

/// Asks "are you sure?" and deletes the trip. Returns true if deleted.
Future<bool> confirmDeleteTrip(BuildContext context, Trip trip) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete trip?'),
      content: Text('"${trip.name}" will be deleted permanently.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete')),
      ],
    ),
  );
  if (ok == true) {
    appState.deleteTrip(trip.id);
    if (context.mounted) showSnack(context, 'Trip deleted');
    return true;
  }
  return false;
}
