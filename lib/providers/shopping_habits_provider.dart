import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/accra_place.dart';
import '../models/product.dart';
import 'cart_provider.dart';

/// Élément de la liste de courses rapide.
/// Si [alreadyAtHome] est vrai, l'utilisateur a déjà ce produit chez lui.
class QuickChecklistItem {
  final String productId;
  final bool alreadyAtHome;

  const QuickChecklistItem({
    required this.productId,
    this.alreadyAtHome = false,
  });

  QuickChecklistItem copyWith({
    String? productId,
    bool? alreadyAtHome,
  }) {
    return QuickChecklistItem(
      productId: productId ?? this.productId,
      alreadyAtHome: alreadyAtHome ?? this.alreadyAtHome,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'alreadyAtHome': alreadyAtHome,
      };

  factory QuickChecklistItem.fromJson(Map<String, dynamic> json) {
    return QuickChecklistItem(
      productId: json['productId'] as String? ?? '',
      alreadyAtHome: json['alreadyAtHome'] as bool? ?? false,
    );
  }
}

/// Ligne d'article mémorisée dans l'historique des commandes.
class OrderLineItem {
  final String productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  const OrderLineItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    return OrderLineItem(
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Commande enregistrée dans l'historique local de la session.
class OrderRecord {
  final String id;
  final DateTime createdAt;
  final String deliveryAddress;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String paymentMethodKey;
  final String deliveryNote;
  final List<OrderLineItem> items;

  const OrderRecord({
    required this.id,
    required this.createdAt,
    required this.deliveryAddress,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethodKey,
    this.deliveryNote = '',
    required this.items,
  });

  int get totalItemsCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'deliveryAddress': deliveryAddress,
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': total,
        'paymentMethodKey': paymentMethodKey,
        'deliveryNote': deliveryNote,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? []);
    return OrderRecord(
      id: json['id'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      deliveryAddress: json['deliveryAddress'] as String? ?? '',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 10.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethodKey: json['paymentMethodKey'] as String? ?? 'pay_cash',
      deliveryNote: json['deliveryNote'] as String? ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderLineItem.fromJson)
          .toList(),
    );
  }
}

/// Préférence de dernière zone / adresse de livraison sur Legon & Accra.
class DeliveryZonePreference {
  final String label;
  final double pinX;
  final double pinY;
  final double deliveryFee;
  final String estimatedTime;

  const DeliveryZonePreference({
    required this.label,
    required this.pinX,
    required this.pinY,
    required this.deliveryFee,
    required this.estimatedTime,
  });

  DeliveryZonePreference copyWith({
    String? label,
    double? pinX,
    double? pinY,
    double? deliveryFee,
    String? estimatedTime,
  }) {
    return DeliveryZonePreference(
      label: label ?? this.label,
      pinX: pinX ?? this.pinX,
      pinY: pinY ?? this.pinY,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      estimatedTime: estimatedTime ?? this.estimatedTime,
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'pinX': pinX,
        'pinY': pinY,
        'deliveryFee': deliveryFee,
        'estimatedTime': estimatedTime,
      };

  factory DeliveryZonePreference.fromJson(Map<String, dynamic> json) {
    return DeliveryZonePreference(
      label: json['label'] as String? ?? 'Legon Campus, Jubilee Drive, Accra',
      pinX: (json['pinX'] as num?)?.toDouble() ?? 0.48,
      pinY: (json['pinY'] as num?)?.toDouble() ?? 0.36,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 10.0,
      estimatedTime: json['estimatedTime'] as String? ?? '15–25 min',
    );
  }
}

/// État complet des habitudes d'achat auto-évolutives.
class ShoppingHabitsState {
  final Map<String, int> purchaseFrequency;
  final List<OrderRecord> orderHistory;
  final List<QuickChecklistItem> quickChecklist;
  final DeliveryZonePreference lastDeliveryZone;

  const ShoppingHabitsState({
    required this.purchaseFrequency,
    required this.orderHistory,
    required this.quickChecklist,
    required this.lastDeliveryZone,
  });

  bool get hasPersonalHistory => purchaseFrequency.isNotEmpty;

  ShoppingHabitsState copyWith({
    Map<String, int>? purchaseFrequency,
    List<OrderRecord>? orderHistory,
    List<QuickChecklistItem>? quickChecklist,
    DeliveryZonePreference? lastDeliveryZone,
  }) {
    return ShoppingHabitsState(
      purchaseFrequency: purchaseFrequency ?? this.purchaseFrequency,
      orderHistory: orderHistory ?? this.orderHistory,
      quickChecklist: quickChecklist ?? this.quickChecklist,
      lastDeliveryZone: lastDeliveryZone ?? this.lastDeliveryZone,
    );
  }

  /// Retourne les produits recommandés pour "Vos essentiels habituels".
  /// Priorise les articles les plus commandés puis les favoris,
  /// ou propose les indispensables du quotidien si l'historique est vide.
  List<Product> resolveHabitProducts({
    required List<Product> catalog,
    required Set<String> favoriteIds,
    int limit = 6,
  }) {
    const starterIds = ['1', '3', '4', '7', '8', '5'];
    final hasAnySignal =
        purchaseFrequency.isNotEmpty || favoriteIds.isNotEmpty;

    if (!hasAnySignal) {
      return starterIds
          .map((id) => catalog.where((p) => p.id == id).firstOrNull)
          .whereType<Product>()
          .take(limit)
          .toList();
    }

    final scored = catalog.map((product) {
      final freq = purchaseFrequency[product.id] ?? 0;
      final favBonus = favoriteIds.contains(product.id) ? 3 : 0;
      final score = (freq * 10) + favBonus;
      return (product: product, score: score);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));

    final personalized =
        scored.where((entry) => entry.score > 0).map((e) => e.product).toList();

    if (personalized.length >= 4) {
      return personalized.take(limit).toList();
    }

    // Complète avec les indispensables de départ pour garder une rangée utile.
    final seen = personalized.map((p) => p.id).toSet();
    for (final starterId in starterIds) {
      if (personalized.length >= limit) break;
      if (seen.contains(starterId)) continue;
      final match = catalog.where((p) => p.id == starterId).firstOrNull;
      if (match != null) {
        personalized.add(match);
        seen.add(match.id);
      }
    }
    return personalized;
  }

  /// Produits de la checklist qui ne sont pas encore cochés comme "à la maison".
  List<Product> missingChecklistProducts(List<Product> catalog) {
    final neededIds = quickChecklist
        .where((item) => !item.alreadyAtHome)
        .map((item) => item.productId)
        .toSet();
    return catalog.where((p) => neededIds.contains(p.id)).toList();
  }

  String toJsonString() => jsonEncode({
        'purchaseFrequency': purchaseFrequency,
        'orderHistory': orderHistory.map((o) => o.toJson()).toList(),
        'quickChecklist': quickChecklist.map((c) => c.toJson()).toList(),
        'lastDeliveryZone': lastDeliveryZone.toJson(),
      });

  factory ShoppingHabitsState.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final freqRaw = map['purchaseFrequency'] as Map<String, dynamic>? ?? {};
    final freq = freqRaw.map(
      (k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0),
    );
    final orders = (map['orderHistory'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(OrderRecord.fromJson)
        .toList();
    final checklist = (map['quickChecklist'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(QuickChecklistItem.fromJson)
        .toList();
    final zoneMap = map['lastDeliveryZone'] as Map<String, dynamic>?;
    final defaultPlace = accraPlaces.first;

    return ShoppingHabitsState(
      purchaseFrequency: freq,
      orderHistory: orders,
      quickChecklist: checklist,
      lastDeliveryZone: zoneMap != null
          ? DeliveryZonePreference.fromJson(zoneMap)
          : DeliveryZonePreference(
              label: '${defaultPlace.title}, ${defaultPlace.subtitle}',
              pinX: defaultPlace.mapX,
              pinY: defaultPlace.mapY,
              deliveryFee: defaultPlace.deliveryFee,
              estimatedTime: defaultPlace.estimatedTime,
            ),
    );
  }
}

/// Interface abstraite prête à recevoir `SharedPreferences` dès son ajout au pubspec.
abstract class HabitsPersistenceAdapter {
  Future<String?> readRaw();
  Future<void> writeRaw(String payload);
}

/// Persistance en mémoire de session (utilisée tant que `shared_preferences` n'est pas installé).
class SessionMemoryHabitsAdapter implements HabitsPersistenceAdapter {
  String? _cached;

  @override
  Future<String?> readRaw() async => _cached;

  @override
  Future<void> writeRaw(String payload) async {
    _cached = payload;
  }
}

class ShoppingHabitsNotifier extends Notifier<ShoppingHabitsState> {
  final HabitsPersistenceAdapter _storage = SessionMemoryHabitsAdapter();

  static const List<String> _defaultChecklistProductIds = [
    '1', // Tomates fraîches
    '3', // Riz Parfumé Jasmin
    '4', // Huile de palme Zomi
    '7', // Igname Pona
    '8', // Œufs frais de ferme
  ];

  @override
  ShoppingHabitsState build() {
    final defaultPlace = accraPlaces.first;
    return ShoppingHabitsState(
      purchaseFrequency: const {},
      orderHistory: const [],
      quickChecklist: _defaultChecklistProductIds
          .map((id) => QuickChecklistItem(productId: id, alreadyAtHome: false))
          .toList(),
      lastDeliveryZone: DeliveryZonePreference(
        label: '${defaultPlace.title}, ${defaultPlace.subtitle}',
        pinX: defaultPlace.mapX,
        pinY: defaultPlace.mapY,
        deliveryFee: defaultPlace.deliveryFee,
        estimatedTime: defaultPlace.estimatedTime,
      ),
    );
  }

  void _persist() {
    _storage.writeRaw(state.toJsonString());
  }

  /// Met à jour la dernière zone / adresse de livraison mémorisée.
  void setLastDeliveryZone({
    required String label,
    required double pinX,
    required double pinY,
  }) {
    final matched = resolveAccraPlaceForLabel(label);
    state = state.copyWith(
      lastDeliveryZone: DeliveryZonePreference(
        label: label,
        pinX: pinX,
        pinY: pinY,
        deliveryFee: matched.deliveryFee,
        estimatedTime: matched.estimatedTime,
      ),
    );
    _persist();
  }

  /// Coche ou décoche un article dans la liste de courses rapide ("Déjà à la maison").
  void toggleChecklistItem(String productId) {
    final updated = state.quickChecklist.map((item) {
      if (item.productId == productId) {
        return item.copyWith(alreadyAtHome: !item.alreadyAtHome);
      }
      return item;
    }).toList();

    state = state.copyWith(quickChecklist: updated);
    _persist();
  }

  /// Ajoute un produit à la liste de courses rapide s'il n'y figure pas déjà.
  void ensureInChecklist(String productId) {
    if (state.quickChecklist.any((item) => item.productId == productId)) {
      return;
    }
    state = state.copyWith(
      quickChecklist: [
        ...state.quickChecklist,
        QuickChecklistItem(productId: productId, alreadyAtHome: false),
      ],
    );
    _persist();
  }

  /// Enregistre une commande confirmée :
  /// - incrémente les fréquences d'achat des articles commandés
  /// - ajoute la commande à l'historique
  /// - mémorise l'adresse de livraison
  /// - met à jour la liste de courses rapide pour les prochains achats
  OrderRecord recordOrder({
    required CartState cart,
    required String lang,
    required String deliveryAddress,
    required double pinX,
    required double pinY,
    required double deliveryFee,
    required String estimatedTime,
    required String paymentMethodKey,
    String deliveryNote = '',
  }) {
    final updatedFreq = Map<String, int>.from(state.purchaseFrequency);
    final updatedChecklist = List<QuickChecklistItem>.from(state.quickChecklist);
    final lineItems = <OrderLineItem>[];
    double subtotal = 0.0;

    for (final entry in cart.values) {
      final product = entry.product;
      updatedFreq[product.id] = (updatedFreq[product.id] ?? 0) + entry.quantity;
      subtotal += product.price * entry.quantity;

      lineItems.add(
        OrderLineItem(
          productId: product.id,
          productName: product.getName(lang),
          quantity: entry.quantity,
          unitPrice: product.price,
        ),
      );

      final existingIdx = updatedChecklist.indexWhere(
        (item) => item.productId == product.id,
      );
      if (existingIdx >= 0) {
        // L'article vient d'être commandé : on le marque comme approvisionné pour l'instant.
        updatedChecklist[existingIdx] = updatedChecklist[existingIdx].copyWith(
          alreadyAtHome: true,
        );
      } else {
        updatedChecklist.add(
          QuickChecklistItem(productId: product.id, alreadyAtHome: true),
        );
      }
    }

    final now = DateTime.now();
    final record = OrderRecord(
      id: 'GM-${now.millisecondsSinceEpoch.toString().substring(7)}',
      createdAt: now,
      deliveryAddress: deliveryAddress,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: subtotal + deliveryFee,
      paymentMethodKey: paymentMethodKey,
      deliveryNote: deliveryNote,
      items: lineItems,
    );

    state = state.copyWith(
      purchaseFrequency: updatedFreq,
      orderHistory: [record, ...state.orderHistory],
      quickChecklist: updatedChecklist,
      lastDeliveryZone: DeliveryZonePreference(
        label: deliveryAddress,
        pinX: pinX,
        pinY: pinY,
        deliveryFee: deliveryFee,
        estimatedTime: estimatedTime,
      ),
    );
    _persist();
    return record;
  }

  /// Réinitialise toute la liste rapide à "À acheter" pour une nouvelle semaine de courses.
  void resetChecklistToBuy() {
    state = state.copyWith(
      quickChecklist: state.quickChecklist
          .map((item) => item.copyWith(alreadyAtHome: false))
          .toList(),
    );
    _persist();
  }
}

final shoppingHabitsProvider =
    NotifierProvider<ShoppingHabitsNotifier, ShoppingHabitsState>(
  ShoppingHabitsNotifier.new,
);
