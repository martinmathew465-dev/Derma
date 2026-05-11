import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class OrderDispatcherPage extends StatefulWidget {
  const OrderDispatcherPage({super.key});

  @override
  State<OrderDispatcherPage> createState() => _OrderDispatcherPageState();
}

class _OrderDispatcherPageState extends State<OrderDispatcherPage> {
  final Color primary = const Color(0xFFFF6A00); // Orange
  final Color bg = const Color(0xFF0B0B0B); // Black

  // Function to update order status in the database
  Future<void> _updateStatus(int bookingId, int newStatus) async {
    try {
      await supabase
          .from('tbl_booking')
          .update({'booking_status': newStatus})
          .eq('booking_id', bookingId);

      setState(() {}); // Refresh the UI
    } catch (e) {
      debugPrint("Update Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text(
            "Order Dispatcher",
            style: TextStyle(color: Colors.orangeAccent),
          ),
          foregroundColor: Colors.orangeAccent,
          bottom: TabBar(
            indicatorColor: primary,
            labelColor: primary,
            unselectedLabelColor: Colors.white60,
            tabs: const [
              Tab(text: "New Orders", icon: Icon(Icons.receipt_long)),
              Tab(text: "Shipping", icon: Icon(Icons.local_shipping)),
              Tab(text: "Shipped", icon: Icon(Icons.done_all)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _orderList(1, "Mark as Shipping", 2), // Status 1 -> 2
            _orderList(2, "Mark as Shipped", 3), // Status 2 -> 3
            _orderList(3, "Completed", null), // Status 3 (Final)
          ],
        ),
      ),
    );
  }

  Widget _orderList(int status, String btnText, int? nextStatus) {
    return FutureBuilder(
      // Fetching bookings joined with user details if available
      future: supabase
          .from('tbl_booking')
          .select('*, tbl_cart(*, tbl_product(*))')
          .eq('booking_status', status)
          .order('booking_id', ascending: false),
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: primary));
        }

        final orders = snapshot.data as List;

        if (orders.isEmpty) {
          return const Center(
            child: Text(
              "No orders in this stage",
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final order = orders[index];
            return Card(
              color: const Color(0xFF171717),
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                iconColor: primary,
                collapsedIconColor: Colors.white,
                title: Text(
                  "Order #${order['booking_id']}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  "Total: ₹${order['booking_amount']}",
                  style: TextStyle(color: primary),
                ),
                children: [
                  const Divider(color: Colors.white10),
                  ...(order['tbl_cart'] as List).map(
                    (item) => ListTile(
                      title: Text(
                        item['tbl_product']['product_name'],
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: Text(
                        "x${item['cart_quantity']}",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  if (nextStatus != null)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () =>
                            _updateStatus(order['booking_id'], nextStatus),
                        child: Text(btnText),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
