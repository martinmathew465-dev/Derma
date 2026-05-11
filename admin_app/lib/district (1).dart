import 'package:admin_app/main.dart';
import 'package:flutter/material.dart';

class distr extends StatefulWidget {
  const distr({super.key});

  @override
  State<distr> createState() => _distrState();
}

class _distrState extends State<distr> {
  TextEditingController districtController = TextEditingController();
  List<Map<String, dynamic>> districtList = [];
  int eid = 0;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  Future<void> insert() async {
    try {
      await supabase.from('tbl_district').insert({
        'district_name': districtController.text,
      });

      districtController.clear();
      fetchDistrict();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Inserted Successfully")));
    } catch (e) {
      print(e);
    }
  }

  Future<void> updateDistrict() async {
    try {
      await supabase
          .from('tbl_district')
          .update({'district_name': districtController.text})
          .eq('district_id', eid);

      setState(() {
        eid = 0;
        districtController.clear();
      });

      fetchDistrict();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Updated Successfully")));
    } catch (e) {
      print(e);
    }
  }

  Future<void> fetchDistrict() async {
    final response = await supabase.from('tbl_district').select();
    setState(() {
      districtList = List<Map<String, dynamic>>.from(response);
    });
  }

  void deleteDistrict(int id) async {
    await supabase.from('tbl_district').delete().eq('district_id', id);
    fetchDistrict();
  }

  @override
  void initState() {
    super.initState();
    fetchDistrict();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      /// 🔝 APP BAR (CLEAN STYLE)
      appBar: AppBar(
        backgroundColor: card,
        elevation: 0,
        title: Text(
          "District Management",
          style: TextStyle(
            color: orange,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// 🟧 FORM CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: orange.withOpacity(0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Add / Edit District",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: districtController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter district name",
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: const Color(0xFF101010),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade800),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: orange, width: 2),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        eid == 0 ? insert() : updateDistrict();
                      },
                      child: Text(eid == 0 ? "Submit" : "Update"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 📋 TABLE SECTION
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: orange.withOpacity(0.25)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      /// TITLE ROW
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "District List",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.list_alt, color: orange),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// TABLE
                      Expanded(
                        child: SingleChildScrollView(
                          child: DataTable(
                            headingRowColor: MaterialStateProperty.all(
                              const Color(0xFF111111),
                            ),
                            dataRowColor: MaterialStateProperty.all(card),
                            headingTextStyle: TextStyle(
                              color: orange,
                              fontWeight: FontWeight.bold,
                            ),
                            columns: const [
                              DataColumn(label: Text("No")),
                              DataColumn(label: Text("District")),
                              DataColumn(label: Text("Actions")),
                            ],
                            rows: districtList.asMap().entries.map((entry) {
                              int index = entry.key;
                              var district = entry.value;

                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      "${index + 1}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      district['district_name'] ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      children: [
                                        /// EDIT
                                        IconButton(
                                          icon: Icon(Icons.edit, color: orange),
                                          onPressed: () {
                                            setState(() {
                                              eid = district['district_id'];
                                              districtController.text =
                                                  district['district_name'];
                                            });
                                          },
                                        ),

                                        /// DELETE
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            deleteDistrict(
                                              district['district_id'],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
