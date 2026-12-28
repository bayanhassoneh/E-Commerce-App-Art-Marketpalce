import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:art_marketplace/widgets/BottomNavigationBar.dart';
import 'package:art_marketplace/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:art_marketplace/widgets/cart_card.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().fetchCartItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: Border(bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
        title: Text(
          'cart',
          style: TextStyle(color: CupertinoColors.inactiveGray, fontSize: 20),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            //بتععطي المساحه المتبقيه
            child: cartProvider.cartItems.isEmpty
                ? const Center(
                    child: Text(
                      'cart is empty.',
                      style: TextStyle(
                        fontSize: 18,
                        color: Color.fromARGB(173, 87, 87, 87),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,

                    //بخلي ال listview تاخد طول محتواها مش اكبر مساحه ممكنه
                    //  physics: NeverScrollableScrollPhysics(),
                    //بتمنع لسكرول لمنع التضارب
                    itemCount: cartProvider.cartItems.length,
                    itemBuilder: (context, index) {
                      return CartCard(post: cartProvider.cartItems[index]);
                    },
                  ),
          ),

          // TextButton(
          //  onPressed: ,

          // child: Text('checkout')),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  offset: Offset(0, -4),
                  blurRadius: 16,
                ),
              ],
            ),
            // color: Colors.white,
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        'Total price:\$${cartProvider.totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Spacer(),
                      Text(
                        cartProvider.totalPrice.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        // horizontal: 50,
                        vertical: 10,
                      ),
                      backgroundColor: Color.fromARGB(234, 88, 46, 241),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: Text(
                      'Checkout',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                    onPressed: () {
                      print('Button Pressed!');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MainBottomNavigationBar(currentIndex: 1),
    );
  }
}
