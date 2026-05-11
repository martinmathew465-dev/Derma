import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:userr_app/editprof.dart';
import 'package:userr_app/orderhistory.dart' hide supabase;
import 'package:userr_app/payment.dart';

class MyCart extends StatefulWidget {
  const MyCart({super.key});

  @override
  State<MyCart> createState() => _MyCartState();
}

class _MyCartState extends State<MyCart> {
  static const Color bgBlack = Color(0xFF0D0D0D);
  static const Color accent = Colors.orange;

  List cartItems = [];
  bool isLoading = true;
  double grandTotal = 0;

  @override
  void initState() {
    super.initState();
    fetchCartData();
  }

  Future<void> fetchCartData() async {
    try {
      final userId = supabase.auth.currentUser!.id;

      final booking = await supabase
          .from('tbl_booking')
          .select()
          .eq('user_id', userId)
          .eq('booking_status', 0)
          .maybeSingle();

      if (booking == null) {
        setState(() {
          cartItems = [];
          isLoading = false;
        });
        return;
      }

      final response = await supabase
          .from('tbl_cart')
          .select('*, tbl_product(*)')
          .eq('booking_id', booking['booking_id']);

      setState(() {
        cartItems = List.from(response);
        _calcTotal();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _calcTotal() {
    grandTotal = cartItems.fold(0.0, (sum, item) {
      final price =
          (item['tbl_product']['product_price'] as num?)?.toDouble() ?? 0;
      final qty = item['cart_quantity'] ?? 0;
      return sum + price * qty;
    });
  }

  Future<void> updateQty(int index, int delta) async {
    final cartId = cartItems[index]['cart_id'];
    final currentQty = cartItems[index]['cart_quantity'];
    final newQty = currentQty + delta;

    if (newQty < 1) {
      deleteItem(cartId, index);
      return;
    }

    await supabase
        .from('tbl_cart')
        .update({'cart_quantity': newQty})
        .eq('cart_id', cartId);

    setState(() {
      cartItems[index]['cart_quantity'] = newQty;
      _calcTotal();
    });
  }

  Future<void> deleteItem(int cartId, int index) async {
    await supabase.from('tbl_cart').delete().eq('cart_id', cartId);

    setState(() {
      cartItems.removeAt(index);
      _calcTotal();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "My Cart",
          style: TextStyle(color: Colors.orangeAccent),
        ),
        iconTheme: const IconThemeData(color: Colors.orangeAccent),
        actions: [
          if (cartItems.isNotEmpty)
            TextButton(
              onPressed: () async {
                for (int i = cartItems.length - 1; i >= 0; i--) {
                  await deleteItem(cartItems[i]['cart_id'], i);
                }
              },
              child: const Text(
                "Clear",
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.orangeAccent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => OrderHistory()),
              );
            },
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : cartItems.isEmpty
          ? _empty()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: cartItems.length,
                    itemBuilder: (ctx, i) => _item(cartItems[i], i),
                  ),
                ),
                _checkout(),
              ],
            ),
    );
  }

  Widget _item(Map item, int index) {
    final product = item['tbl_product'];
    final price = (product['product_price'] as num?)?.toDouble() ?? 0;
    final qty = item['cart_quantity'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              product['product_photo'],
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['product_name'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "₹${price * qty}",
                  style: const TextStyle(color: Colors.orange),
                ),
              ],
            ),
          ),

          /// QTY + REMOVE
          Column(
            children: [
              Row(
                children: [
                  _btn(Icons.remove, () => updateQty(index, -1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      "$qty",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  _btn(Icons.add, () => updateQty(index, 1)),
                ],
              ),

              const SizedBox(height: 6),

              /// ✅ REMOVE BUTTON (FIXED + VISIBLE)
              GestureDetector(
                onTap: () => deleteItem(item['cart_id'], index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.redAccent),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    "Remove",
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.orange),
        ),
        child: Icon(icon, size: 16, color: Colors.orange),
      ),
    );
  }

  Widget _checkout() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.orange.withOpacity(0.3))),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${cartItems.length} items",
                style: const TextStyle(color: Colors.white54),
              ),
              Text(
                "₹${grandTotal.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentGatewayScreen(
                      id: cartItems[0]['booking_id'],
                      amt: grandTotal.toInt(),
                    ),
                  ),
                );
              },
              child: Text(
                "PAY ₹${grandTotal.toStringAsFixed(0)}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() {
    return const Center(
      child: Text("Cart is empty", style: TextStyle(color: Colors.white54)),
    );
  }
}
