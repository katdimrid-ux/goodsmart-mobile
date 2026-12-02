import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/accra_place.dart';

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggleFavorite(String productId) {
    final updated = Set<String>.from(state);
    if (updated.contains(productId)) {
      updated.remove(productId);
    } else {
      updated.add(productId);
    }
    state = updated;
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => 'FR';

  void setLanguage(String lang) => state = lang;
}

final languageProvider =
    NotifierProvider<LanguageNotifier, String>(LanguageNotifier.new);

class DeliveryLocationState {
  final String label;
  final double pinX;
  final double pinY;

  const DeliveryLocationState({
    required this.label,
    required this.pinX,
    required this.pinY,
  });

  DeliveryLocationState copyWith({
    String? label,
    double? pinX,
    double? pinY,
  }) {
    return DeliveryLocationState(
      label: label ?? this.label,
      pinX: pinX ?? this.pinX,
      pinY: pinY ?? this.pinY,
    );
  }
}

class LocationNotifier extends Notifier<DeliveryLocationState> {
  @override
  DeliveryLocationState build() {
    final defaultPlace = accraPlaces.first;
    return DeliveryLocationState(
      label: '${defaultPlace.title}, ${defaultPlace.subtitle}',
      pinX: defaultPlace.mapX,
      pinY: defaultPlace.mapY,
    );
  }

  void setLocation(
    String label, {
    double? pinX,
    double? pinY,
  }) {
    state = state.copyWith(
      label: label,
      pinX: pinX,
      pinY: pinY,
    );
  }
}

final locationProvider =
    NotifierProvider<LocationNotifier, DeliveryLocationState>(
  LocationNotifier.new,
);

class AuthNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void signIn() => state = true;
  void signOut() => state = false;
}

final authProvider = NotifierProvider<AuthNotifier, bool>(AuthNotifier.new);
