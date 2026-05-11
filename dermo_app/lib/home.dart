import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user_app/dermodata.dart';
import 'package:user_app/profile.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final supabase = Supabase.instance.client;

  String name = "";
  String photo = "";
  bool isLoading = true;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  Future<void> fetchProfile() async {
    try {
      final dermo = supabase.auth.currentUser;
      if (dermo == null) return;

      final response = await supabase
          .from('tbl_dermatologist')
          .select()
          .eq('dermatologist_id', dermo.id)
          .single();

      setState(() {
        name = response['dermatologist_name'] ?? "";
        photo = response['dermatologist_photo'] ?? "";
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: orange))
          : SafeArea(
              child: Column(
                children: [
                  /// HEADER
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 25,
                    ),

                    child: Container(
                      padding: const EdgeInsets.all(20),

                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(22),

                        border: Border.all(color: orange.withOpacity(0.2)),
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                'Welcome back',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                name,
                                style: TextStyle(
                                  color: orange,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Profile(),
                                ),
                              );
                            },

                            child: CircleAvatar(
                              radius: 38,
                              backgroundColor: const Color(0xFF101010),

                              backgroundImage: (photo.isNotEmpty)
                                  ? NetworkImage(photo)
                                  : const AssetImage('assets/docc1.png')
                                        as ImageProvider,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// NOTIFICATION CARD
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),

                    child: Container(
                      height: 75,
                      width: double.infinity,

                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(18),

                        border: Border.all(color: orange.withOpacity(0.2)),
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [
                          Icon(
                            Icons.notifications_active,
                            color: orange,
                            size: 28,
                          ),

                          const SizedBox(width: 12),

                          const Text(
                            "You have 0 pending request",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// STATS
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                      children: const [
                        _OldCard(
                          icon: Icons.calendar_today,
                          value: "3",
                          label: "Total",
                        ),
                        _OldCard(
                          icon: Icons.more_horiz_outlined,
                          value: "0",
                          label: "Pending",
                        ),
                        _OldCard(icon: Icons.done, value: "3", label: "Done"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// EARNINGS
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),

                    child: Container(
                      height: 85,
                      width: double.infinity,

                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(20),

                        border: Border.all(color: orange.withOpacity(0.2)),
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,

                        children: [
                          Text(
                            "₹1500",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: orange,
                            ),
                          ),

                          Icon(Icons.currency_rupee, color: orange, size: 30),
                        ],
                      ),
                    ),
                  ),

                  /// TITLE
                  Padding(
                    padding: const EdgeInsets.all(22.0),

                    child: Row(
                      children: [
                        Text(
                          "Recent Consultation",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: orange,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// LIST
                  Expanded(
                    child: ListView.builder(
                      itemCount: dermo.length,

                      itemBuilder: (context, index) {
                        final pro = dermo[index];

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),

                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(18),

                            border: Border.all(color: orange.withOpacity(0.15)),
                          ),

                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),

                            leading: CircleAvatar(
                              radius: 26,
                              backgroundImage: AssetImage(pro['image']),
                            ),

                            title: Text(
                              pro['pname'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: orange,
                              ),
                            ),

                            subtitle: Text(
                              pro['time'],
                              style: TextStyle(color: Colors.grey.shade400),
                            ),

                            trailing: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: orange,

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),

                              onPressed: () {},

                              child: const Text(
                                "Accepted",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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

/// CARD STYLE WIDGET
class _OldCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _OldCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final Color card = const Color(0xFF171717);
    final Color orange = const Color(0xFFFF6A00);

    return Container(
      height: 110,
      width: 105,

      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: orange.withOpacity(0.2)),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(icon, color: orange, size: 28),

          const SizedBox(height: 8),

          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: orange,
            ),
          ),

          const SizedBox(height: 4),

          Text(label, style: TextStyle(color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}
