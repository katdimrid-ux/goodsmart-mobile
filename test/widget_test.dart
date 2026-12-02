import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goods_mart_mobile/main.dart';
import 'package:goods_mart_mobile/models/product.dart';
import 'package:goods_mart_mobile/providers/cart_provider.dart';
import 'package:goods_mart_mobile/providers/shopping_habits_provider.dart';
import 'package:goods_mart_mobile/screens/home/home_screen.dart';

void main() {
  testWidgets('Goods Mart app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: GoodsMartApp()));
    expect(find.text('Goods '), findsOneWidget);
  });

  test('ShoppingHabitsNotifier records orders and updates checklist', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final habitsNotifier = container.read(shoppingHabitsProvider.notifier);
    final tomato = dummyProducts.firstWhere((p) => p.id == '1');
    final yam = dummyProducts.firstWhere((p) => p.id == '7');

    // Au départ, 5 éléments de la liste rapide ne sont pas cochés.
    expect(
      container
          .read(shoppingHabitsProvider)
          .missingChecklistProducts(dummyProducts)
          .length,
      5,
    );

    // L'utilisateur coche l'igname comme déjà disponible à la maison.
    habitsNotifier.toggleChecklistItem('7');
    expect(
      container
          .read(shoppingHabitsProvider)
          .missingChecklistProducts(dummyProducts)
          .any((p) => p.id == '7'),
      isFalse,
    );

    // Enregistrement d'une commande de tomates (x2) + igname (x1).
    final record = habitsNotifier.recordOrder(
      cart: {
        tomato.id: CartItem(product: tomato, quantity: 2),
        yam.id: CartItem(product: yam, quantity: 1),
      },
      lang: 'FR',
      deliveryAddress: 'Legon Campus, Jubilee Drive, Accra',
      pinX: 0.48,
      pinY: 0.36,
      deliveryFee: 10.0,
      estimatedTime: '15–25 min',
      paymentMethodKey: 'pay_cash',
    );

    final updated = container.read(shoppingHabitsProvider);
    expect(record.total, 75.0); // (15*2 + 35*1) + 10 livraison
    expect(updated.purchaseFrequency['1'], 2);
    expect(updated.purchaseFrequency['7'], 1);
    expect(updated.orderHistory.length, 1);

    final rankedHabits = updated.resolveHabitProducts(
      catalog: dummyProducts,
      favoriteIds: const {},
    );
    expect(rankedHabits.first.id, '1');
  });

  testWidgets('Home -> Floating cart bar -> 3-step checkout flow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // La barre flottante verte n'apparaît pas quand le panier est vide.
    expect(find.textContaining('Voir mon panier'), findsNothing);

    // Ajout de l'article depuis "Vos essentiels habituels" via le bouton '+'.
    final addButtons = find.byIcon(Icons.add_rounded);
    expect(addButtons, findsWidgets);
    await tester.tap(addButtons.first);
    await tester.pumpAndSettle();

    // La barre flottante verte s'affiche avec le total.
    expect(find.textContaining('Voir mon panier'), findsOneWidget);

    // Navigation vers Étape 1 : Mon Panier.
    await tester.tap(find.textContaining('Voir mon panier'));
    await tester.pumpAndSettle();
    expect(find.text('Mon Panier'), findsOneWidget);
    expect(find.textContaining('Choisir la livraison'), findsOneWidget);

    // Navigation vers Étape 2 : Livraison & Récapitulatif.
    await tester.tap(find.textContaining('Choisir la livraison'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Confirmer ma commande'), findsOneWidget);

    // Confirmation -> Étape 3 : Confirmation apaisante.
    await tester.tap(find.textContaining('Confirmer ma commande'));
    await tester.pumpAndSettle();
    expect(find.text('Merci ! Votre commande est confirmée'), findsOneWidget);
    expect(find.text('Retour au marché'), findsOneWidget);
  });
}
