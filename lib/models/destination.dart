/// A tourist spot inside a destination (e.g. "RK Beach" inside Visakhapatnam).
class Place {
  final String id;
  final String destinationId;
  final String name;
  final String category;
  final String description;
  final double lat;
  final double lng;
  final String imageUrl;

  const Place({
    required this.id,
    required this.destinationId,
    required this.name,
    required this.category,
    required this.description,
    required this.lat,
    required this.lng,
    required this.imageUrl,
  });

  bool matches(String query) {
    final q = query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }
}

/// A city / region such as Goa or Kerala.
class Destination {
  final String id;
  final String name;
  final String state;
  final String tagline;
  final String description;
  final String keywords;
  final double lat;
  final double lng;
  final String imageUrl;
  final List<Place> places;

  const Destination({
    required this.id,
    required this.name,
    required this.state,
    required this.tagline,
    required this.description,
    required this.lat,
    required this.lng,
    required this.imageUrl,
    required this.places,
    this.keywords = '',
  });

  bool matches(String query) {
    final q = query.toLowerCase();
    return name.toLowerCase().contains(q) ||
        state.toLowerCase().contains(q) ||
        tagline.toLowerCase().contains(q) ||
        keywords.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }
}
