import 'package:admin_app/addpro.dart';
import 'package:flutter/material.dart';

class Dermolist extends StatefulWidget {
  const Dermolist({super.key});

  @override
  State<Dermolist> createState() => _DermolistState();
}

class _DermolistState extends State<Dermolist> {
  List<Map<String, dynamic>> dermolist = [];

  @override
  void initState() {
    super.initState();
    fetchDermolists();
  }

  Future<void> fetchDermolists() async {
    try {
      final response = await supabase.from('tbl_dermatologist').select();

      setState(() {
        dermolist = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint("Fetch Error: $e");
    }
  }

  Future<void> updateUserStatus(dynamic uid, String status) async {
    try {
      await supabase
          .from('tbl_dermatologist')
          .update({'dermatologist_status': status})
          .eq('dermatologist_id', uid);

      fetchDermolists();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Status updated to $status"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint("Status Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),

      appBar: AppBar(
        title: const Text("Dermatologist Management"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orangeAccent,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Manage Dermatologists",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: dermolist.isEmpty
                  ? const Center(
                      child: Text(
                        "No dermatologists found",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: dermolist.length,
                      itemBuilder: (context, index) {
                        final doc = dermolist[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.4),
                            ),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// TOP INFO
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundImage:
                                        (doc['dermatologist_photo'] != null &&
                                            doc['dermatologist_photo']
                                                .toString()
                                                .isNotEmpty)
                                        ? NetworkImage(
                                            doc['dermatologist_photo'],
                                          )
                                        : null,
                                    backgroundColor: Colors.grey.shade800,
                                    child:
                                        (doc['dermatologist_photo'] == null ||
                                            doc['dermatologist_photo']
                                                .toString()
                                                .isEmpty)
                                        ? const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doc['dermatologist_name'] ?? '',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          doc['dermatologist_email'] ?? '',
                                          style: const TextStyle(
                                            color: Colors.white54,
                                          ),
                                        ),
                                        Text(
                                          "Experience: ${doc['dermatologist_experience'] ?? ''} yrs",
                                          style: const TextStyle(
                                            color: Colors.white54,
                                          ),
                                        ),
                                        Text(
                                          "Status: ${doc['dermatologist_status'] ?? 'pending'}",
                                          style: const TextStyle(
                                            color: Colors.orangeAccent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              /// SMALL PROOF IMAGE 👇
                              if (doc['dermatologist_proof'] != null &&
                                  doc['dermatologist_proof']
                                      .toString()
                                      .isNotEmpty)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    height: 90,
                                    width: 140,
                                    margin: const EdgeInsets.only(top: 10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.orange.withOpacity(0.4),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        doc['dermatologist_proof'],
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 10),

                              /// ACTION BUTTONS
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.check,
                                      color: Colors.green,
                                    ),
                                    onPressed: () => updateUserStatus(
                                      doc['dermatologist_id'],
                                      'active',
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => updateUserStatus(
                                      doc['dermatologist_id'],
                                      'inactive',
                                    ),
                                  ),
                                ],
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
