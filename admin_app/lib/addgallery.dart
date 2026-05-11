import 'dart:typed_data';
import 'package:admin_app/addpro.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:supabase_flutter/supabase_flutter.dart';

class Addgallery extends StatefulWidget {
  final int pid;

  const Addgallery({super.key, required this.pid, Object? productId});

  @override
  State<Addgallery> createState() => _AddgalleryState();
}

class _AddgalleryState extends State<Addgallery> {
  file_picker.PlatformFile? pickedImage;
  Uint8List? imageBytes;
  bool isLoading = false;
  List<Map<String, dynamic>> galleryList = [];

  @override
  void initState() {
    super.initState();
    fetchGallery();
  }

  Future<void> fetchGallery() async {
    final response = await supabase
        .from('tbl_gallery')
        .select()
        .eq('product_id', widget.pid);

    setState(() {
      galleryList = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> handleImagePick() async {
    final result = await file_picker.FilePicker.pickFiles(
      type: file_picker.FileType.image,
      withData: true,
    );

    if (result == null) return;

    setState(() {
      pickedImage = result.files.first;
      imageBytes = pickedImage!.bytes;
    });
  }

  Future<String?> photoUpload(String uid) async {
    if (imageBytes == null || pickedImage == null) return null;

    final ext = pickedImage!.extension ?? 'jpg';
    final filePath = "gallery/$uid.$ext";

    await supabase.storage
        .from('product_photo')
        .uploadBinary(
          filePath,
          imageBytes!,
          fileOptions: FileOptions(upsert: true, contentType: 'image/$ext'),
        );

    return supabase.storage.from('product_photo').getPublicUrl(filePath);
  }

  Future<void> addGallery() async {
    if (imageBytes == null) return;

    setState(() => isLoading = true);

    final uid = DateTime.now().millisecondsSinceEpoch.toString();
    final imageUrl = await photoUpload(uid);

    if (imageUrl != null) {
      await supabase.from('tbl_gallery').insert({
        'gallery_files': imageUrl,
        'product_id': widget.pid,
      });

      setState(() {
        pickedImage = null;
        imageBytes = null;
      });

      fetchGallery();
    }

    setState(() => isLoading = false);
  }

  Future<void> deleteItem(int galleryId) async {
    await supabase.from('tbl_gallery').delete().eq('gallery_id', galleryId);
    fetchGallery();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),

      appBar: AppBar(
        title: const Text("Gallery Management"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orangeAccent,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Product Gallery",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 20),

            /// UPLOAD CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: handleImagePick,
                    child: Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.4),
                        ),
                        image: imageBytes != null
                            ? DecorationImage(
                                image: MemoryImage(imageBytes!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: imageBytes == null
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.upload, color: Colors.orange),
                                SizedBox(height: 5),
                                Text(
                                  "Pick",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 20),

                  ElevatedButton(
                    onPressed: isLoading ? null : addGallery,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 14,
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text("Upload"),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Uploaded Images",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: galleryList.isEmpty
                  ? const Center(
                      child: Text(
                        "No images available",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : GridView.builder(
                      itemCount: galleryList.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, index) {
                        final item = galleryList[index];

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.4),
                            ),
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item['gallery_files'],
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              ),

                              Positioned(
                                top: 5,
                                right: 5,
                                child: InkWell(
                                  onTap: () => deleteItem(item['gallery_id']),
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.delete,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
