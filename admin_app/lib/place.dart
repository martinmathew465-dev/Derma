import 'package:admin_app/main.dart';
import 'package:flutter/material.dart';

class Place extends StatefulWidget {
  const Place({super.key});

  @override
  State<Place> createState() => _PlaceState();
}

class _PlaceState extends State<Place> {
  TextEditingController placecontroller = TextEditingController();
  List<Map<String, dynamic>> districtlist = [];
  List<Map<String, dynamic>> placelist = [];
  String? _selectedValue;
  int eid = 0;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  @override
  void initState() {
    super.initState();
    fetchInitialData();
  }

  Future<void> fetchInitialData() async {
    await fetchDistrict();
    await fetchPlace();
  }

  Future<void> fetchDistrict() async {
    try {
      final response = await supabase.from('tbl_district').select();
      setState(() {
        districtlist = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint("Error fetching districts: $e");
    }
  }

  Future<void> fetchPlace() async {
    try {
      final response = await supabase
          .from('tbl_place')
          .select('*, tbl_district(district_name)');

      setState(() {
        placelist = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint("Error fetching places: $e");
    }
  }

  Future<void> insertPlace() async {
    if (placecontroller.text.isEmpty || _selectedValue == null) return;

    try {
      await supabase.from('tbl_place').insert({
        'place_name': placecontroller.text,
        'district_id': int.parse(_selectedValue!),
      });

      placecontroller.clear();
      fetchPlace();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Place added successfully')));
    } catch (e) {
      debugPrint("Error inserting: $e");
    }
  }

  Future<void> updatePlace() async {
    if (placecontroller.text.isEmpty || _selectedValue == null) return;

    try {
      await supabase
          .from('tbl_place')
          .update({
            'place_name': placecontroller.text,
            'district_id': int.parse(_selectedValue!),
          })
          .eq('place_id', eid);

      setState(() {
        eid = 0;
        placecontroller.clear();
        _selectedValue = null;
      });

      fetchPlace();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Updated Successfully")));
    } catch (e) {
      debugPrint("Error updating: $e");
    }
  }

  void deletePlace(int id) async {
    try {
      await supabase.from('tbl_place').delete().eq('place_id', id);
      fetchPlace();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Deleted Successfully")));
    } catch (e) {
      debugPrint("Error deleting: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      /// APPBAR
      appBar: AppBar(
        backgroundColor: card,
        elevation: 0,
        title: Text(
          "Place Management",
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
                  const Text(
                    "Add / Edit Place",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// DISTRICT DROPDOWN
                  DropdownButtonFormField<String>(
                    value: _selectedValue,
                    dropdownColor: card,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Select District",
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
                    onChanged: (val) => setState(() => _selectedValue = val),
                    items: districtlist.map((dist) {
                      return DropdownMenuItem(
                        value: dist['district_id'].toString(),
                        child: Text(dist['district_name'].toString()),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 15),

                  /// PLACE INPUT
                  TextField(
                    controller: placecontroller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter place name",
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
                        eid == 0 ? insertPlace() : updatePlace();
                      },
                      child: Text(eid == 0 ? "Submit" : "Update"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 📋 TABLE CARD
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
                      /// HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Place List",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.place, color: orange),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// TABLE
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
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
                              DataColumn(label: Text('Sl No.')),
                              DataColumn(label: Text('District')),
                              DataColumn(label: Text('Place')),
                              DataColumn(label: Text('Action')),
                            ],
                            rows: placelist.asMap().entries.map((entry) {
                              int index = entry.key;
                              Map<String, dynamic> place = entry.value;

                              final districtData = place['tbl_district'];
                              String distName = districtData is Map
                                  ? districtData['district_name'].toString()
                                  : "N/A";

                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      (index + 1).toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      distName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      place['place_name'] ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.edit, color: orange),
                                          onPressed: () {
                                            setState(() {
                                              eid = place['place_id'];
                                              placecontroller.text =
                                                  place['place_name'] ?? '';
                                              _selectedValue =
                                                  place['district_id']
                                                      ?.toString();
                                            });
                                          },
                                        ),

                                        const SizedBox(width: 5),

                                        const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                          size: 18,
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
