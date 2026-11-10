import '../models/destination.dart';

// ---------------------------------------------------------------------------
// Built-in destination data (works offline, no API needed).
// Photos load from the internet. If a photo link ever stops working, the app
// shows a blue placeholder instead. You can replace any imageUrl below.
// ---------------------------------------------------------------------------

const String _imgVizag =
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=70';
const String _imgGoa =
    'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=800&q=70';
const String _imgKerala =
    'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=800&q=70';
const String _imgHimachal =
    'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=800&q=70';
const String _imgJaipur =
    'https://images.unsplash.com/photo-1477587458883-47145ed94245?w=800&q=70';
const String _imgAgra =
    'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=800&q=70';
const String _imgMumbai =
    'https://images.unsplash.com/photo-1570168007204-dfb528c6958f?w=800&q=70';
const String _imgAraku =
    'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800&q=70';

Place _p(String dest, String key, String name, String category, double lat,
    double lng, String desc, String img) {
  return Place(
    id: '${dest}_$key',
    destinationId: dest,
    name: name,
    category: category,
    lat: lat,
    lng: lng,
    description: desc,
    imageUrl: img,
  );
}

final List<Destination> kDestinations = [
  Destination(
    id: 'vizag',
    name: 'Visakhapatnam',
    state: 'Andhra Pradesh',
    tagline: 'Coastal Beauty',
    keywords: 'vizag vishakhapatnam',
    description:
        'The City of Destiny on the Bay of Bengal. Golden beaches, green hills, '
        'museums and some of the best sea-facing views in South India.',
    lat: 17.6868,
    lng: 83.2185,
    imageUrl: _imgVizag,
    places: [
      _p('vizag', 'rk', 'RK Beach', 'Beach', 17.7144, 83.3234,
          'The most popular city beach with a long, lively promenade.', _imgVizag),
      _p('vizag', 'kailasagiri', 'Kailasagiri', 'Hill Park', 17.7479, 83.3426,
          'A hilltop park with a giant Shiva-Parvati statue and sea views.', _imgVizag),
      _p('vizag', 'kursura', 'INS Kursura Submarine Museum', 'Museum', 17.7140,
          83.3270, 'Walk inside a real retired Indian Navy submarine.', _imgVizag),
      _p('vizag', 'rushikonda', 'Rushikonda Beach', 'Beach', 17.7825, 83.3849,
          'A clean, quiet beach known for water sports.', _imgVizag),
    ],
  ),
  Destination(
    id: 'goa',
    name: 'Goa',
    state: 'Goa',
    tagline: 'Beach Paradise',
    description:
        'India\'s party and beach capital. Sunny beaches, Portuguese churches, '
        'seafood shacks and a relaxed holiday mood.',
    lat: 15.2993,
    lng: 74.1240,
    imageUrl: _imgGoa,
    places: [
      _p('goa', 'baga', 'Baga Beach', 'Beach', 15.5553, 73.7517,
          'Famous for water sports, beach shacks and nightlife.', _imgGoa),
      _p('goa', 'basilica', 'Basilica of Bom Jesus', 'Heritage', 15.5009,
          73.9116, 'A UNESCO World Heritage church built in 1605.', _imgGoa),
      _p('goa', 'aguada', 'Fort Aguada', 'Fort', 15.4925, 73.7736,
          '17th-century Portuguese fort with a lighthouse and sea views.', _imgGoa),
      _p('goa', 'anjuna', 'Anjuna Beach', 'Beach', 15.5736, 73.7413,
          'Rocky beach famous for its flea market and sunsets.', _imgGoa),
    ],
  ),
  Destination(
    id: 'kerala',
    name: 'Kerala',
    state: 'Kerala',
    tagline: "God's Own Country",
    keywords: 'kochi cochin alleppey munnar',
    description:
        'Calm backwaters, tea hills, spice gardens and palm-lined beaches. '
        'A slow, green and refreshing holiday.',
    lat: 9.9312,
    lng: 76.2673,
    imageUrl: _imgKerala,
    places: [
      _p('kerala', 'fortkochi', 'Fort Kochi', 'Heritage', 9.9658, 76.2427,
          'Old Portuguese, Dutch and British streets with Chinese fishing nets.', _imgKerala),
      _p('kerala', 'alleppey', 'Alleppey Backwaters', 'Nature', 9.4981, 76.3388,
          'Stay or cruise on a traditional houseboat through quiet canals.', _imgKerala),
      _p('kerala', 'munnar', 'Munnar Tea Gardens', 'Hill Station', 10.0889,
          77.0595, 'Rolling green tea estates and cool misty weather.', _imgKerala),
      _p('kerala', 'kovalam', 'Kovalam Beach', 'Beach', 8.4004, 76.9787,
          'A crescent-shaped beach with a lighthouse.', _imgKerala),
    ],
  ),
  Destination(
    id: 'himachal',
    name: 'Himachal',
    state: 'Himachal Pradesh',
    tagline: 'Mountain Escape',
    keywords: 'manali shimla snow',
    description:
        'Snow peaks, pine forests and adventure sports around Manali. '
        'Perfect for a cool mountain break.',
    lat: 32.2396,
    lng: 77.1887,
    imageUrl: _imgHimachal,
    places: [
      _p('himachal', 'solang', 'Solang Valley', 'Adventure', 32.3160, 77.1580,
          'Paragliding, zorbing and skiing in a wide green valley.', _imgHimachal),
      _p('himachal', 'hadimba', 'Hadimba Temple', 'Temple', 32.2480, 77.1800,
          'An ancient wooden temple inside a deodar forest.', _imgHimachal),
      _p('himachal', 'rohtang', 'Rohtang Pass', 'Mountain Pass', 32.3716,
          77.2466, 'High mountain pass with snow most of the year.', _imgHimachal),
    ],
  ),
  Destination(
    id: 'jaipur',
    name: 'Jaipur',
    state: 'Rajasthan',
    tagline: 'The Pink City',
    description:
        'Royal palaces, hill forts and colourful bazaars. '
        'The heart of Rajasthani culture.',
    lat: 26.9124,
    lng: 75.7873,
    imageUrl: _imgJaipur,
    places: [
      _p('jaipur', 'hawamahal', 'Hawa Mahal', 'Palace', 26.9239, 75.8267,
          'The Palace of Winds with 953 small windows.', _imgJaipur),
      _p('jaipur', 'amber', 'Amber Fort', 'Fort', 26.9855, 75.8513,
          'A hilltop fort of sandstone and marble.', _imgJaipur),
      _p('jaipur', 'citypalace', 'City Palace', 'Palace', 26.9258, 75.8237,
          'Royal residence with museums and courtyards.', _imgJaipur),
    ],
  ),
  Destination(
    id: 'agra',
    name: 'Agra',
    state: 'Uttar Pradesh',
    tagline: 'Home of the Taj Mahal',
    description:
        'The city of the Taj Mahal and Mughal history. A must-see for every traveller in India.',
    lat: 27.1767,
    lng: 78.0081,
    imageUrl: _imgAgra,
    places: [
      _p('agra', 'taj', 'Taj Mahal', 'Monument', 27.1751, 78.0421,
          'The white marble symbol of love, built by Shah Jahan.', _imgAgra),
      _p('agra', 'fort', 'Agra Fort', 'Fort', 27.1795, 78.0211,
          'A huge red sandstone Mughal fort.', _imgAgra),
    ],
  ),
  Destination(
    id: 'mumbai',
    name: 'Mumbai',
    state: 'Maharashtra',
    tagline: 'City of Dreams',
    description:
        'Fast, exciting and full of life. Sea-facing promenades, street food and Bollywood.',
    lat: 19.0760,
    lng: 72.8777,
    imageUrl: _imgMumbai,
    places: [
      _p('mumbai', 'gateway', 'Gateway of India', 'Monument', 18.9220, 72.8347,
          'Famous arch monument facing the Arabian Sea.', _imgMumbai),
      _p('mumbai', 'marine', 'Marine Drive', 'Promenade', 18.9440, 72.8230,
          'The "Queen\'s Necklace" - a curved seaside road, lovely at night.', _imgMumbai),
    ],
  ),
  Destination(
    id: 'araku',
    name: 'Araku Valley',
    state: 'Andhra Pradesh',
    tagline: 'Hills & Coffee',
    description:
        'A cool green hill valley with coffee plantations, waterfalls and tribal culture.',
    lat: 18.3273,
    lng: 82.8775,
    imageUrl: _imgAraku,
    places: [
      _p('araku', 'borra', 'Borra Caves', 'Caves', 18.2813, 83.0378,
          'Large limestone caves with amazing rock formations.', _imgAraku),
      _p('araku', 'museum', 'Tribal Museum', 'Museum', 18.3307, 82.8766,
          'Shows the life and crafts of local tribes.', _imgAraku),
    ],
  ),
];

/// Every tourist place from every destination in one list.
List<Place> get allPlaces => [for (final d in kDestinations) ...d.places];

Destination? destinationById(String id) {
  for (final d in kDestinations) {
    if (d.id == id) return d;
  }
  return null;
}

Place? placeById(String id) {
  for (final d in kDestinations) {
    for (final p in d.places) {
      if (p.id == id) return p;
    }
  }
  return null;
}
