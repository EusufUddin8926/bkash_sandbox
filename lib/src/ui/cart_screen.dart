import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import 'bkash_payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: Cart().itemsNotifier,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final product = items[index];
                    return ListTile(
                      leading: Image.network(
                        product.imageUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                      title: Text(product.name),
                      subtitle: Text('৳${product.price.toStringAsFixed(2)}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () {
                          Cart().removeProduct(product);
                        },
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.2),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: const Offset(0, -3),
                      ),
                    ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '৳${Cart().totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          // Use a shorter string to fit in the database column (avoiding ORA-12899)
                          final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
                          final invoiceRef = 'INV-${timestamp.substring(timestamp.length - 6)}';
                          
                          final isSuccess = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BkashPaymentScreen(
                                amount: Cart().totalPrice.toStringAsFixed(2),
                                reference: invoiceRef,
                              ),
                            ),
                          );

                          if (isSuccess == true) {
                            if (!context.mounted) return;
                            Cart().clear();
                            Navigator.pop(context); // return to product list
                          }
                        },
                        child: const Text(
                          'Checkout with bKash',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ],
          );
        },
      ),
    );
  }
}
