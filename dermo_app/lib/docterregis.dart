import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as file_picker;

class Registerr extends StatefulWidget {
  const Registerr({super.key});

  @override
  State<Registerr> createState() => _RegisterrState();
}

class _RegisterrState extends State<Registerr> {
  late final supabase = Supabase.instance.client;

  Uint8List? imageBytes;
  file_picker.PlatformFile? pickedImage;
  Uint8List? proofBytes;
  file_picker.PlatformFile? pickedProof;

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController experienceController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> insert() async {
    try {
      final name = nameController.text;
      final email = emailController.text;
      final contact = contactController.text;
      final experience = experienceController.text;
      final password = passwordController.text;

      // Note: Make sure 'type_id' and 'user_gender' match your Supabase column names
      if (imageBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please upload your profile image"),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
      if (proofBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please upload your proof document"),
            backgroundColor: Color.fromARGB(255, 198, 120, 120),
          ),
        );
        return;
      }
      final authResponse = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final String? uid = authResponse.user?.id;

      if (uid == null) {
        throw Exception("Registration failed.");
      }

      String? profileImageUrl = await photoUpload(uid);
      String? proofDocumentUrl = await proofUpload(uid);

      await supabase.from('tbl_dermatology').insert({
        'dermatologist_id': uid,
        'dermatologist_name': name,
        'dermatologist_email': email,
        'dermatologist_contact': contact,
        'dermatologist_experience': experience,
        'dermatologist_password': password,
        'dermatologist_photo':
            profileImageUrl, // Store the public URL of the uploaded image
        'dermatologist_proof': proofDocumentUrl, // Store
        'dermatologist_status': "Pending",
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Registration successful!")));
      clearFields();
    } catch (e) {
      debugPrint("Error:$e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void clearFields() {
    // Clearing fields
    nameController.clear();
    emailController.clear();
    contactController.clear();
    experienceController.clear();
    passwordController.clear();
    setState(() {
      imageBytes = null;
      proofBytes = null;
    });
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

  Future<void> handleProofPick() async {
    final result = await file_picker.FilePicker.pickFiles(
      type: file_picker.FileType.image,
      withData: true,
    );

    if (result != null) {
      setState(() {
        pickedProof = result.files.first;
        proofBytes = pickedProof!.bytes;
      });
    }
  }

  Future<String?> photoUpload(String uid) async {
    try {
      const bucket = 'dermo_photo';
      final path = "profile/$uid.${pickedImage!.extension}";

      await supabase.storage
          .from(bucket)
          .uploadBinary(
            path,
            imageBytes!,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
      return supabase.storage.from(bucket).getPublicUrl(path);
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  Future<String?> proofUpload(String uid) async {
    try {
      const bucket = 'dermo_proof';
      final path = "proof/$uid. ${pickedProof!.extension}";
      await supabase.storage
          .from(bucket)
          .uploadBinary(
            path,
            proofBytes!,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
      return supabase.storage.from(bucket).getPublicUrl(path);
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    contactController.dispose();
    passwordController.dispose();
    experienceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 136, 0),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 136, 0),
        title: const Center(
          child: Text(
            'Register',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          child: Column(
            children: [
              GestureDetector(
                onTap: handleImagePick,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: imageBytes != null
                      ? MemoryImage(imageBytes!)
                      : null,
                  child: imageBytes == null
                      ? const Icon(
                          Icons.camera_alt,
                          size: 40,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  onPressed: handleProofPick,
                  child: Text(
                    pickedProof != null
                        ? 'Proof: ${pickedProof!.name}'
                        : 'Upload Proof Document',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    label: const Text(
                      'Name',
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: emailController,
                  decoration: InputDecoration(
                    label: const Text(
                      'Email address',
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: contactController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    label: const Text(
                      'Contact',
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    prefixIcon: const Icon(Icons.call),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: experienceController,
                  decoration: InputDecoration(
                    label: const Text(
                      'Experience',
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    prefixIcon: const Icon(Icons.home),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    label: const Text(
                      'Password',
                      style: TextStyle(color: Colors.black, fontSize: 15),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    prefixIcon: const Icon(Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                onPressed: () {
                  insert();
                },
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Register',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
