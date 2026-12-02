class AccraPlace {
  final String title;
  final String subtitle;
  final double mapX;
  final double mapY;
  final double deliveryFee;
  final String estimatedTime;

  const AccraPlace({
    required this.title,
    required this.subtitle,
    required this.mapX,
    required this.mapY,
    this.deliveryFee = 10.0,
    this.estimatedTime = '20–30 min',
  });
}

const List<AccraPlace> accraPlaces = [
  AccraPlace(
    title: 'Legon Campus',
    subtitle: 'Jubilee Drive, Accra',
    mapX: 0.48,
    mapY: 0.36,
    deliveryFee: 10.0,
    estimatedTime: '15–25 min',
  ),
  AccraPlace(
    title: 'International Student Hostel (ISH)',
    subtitle: 'Legon Campus, Accra',
    mapX: 0.56,
    mapY: 0.24,
    deliveryFee: 10.0,
    estimatedTime: '15–25 min',
  ),
  AccraPlace(
    title: 'TF Hostels',
    subtitle: 'University of Ghana, Legon',
    mapX: 0.42,
    mapY: 0.28,
    deliveryFee: 10.0,
    estimatedTime: '15–25 min',
  ),
  AccraPlace(
    title: 'James Topp Nelson Yankah Hall',
    subtitle: 'Legon Campus, Accra',
    mapX: 0.36,
    mapY: 0.44,
    deliveryFee: 10.0,
    estimatedTime: '20–25 min',
  ),
  AccraPlace(
    title: 'East Legon A&C Mall',
    subtitle: 'Jungle Ave, Accra',
    mapX: 0.76,
    mapY: 0.42,
    deliveryFee: 15.0,
    estimatedTime: '25–35 min',
  ),
  AccraPlace(
    title: 'Madina Market Area',
    subtitle: 'Luciana Blvd, Madina, Accra',
    mapX: 0.64,
    mapY: 0.18,
    deliveryFee: 15.0,
    estimatedTime: '25–35 min',
  ),
  AccraPlace(
    title: 'Alajo T-Junction',
    subtitle: 'Alajo St, Accra',
    mapX: 0.30,
    mapY: 0.65,
    deliveryFee: 20.0,
    estimatedTime: '30–40 min',
  ),
  AccraPlace(
    title: 'Osu Oxford Street',
    subtitle: 'Osu, Accra',
    mapX: 0.66,
    mapY: 0.80,
    deliveryFee: 20.0,
    estimatedTime: '35–45 min',
  ),
];

/// Retourne les informations de frais et délai de livraison pour un libellé d'adresse donné.
AccraPlace resolveAccraPlaceForLabel(String label) {
  final lower = label.toLowerCase();
  for (final place in accraPlaces) {
    if (lower.contains(place.title.toLowerCase()) ||
        lower.contains(place.subtitle.toLowerCase())) {
      return place;
    }
  }
  if (lower.contains('legon')) {
    return accraPlaces.first;
  }
  if (lower.contains('madina') || lower.contains('east legon')) {
    return accraPlaces[4];
  }
  return const AccraPlace(
    title: 'Accra Delivery',
    subtitle: 'Accra',
    mapX: 0.5,
    mapY: 0.5,
    deliveryFee: 15.0,
    estimatedTime: '25–35 min',
  );
}
