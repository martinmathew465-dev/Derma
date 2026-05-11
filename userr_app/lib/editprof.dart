import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';

final supabase = Supabase.instance.client;

class Editprof extends StatefulWidget {
  const Editprof({super.key});

  @override
  State<Editprof> createState() => _EditprofState();
}

class _EditprofState extends State<Editprof> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  Uint8List? imageBytes;
  PlatformFile? pickedImage;

  String? imageUrl;

  /// PICK IMAGE (NO CHANGE)
  Future<void> pickImage() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null) {
      setState(() {
        pickedImage = result.files.first;
        imageBytes = pickedImage!.bytes;
      });
    }
  }

  /// LOAD PROFILE (NO CHANGE)
  Future<void> loadProfile() async {
    try {
      final user = supabase.auth.currentUser;

      final response = await supabase
          .from('tbl_user')
          .select()
          .eq('user_id', user!.id)
          .single();

      setState(() {
        nameController.text = response['user_name'] ?? "";
        contactController.text = response['user_contact'] ?? "";
        addressController.text = response['user_address'] ?? "";
        imageUrl = response['user_photo'];
      });
    } catch (e) {
      debugPrint("Load Error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  /// UPDATE PROFILE (NO CHANGE)
  Future<void> UpdateProfile() async {
    try {
      final user = supabase.auth.currentUser;

      String? finalImageUrl = imageUrl;

      if (imageBytes != null) {
        final fileName = "profile_${DateTime.now().millisecondsSinceEpoch}.jpg";

        final upload = await supabase.storage
            .from('profile_photo')
            .uploadBinary(
              fileName,
              imageBytes!,
              fileOptions: const FileOptions(upsert: true),
            );

        if (upload.isEmpty) {
          throw Exception("Image upload failed");
        }

        finalImageUrl = supabase.storage
            .from('profile_photo')
            .getPublicUrl(fileName);
      }

      await supabase
          .from('tbl_user')
          .update({
            'user_name': nameController.text,
            'user_contact': contactController.text,
            'user_address': addressController.text,
            'user_photo': finalImageUrl,
          })
          .eq('user_id', user!.id);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Updated Successfully")));

      loadProfile();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // 🎨 COLORS (ONLY UI)
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color primary = const Color(0xFFFF6A00);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(backgroundColor: bg, foregroundColor: Colors.orangeAccent),

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 340,
            padding: const EdgeInsets.all(16),

            child: Card(
              elevation: 12,
              color: card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    /// PROFILE IMAGE
                    GestureDetector(
                      onTap: pickImage,
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: const Color(0xFF101010),
                        backgroundImage: imageBytes != null
                            ? MemoryImage(imageBytes!)
                            : (imageUrl != null && imageUrl!.isNotEmpty)
                            ? NetworkImage(imageUrl!)
                            : null,
                        child:
                            (imageBytes == null &&
                                (imageUrl == null || imageUrl!.isEmpty))
                            ? Icon(Icons.person, size: 50, color: primary)
                            : null,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// NAME
                    _buildField("Name", Icons.person, nameController),

                    /// CONTACT
                    _buildField("Contact", Icons.call, contactController),

                    /// ADDRESS
                    _buildField("Address", Icons.home, addressController),

                    const SizedBox(height: 25),

                    /// UPDATE BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: UpdateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "UPDATE",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// INPUT FIELD (ONLY UI CHANGED)
  Widget _buildField(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),

        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),

          prefixIcon: Icon(icon, color: primary),

          filled: true,
          fillColor: const Color(0xFF101010),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
