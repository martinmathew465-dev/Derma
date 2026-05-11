import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class OrderHistory extends StatefulWidget {
  const OrderHistory({super.key});

  @override
  State<OrderHistory> createState() => _OrderHistoryState();
}

class _OrderHistoryState extends State<OrderHistory> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _orders = [];

  final Color primary = const Color(0xFFFF6A00);
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);

  @override
  void initState() {
    super.initState();
    _fetchOrderHistory();
  }

  Future<void> _fetchOrderHistory() async {
    try {
      debugPrint('🟡 Fetching Order History...');
      final user = supabase.auth.currentUser;
      if (user == null) {
        debugPrint('🔴 No user logged in');
        return;
      }

      // Fetch bookings where status != 0 (status 0 is active cart)
      final data = await supabase
          .from('tbl_booking')
          .select('''
            *,
            tbl_cart (
              *,
              tbl_product (*)
            )
          ''')
          .eq('user_id', user.id)
          .neq('booking_status', 0)
          .order('booking_id', ascending: false);

      debugPrint('🟢 Successfully fetched ${data.length} historical orders');

      setState(() {
        _orders = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("🔴 History Fetch Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text("My Orders"),
        backgroundColor: Colors.black,
        foregroundColor: primary,
        actions: [
          IconButton(
            onPressed: _fetchOrderHistory,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primary))
          : _orders.isEmpty
          ? const Center(
              child: Text(
                "No orders yet",
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _orders.length,
              itemBuilder: (context, index) {
                final order = _orders[index];
                final cartItems = order['tbl_cart'] as List;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order ID: #${order['booking_id']}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _buildStatusBadge(order['booking_status']),
                        ],
                      ),
                      const Divider(color: Colors.white10, height: 20),
                      ...cartItems.map((item) {
                        final product = item['tbl_product'];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              product['product_photo'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(
                                color: Colors.grey[900],
                                width: 50,
                                height: 50,
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.white24,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            product['product_name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            "Qty: ${item['cart_quantity']}",
                            style: const TextStyle(color: Colors.grey),
                          ),
                          trailing: Text(
                            "₹${product['product_price']}",
                            style: TextStyle(color: primary),
                          ),
                        );
                      }).toList(),
                      const Divider(color: Colors.white10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order['booking_date'] ??
                                "", // Assuming you have a date column
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "Total: ₹${order['booking_amount']}",
                            style: TextStyle(
                              color: primary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // FIXED: Status badge now aligns with the Order Dispatcher Logic
  Widget _buildStatusBadge(int status) {
    String text;
    Color color;

    switch (status) {
      case 1:
        text = "Processing";
        color = Colors.blue;
        break;
      case 2:
        text = "Shipping";
        color = Colors.orange;
        break;
      case 3:
        text = "Shipped";
        color = Colors.green;
        break;
      case 4: // Optional: Added for cancellation support
        text = "Cancelled";
        color = Colors.red;
        break;
      default:
        text = "Unknown";
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
