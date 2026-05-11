import 'package:flutter/material.dart';
import 'package:userr_app/cart.dart';
import 'package:userr_app/editprof.dart';

class Productd extends StatefulWidget {
  const Productd({super.key, required this.productp});

  final Map<String, dynamic>
  productp; // Changed from dynamic to Map for better safety

  @override
  State<Productd> createState() => _ProductdState();
}

class _ProductdState extends State<Productd> {
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  @override
  Widget build(BuildContext context) {
    // Handling potential null for gallery_files
    final List gallery = widget.productp['gallery_files'] ?? [];
    // If gallery is empty, use the main product photo as the first item
    final String mainImage = widget.productp['product_photo'] ?? '';
    Future<void> _addToCart(BuildContext context, int productId) async {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      try {
        // 1. Check for active booking
        final booking = await supabase
            .from('tbl_booking')
            .select('booking_id') // Only select what you need
            .eq('user_id', user.id)
            .eq('booking_status', 0)
            .maybeSingle();

        int? bookingId = booking?['booking_id'];

        // 2. Create booking if it doesn't exist
        if (bookingId == null) {
          final nb = await supabase
              .from('tbl_booking')
              .insert({
                'user_id': user.id,
                'booking_status': 0,
                'booking_amount': 0,
              })
              .select()
              .single();
          bookingId = nb['booking_id'];
        } else {
          // 3. If booking existed, check if product is already in cart
          final existing = await supabase
              .from('tbl_cart')
              .select()
              .eq('booking_id', bookingId)
              .eq('product_id', productId)
              .maybeSingle();

          if (existing != null) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Already in cart")));
            }
            return;
          }
        }

        // 4. Final Insert
        await supabase.from('tbl_cart').insert({
          'booking_id': bookingId,
          'product_id': productId,
          'cart_quantity': 1,
          'cart_status': 0,
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Added to cart ✓"),
              backgroundColor: Color(0xFF4CAF50),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        debugPrint("Cart error: $e");
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
        }
      }
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text("Product Details", style: TextStyle(fontSize: 18)),
        backgroundColor: Colors.black,
        foregroundColor: orange,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Product Information",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),

              /// MAIN CARD
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: orange.withOpacity(0.2)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// IMAGE GALLERY / MAIN IMAGE
                      SizedBox(
                        height: 260,
                        child: gallery.isNotEmpty
                            ? ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: gallery.length,
                                itemBuilder: (context, index) {
                                  return _buildImageWrapper(gallery[index]);
                                },
                              )
                            : _buildImageWrapper(mainImage),
                      ),

                      const SizedBox(height: 15),

                      /// PRODUCT NAME
                      Text(
                        widget.productp['product_name'] ?? 'Unknown Product',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: orange,
                        ),
                      ),

                      const SizedBox(height: 8),

                      /// PRICE
                      Text(
                        "₹${widget.productp['product_price'] ?? '0'}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Description",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        widget.productp['product_description'] ??
                            'No description available.',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 25),

                      /// INFO CARDS
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              Icons.local_fire_department,
                              orange,
                              widget.productp['tbl_heat']?['heat_name'] ??
                                  'Standard Heat',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildInfoCard(
                              Icons.category,
                              orange,
                              widget.productp['tbl_category']?['category_name'] ??
                                  'General',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      /// ADD TO CART BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            _addToCart(context, widget.productp['product_id']);
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_cart_outlined, weight: 700),
                              SizedBox(width: 10),
                              Text(
                                "ADD TO CART",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// IMAGE BUILDER HELPER
  Widget _buildImageWrapper(String url) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: url.isNotEmpty
            ? Image.network(
                url,
                width: 280,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 280,
                  color: Colors.black,
                  child: Icon(Icons.broken_image, color: orange, size: 50),
                ),
              )
            : Container(
                width: 280,
                color: Colors.black,
                child: Icon(Icons.image, color: orange, size: 50),
              ),
      ),
    );
  }

  /// INFO CARD BUILDER
  Widget _buildInfoCard(IconData icon, Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
