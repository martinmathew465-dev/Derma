import 'package:admin_app/addpro.dart';
import 'package:flutter/material.dart';

class Heat extends StatefulWidget {
  const Heat({super.key});

  @override
  State<Heat> createState() => _HeatState();
}

class _HeatState extends State<Heat> {
  final TextEditingController heatController = TextEditingController();

  List<Map<String, dynamic>> heatList = [];
  int eid = 0;

  @override
  void initState() {
    super.initState();
    fetchHeat();
  }

  Future<void> fetchHeat() async {
    final response = await supabase.from('tbl_heat').select();

    setState(() {
      heatList = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> insertHeat() async {
    await supabase.from('tbl_heat').insert({'heat_name': heatController.text});

    heatController.clear();
    fetchHeat();
  }

  Future<void> updateHeat() async {
    await supabase
        .from('tbl_heat')
        .update({'heat_name': heatController.text})
        .eq('heat_id', eid);

    setState(() {
      eid = 0;
      heatController.clear();
    });

    fetchHeat();
  }

  Future<void> deleteHeat(int id) async {
    await supabase.from('tbl_heat').delete().eq('heat_id', id);
    fetchHeat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),

      appBar: AppBar(
        title: const Text("Heat Management"),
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
              "Manage Heat Levels",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 20),

            /// INPUT CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Heat Name",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: heatController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter heat name",
                      hintStyle: const TextStyle(color: Colors.white54),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.orange.withOpacity(0.4),
                        ),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.orange),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        eid == 0 ? insertHeat() : updateHeat();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        eid == 0 ? "Add Heat" : "Update Heat",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Heat List",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 10),

            /// LIST
            Expanded(
              child: heatList.isEmpty
                  ? const Center(
                      child: Text(
                        "No heat data found",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: heatList.length,
                      itemBuilder: (context, index) {
                        final heat = heatList[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                heat['heat_name'] ?? '',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),

                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.orange,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        eid = heat['heat_id'];
                                        heatController.text = heat['heat_name'];
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      deleteHeat(heat['heat_id']);
                                    },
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
