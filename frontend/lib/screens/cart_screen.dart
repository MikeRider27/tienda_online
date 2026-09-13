import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api_service.dart';
import '../cart_provider.dart';
import '../models.dart';
import '../responsive.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import 'orders_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isPlacingOrder = false;

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) return;

    setState(() => _isPlacingOrder = true);
    try {
      await context.read<ApiService>().createOrder(cart.items);
      cart.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Pedido realizado con éxito!')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OrdersScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al crear el pedido: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final wide = isWide(context);

    final list = ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: cart.items.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _CartTile(item: cart.items[index]),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => context.read<CartProvider>().clear(),
              child: const Text('Vaciar'),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: cart.items.isEmpty
          ? const EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Tu carrito está vacío',
              subtitle: 'Añade productos desde el catálogo',
            )
          : wide
              ? ResponsiveCenter(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: list),
                      const SizedBox(width: AppSpacing.lg),
                      SizedBox(
                        width: 320,
                        child: _CartSummary(
                          cart: cart,
                          isPlacingOrder: _isPlacingOrder,
                          onCheckout: _placeOrder,
                          boxed: true,
                        ),
                      ),
                    ],
                  ),
                )
              : list,
      bottomNavigationBar: (cart.items.isEmpty || wide)
          ? null
          : SafeArea(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: _CartSummary(
                  cart: cart,
                  isPlacingOrder: _isPlacingOrder,
                  onCheckout: _placeOrder,
                  boxed: false,
                ),
              ),
            ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  final CartProvider cart;
  final bool isPlacingOrder;
  final VoidCallback onCheckout;
  final bool boxed;

  const _CartSummary({
    required this.cart,
    required this.isPlacingOrder,
    required this.onCheckout,
    required this.boxed,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (boxed) ...[
          const Text('Resumen del pedido', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Subtotal', style: TextStyle(color: AppColors.textSecondary)),
            Text('\$${cart.total.toStringAsFixed(2)}'),
          ],
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Envío', style: TextStyle(color: AppColors.textSecondary)),
            Text('Gratis'),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Divider(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text('\$${cart.total.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: isPlacingOrder ? null : onCheckout,
          child: isPlacingOrder
              ? const SizedBox(
                  height: 20, width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Confirmar pedido'),
        ),
      ],
    );

    if (!boxed) {
      return Padding(padding: const EdgeInsets.all(AppSpacing.md), child: content);
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: content,
    );
  }
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox(
              width: 56,
              height: 56,
              child: item.product.imageUrl != null
                  ? Image.network(item.product.imageUrl!, fit: BoxFit.cover)
                  : Container(color: const Color(0xFFF4F4F5), child: const Icon(Icons.image_outlined)),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text('\$${item.product.price.toStringAsFixed(2)} c/u',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          _QuantityStepper(item: item),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final CartItem item;
  const _QuantityStepper({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            onTap: () => context.read<CartProvider>().decreaseQuantity(item.product.id),
          ),
          SizedBox(
            width: 24,
            child: Text('${item.quantity}', textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
          _StepperButton(
            icon: Icons.add,
            onTap: () => context.read<CartProvider>().addProduct(item.product),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 14),
      ),
    );
  }
}
