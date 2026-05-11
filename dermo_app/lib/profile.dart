import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user_app/changepass.dart';
import 'package:user_app/editprofile.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final supabase = Supabase.instance.client;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  String name = "";
  String photo = "";
  String email = "";
  String experience = "";
  String contact = "";

  bool isLoading = true;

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

        email = response['dermatologist_email'] ?? "";

        experience = response['dermatologist_experience'].toString();

        contact = response['dermatologist_contact'] ?? "";

        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");

      setState(() {
        isLoading = false;
      });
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

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: card,

        iconTheme: IconThemeData(color: orange),

        title: Text(
          "Profile",
          style: TextStyle(color: orange, fontWeight: FontWeight.bold),
        ),
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: orange))
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(
                    color: card,

                    borderRadius: BorderRadius.circular(22),

                    border: Border.all(color: orange.withOpacity(0.2)),

                    boxShadow: [
                      BoxShadow(
                        color: orange.withOpacity(0.08),

                        blurRadius: 10,

                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: const Color(0xFF101010),

                        backgroundImage: photo.isNotEmpty
                            ? NetworkImage(photo)
                            : null,

                        child: photo.isEmpty
                            ? Icon(Icons.person, size: 55, color: orange)
                            : null,
                      ),

                      const SizedBox(height: 18),

                      /// NAME
                      Text(
                        name,

                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: orange,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "Dermatologist",

                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 30),

                      /// EMAIL
                      profileTile(icon: Icons.email_outlined, value: email),

                      const SizedBox(height: 15),

                      /// CONTACT
                      profileTile(icon: Icons.phone, value: contact),

                      const SizedBox(height: 15),

                      /// EXPERIENCE
                      profileTile(
                        icon: Icons.work_history_outlined,

                        value: "$experience Years Experience",
                      ),

                      const SizedBox(height: 30),

                      /// BUTTONS
                      Row(
                        children: [
                          /// EDIT PROFILE
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: orange,

                                elevation: 0,

                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),

                              onPressed: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (context) => const Editpf(),
                                  ),
                                );
                              },

                              child: const Text(
                                "Edit Profile",

                                style: TextStyle(
                                  color: Colors.black,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          /// CHANGE PASSWORD
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: orange),

                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),

                              onPressed: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (context) => const Changepfp(),
                                  ),
                                );
                              },

                              child: Text(
                                "Change Password",

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  color: orange,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget profileTile({required IconData icon, required String value}) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: const Color(0xFF101010),

        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: orange.withOpacity(0.1)),
      ),

      child: Row(
        children: [
          Icon(icon, color: orange),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              value,

              style: const TextStyle(
                fontSize: 15,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
