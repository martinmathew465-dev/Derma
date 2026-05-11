import 'package:flutter/material.dart';
import 'package:userr_app/cart.dart';
import 'package:userr_app/editprof.dart';
import 'package:userr_app/productinfo.dart';

class Productdetail extends StatefulWidget {
  final Map<String, dynamic>? productData;

  const Productdetail({super.key, this.productData});

  @override
  State<Productdetail> createState() => _ProductdetailState();
}

class _ProductdetailState extends State<Productdetail> {
  List<Map<String, dynamic>> photoList = [];
  bool _isLoading = true;

  final Color primary = const Color(0xFFFF6A00); // ORANGE
  final Color bg = const Color(0xFF0B0B0B); // BLACK
  final Color card = const Color(0xFF171717); // DARK CARD

  @override
  void initState() {
    super.initState();
    fetchPhoto();
  }

  Future<void> fetchPhoto() async {
    try {
      final photo = await supabase.from('tbl_product').select('''
            *,
            tbl_category(category_name),
            tbl_type(type_name),
            tbl_level(level_name),
            tbl_heat(heat_name),
            tbl_gallery(gallery_files)
          ''');

      photoList = List<Map<String, dynamic>>.from(photo);

      for (var product in photoList) {
        product['gallery_files'] = (product['tbl_gallery'] as List)
            .map((e) => e['gallery_files'])
            .toList();
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Fetch Error: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        title: const Text("Products"),
        backgroundColor: Colors.black,
        foregroundColor: primary,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: primary),
            onPressed: fetchPhoto,
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "All Products",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: primary))
                  : photoList.isEmpty
                  ? const Center(
                      child: Text(
                        "No products found",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : GridView.builder(
                      itemCount: photoList.length,

                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.65,
                          ),

                      itemBuilder: (context, index) {
                        final product = photoList[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    Productd(productp: product),
                              ),
                            );
                          },

                          child: Container(
                            decoration: BoxDecoration(
                              color: card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: primary.withOpacity(0.3),
                              ),
                            ),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                /// IMAGE
                                SizedBox(
                                  height: 140,
                                  width: double.infinity,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                    child:
                                        product['product_photo'] != null &&
                                            product['product_photo'] != ''
                                        ? Image.network(
                                            product['product_photo'],
                                            width: double.infinity,
                                            height: double.infinity,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            color: Colors.black,
                                            child: Icon(
                                              Icons.image,
                                              color: primary,
                                            ),
                                          ),
                                  ),
                                ),

                                Padding(
                                  padding: const EdgeInsets.all(10),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        product['product_name'] ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      Text(
                                        "₹${product['product_price'] ?? '0'}",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      Text(
                                        product['tbl_category']?['category_name'] ??
                                            '',
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 12,
                                        ),
                                      ),

                                      const SizedBox(height: 10),

                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,

                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: primary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),

                                          onPressed: () {
                                            _addToCart(
                                              context,
                                              product['product_id'],
                                            );
                                          },

                                          child: const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.shopping_cart_outlined,
                                                color: Colors.black,
                                                size: 20,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                "Add To Cart",
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
