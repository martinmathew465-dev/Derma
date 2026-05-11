import 'dart:typed_data';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  /// NEW SUPER KEY CONTROLLER
  TextEditingController securityKeyController = TextEditingController();

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> skinTypes = [];
  String? _selectedValue;
  String? selectedSkinTypeId;

  Uint8List? imageBytes;
  file_picker.PlatformFile? pickedImage;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  @override
  void initState() {
    super.initState();
    fetchSkinTypes();
  }

  Future<void> fetchSkinTypes() async {
    try {
      final data = await supabase.from('tbl_type').select();

      setState(() {
        skinTypes = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      debugPrint("Error fetching skin types: $e");
    }
  }

  Future<void> handleImagePick() async {
    final result = await file_picker.FilePicker.pickFiles(
      type: file_picker.FileType.image,
      withData: true,
    );

    if (result != null) {
      setState(() {
        pickedImage = result.files.first;
        imageBytes = pickedImage!.bytes;
      });
    }
  }

  Future<void> insert() async {
    try {
      final authResponse = await supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final uid = authResponse.user?.id;

      if (uid == null) return;

      String? imageUrl;

      /// IMAGE UPLOAD
      if (imageBytes != null && pickedImage != null) {
        final String fileName =
            '$uid-${DateTime.now().millisecondsSinceEpoch}.jpg';

        final String path = 'profile_images/$fileName';

        await supabase.storage
            .from('User')
            .uploadBinary(
              path,
              imageBytes!,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );

        imageUrl = supabase.storage.from('User').getPublicUrl(path);
      }

      /// INSERT USER
      await supabase.from('tbl_user').insert({
        'user_id': uid,
        'user_name': nameController.text,
        'user_email': emailController.text,
        'user_contact': contactController.text,
        'user_address': addressController.text,
        'user_gender': _selectedValue,
        'type_id': selectedSkinTypeId,
        'user_photo': imageUrl,
        'user_password': passwordController.text,

        /// NEW SUPER KEY FIELD
        'user_securitykey': securityKeyController.text,

        'user_status': 0,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Registered Successfully. Waiting for Admin Approval.",
          ),
          backgroundColor: orange,
        ),
      );

      /// CLEAR FIELDS
      nameController.clear();
      emailController.clear();
      contactController.clear();
      addressController.clear();
      passwordController.clear();
      securityKeyController.clear();

      setState(() {
        _selectedValue = null;
        selectedSkinTypeId = null;
        imageBytes = null;
        pickedImage = null;
      });
    } catch (e) {
      debugPrint("Error: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  InputDecoration buildInput(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade500),

      prefixIcon: Icon(icon, color: orange),

      filled: true,
      fillColor: const Color(0xFF101010),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade800),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: orange, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            width: 340,
            child: Card(
              elevation: 10,
              color: card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: orange.withOpacity(0.2)),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: orange,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// PROFILE IMAGE
                    GestureDetector(
                      onTap: handleImagePick,

                      child: CircleAvatar(
                        radius: 45,
                        backgroundColor: const Color(0xFF101010),

                        backgroundImage: imageBytes != null
                            ? MemoryImage(imageBytes!)
                            : null,

                        child: imageBytes == null
                            ? Icon(Icons.camera_alt, color: orange)
                            : null,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// NAME
                    TextFormField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Name", Icons.person),
                    ),

                    const SizedBox(height: 12),

                    /// EMAIL
                    TextFormField(
                      controller: emailController,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Email", Icons.email),
                    ),

                    const SizedBox(height: 12),

                    /// CONTACT
                    TextFormField(
                      controller: contactController,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Contact", Icons.call),
                    ),

                    const SizedBox(height: 12),

                    /// GENDER
                    Row(
                      children: [
                        Text("Gender:", style: TextStyle(color: orange)),

                        Radio(
                          value: "Male",
                          groupValue: _selectedValue,
                          activeColor: orange,

                          onChanged: (v) {
                            setState(() {
                              _selectedValue = v.toString();
                            });
                          },
                        ),

                        const Text(
                          "Male",
                          style: TextStyle(color: Colors.white),
                        ),

                        Radio(
                          value: "Female",
                          groupValue: _selectedValue,
                          activeColor: orange,

                          onChanged: (v) {
                            setState(() {
                              _selectedValue = v.toString();
                            });
                          },
                        ),

                        const Text(
                          "Female",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),

                    /// SKIN TYPE
                    DropdownButtonFormField<String>(
                      value: selectedSkinTypeId,
                      dropdownColor: card,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Skin Type", Icons.category),

                      items: skinTypes.map((e) {
                        return DropdownMenuItem<String>(
                          value: e['type_id'].toString(),
                          child: Text(e['type_name']),
                        );
                      }).toList(),

                      onChanged: (v) {
                        setState(() {
                          selectedSkinTypeId = v;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    /// ADDRESS
                    TextFormField(
                      controller: addressController,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Address", Icons.home),
                    ),

                    const SizedBox(height: 12),

                    /// SUPER KEY FIELD
                    TextFormField(
                      controller: securityKeyController,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Super Key", Icons.security),
                    ),

                    const SizedBox(height: 12),

                    /// PASSWORD
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),

                      decoration: buildInput("Password", Icons.lock),
                    ),

                    const SizedBox(height: 20),

                    /// REGISTER BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        onPressed: insert,

                        child: const Text(
                          "REGISTER",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
