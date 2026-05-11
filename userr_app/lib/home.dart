import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Ensure these paths match your project structure
import 'package:userr_app/doctorall.dart';
import 'package:userr_app/productall.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final SupabaseClient supabase = Supabase.instance.client;

  /// 🎨 DARK ORANGE THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color cardBg = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  // Fetching Products
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    final response = await supabase.from('tbl_product').select();
    return List<Map<String, dynamic>>.from(response);
  }

  // Fetching Doctors (Dermatologists)
  Future<List<Map<String, dynamic>>> fetchDoctors() async {
    final response = await supabase.from('tbl_dermatologist').select();
    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          // Changed to SingleChildScrollView to avoid overflow
          child: Column(
            children: [
              const SizedBox(height: 15),
              Text(
                'WELCOME',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: orange,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 15),

              /// TOP CARDS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    _buildTopCard("Heat Level"),
                    const SizedBox(height: 10),
                    _buildTopCard("Today's Prediction"),
                  ],
                ),
              ),

              /// PRODUCTS SECTION
              _buildSectionHeader(
                title: "PRODUCT",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const Productdetail(),
                  ),
                ),
              ),
              _buildDataGrid(fetchProducts(), "product"),

              /// DOCTOR SECTION
              _buildSectionHeader(
                title: "DOCTOR",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Doctorpage()),
                ),
              ),
              _buildDataGrid(fetchDoctors(), "doctor"),
            ],
          ),
        ),
      ),
    );
  }

  /// REUSABLE GRID BUILDER
  Widget _buildDataGrid(
    Future<List<Map<String, dynamic>>> future,
    String type,
  ) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: orange));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text(
              "No data found",
              style: TextStyle(color: orange.withOpacity(0.5)),
            ),
          );
        }

        final items = snapshot.data!;
        return GridView.builder(
          shrinkWrap:
              true, // Important for use inside Column/SingleChildScrollView
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          itemCount: items.length > 3
              ? 3
              : items.length, // Showing top 3 on home
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.72,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final item = items[index];

            // Map keys based on table type
            String imageUrl = type == "product"
                ? (item['product_photo'] ?? '')
                : (item['dermatologist_photo'] ?? '');
            String name = type == "product"
                ? (item['product_name'] ?? 'No Name')
                : (item['dermatologist_name'] ?? 'No Name');

            return _buildCard(imageUrl, name);
          },
        );
      },
    );
  }

  /// SECTION HEADER
  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: orange,
            ),
          ),
          IconButton(
            onPressed: onTap,
            icon: Icon(Icons.arrow_circle_right_outlined, color: orange),
          ),
        ],
      ),
    );
  }

  /// GRID CARD
  Widget _buildCard(String image, String name) {
    return Card(
      color: cardBg,
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: orange.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: image.startsWith('http')
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ) // Network image for DB
                  : Image.asset(
                      "assets/placeholder.png",
                      fit: BoxFit.cover,
                    ), // Fallback
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: orange,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// TOP CARD (Heat Level / Prediction)
  Widget _buildTopCard(String title) {
    return Container(
      height: 70,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: orange.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: orange,
          ),
        ),
      ),
    );
  }
}
