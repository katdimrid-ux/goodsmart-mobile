import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_translations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/accra_place.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/shopping_habits_provider.dart';
import '../../widgets/checkout_step_indicator.dart';
import '../location/location_picker_screen.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final TextEditingController _noteController = TextEditingController();
  String _selectedPaymentKey = 'pay_cash';
  OrderRecord? _confirmedOrder;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _confirmOrder() {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    final lang = ref.read(languageProvider);
    final location = ref.read(locationProvider);
    final placeInfo = resolveAccraPlaceForLabel(location.label);

    final record = ref.read(shoppingHabitsProvider.notifier).recordOrder(
          cart: cart,
          lang: lang,
          deliveryAddress: location.label,
          pinX: location.pinX,
          pinY: location.pinY,
          deliveryFee: placeInfo.deliveryFee,
          estimatedTime: placeInfo.estimatedTime,
          paymentMethodKey: _selectedPaymentKey,
          deliveryNote: _noteController.text.trim(),
        );

    ref.read(cartProvider.notifier).clearCart();

    setState(() {
      _confirmedOrder = record;
    });
  }

  void _returnToMarket() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final confirmedOrder = _confirmedOrder;

    if (confirmedOrder != null) {
      return _buildConfirmationView(lang, confirmedOrder);
    }

    final cart = ref.watch(cartProvider);
    final cartItems = cart.values.toList();
    final location = ref.watch(locationProvider);
    final placeInfo = resolveAccraPlaceForLabel(location.label);

    final subtotal = cartItems.fold<double>(
      0.0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
    final deliveryFee = cartItems.isEmpty ? 0.0 : placeInfo.deliveryFee;
    final total = subtotal + deliveryFee;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.marineBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppTranslations.t(lang, 'step_delivery'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.marineBlue,
          ),
        ),
      ),
      body: Column(
        children: [
          CheckoutStepIndicator(currentStep: 2, lang: lang),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppTranslations.t(lang, 'step_2_banner'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Lieu de livraison Legon/Accra
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.islandGreen
                                    .withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.islandGreen,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppTranslations.t(lang, 'deliver_to'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    location.label,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.marineBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const DeliveryAddressScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                AppTranslations.t(lang, 'modify_btn'),
                                style: const TextStyle(
                                  color: AppColors.islandGreen,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${AppTranslations.t(lang, 'estimated_arrival')} : ${placeInfo.estimatedTime}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.marineBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          AppTranslations.t(lang, 'delivery_note_label'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.marineBlue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _noteController,
                          maxLines: 2,
                          minLines: 1,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.marineBlue,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                AppTranslations.t(lang, 'delivery_note_hint'),
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 2. Mode de paiement simple et rassurant
                  Text(
                    AppTranslations.t(lang, 'payment_method'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.marineBlue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _PaymentOptionTile(
                    title: AppTranslations.t(lang, 'pay_cash'),
                    subtitle: AppTranslations.t(lang, 'pay_cash_desc'),
                    icon: Icons.payments_rounded,
                    isSelected: _selectedPaymentKey == 'pay_cash',
                    onTap: () =>
                        setState(() => _selectedPaymentKey = 'pay_cash'),
                  ),
                  const SizedBox(height: 10),
                  _PaymentOptionTile(
                    title: AppTranslations.t(lang, 'pay_momo'),
                    subtitle: AppTranslations.t(lang, 'pay_momo_desc'),
                    icon: Icons.phone_android_rounded,
                    isSelected: _selectedPaymentKey == 'pay_momo',
                    onTap: () =>
                        setState(() => _selectedPaymentKey = 'pay_momo'),
                  ),

                  const SizedBox(height: 18),

                  // 3. Récapitulatif transparent en GHS
                  Text(
                    AppTranslations.t(lang, 'order_summary'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.marineBlue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        ...cartItems.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity}× ${item.product.getName(lang)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.marineBlue,
                                    ),
                                  ),
                                ),
                                Text(
                                  'GHS ${(item.product.price * item.quantity).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.marineBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 22),
                        _SummaryPriceRow(
                          label: AppTranslations.t(lang, 'subtotal'),
                          amount: 'GHS ${subtotal.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 8),
                        _SummaryPriceRow(
                          label:
                              '${AppTranslations.t(lang, 'delivery_fee')} (${placeInfo.title})',
                          amount: 'GHS ${deliveryFee.toStringAsFixed(2)}',
                        ),
                        const Divider(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppTranslations.t(lang, 'total'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.marineBlue,
                              ),
                            ),
                            Text(
                              'GHS ${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.islandGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bouton large de confirmation (>= 54px)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.marineBlue.withValues(alpha: 0.05),
                    blurRadius: 14,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.islandGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: cartItems.isEmpty ? null : _confirmOrder,
                  child: Text(
                    '${AppTranslations.t(lang, 'checkout')} • GHS ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationView(String lang, OrderRecord order) {
    final placeInfo = resolveAccraPlaceForLabel(order.deliveryAddress);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _returnToMarket();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              CheckoutStepIndicator(currentStep: 3, lang: lang),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppTranslations.t(lang, 'step_3_banner'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.islandGreen,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          color: AppColors.islandGreen.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.islandGreen,
                          size: 68,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppTranslations.t(lang, 'order_confirmed_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.marineBlue,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppTranslations.t(lang, 'order_confirmed_subtitle'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          children: [
                            _SummaryPriceRow(
                              label: AppTranslations.t(lang, 'order_number'),
                              amount: order.id,
                            ),
                            const SizedBox(height: 10),
                            _SummaryPriceRow(
                              label: AppTranslations.t(lang, 'deliver_to'),
                              amount: order.deliveryAddress,
                            ),
                            const SizedBox(height: 10),
                            _SummaryPriceRow(
                              label:
                                  AppTranslations.t(lang, 'estimated_arrival'),
                              amount: placeInfo.estimatedTime,
                            ),
                            const SizedBox(height: 10),
                            _SummaryPriceRow(
                              label: AppTranslations.t(lang, 'payment_method'),
                              amount: AppTranslations.t(
                                lang,
                                order.paymentMethodKey,
                              ),
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppTranslations.t(lang, 'total'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.marineBlue,
                                  ),
                                ),
                                Text(
                                  'GHS ${order.total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.islandGreen,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.marineBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _returnToMarket,
                    child: Text(
                      AppTranslations.t(lang, 'back_to_market'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.islandGreen.withValues(alpha: 0.12)
          : AppColors.background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.islandGreen : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : AppColors.marineBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.marineBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isSelected
                    ? AppColors.islandGreen
                    : AppColors.textSecondary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryPriceRow extends StatelessWidget {
  final String label;
  final String amount;

  const _SummaryPriceRow({
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            amount,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.marineBlue,
            ),
          ),
        ),
      ],
    );
  }
}
