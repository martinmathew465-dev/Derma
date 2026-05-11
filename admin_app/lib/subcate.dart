import 'package:admin_app/main.dart';
import 'package:flutter/material.dart';

class Subcate extends StatefulWidget {
  const Subcate({super.key});

  @override
  State<Subcate> createState() => _SubcateState();
}

class _SubcateState extends State<Subcate> {
  TextEditingController subcatecontroller = TextEditingController();
  List<Map<String, dynamic>> categorylist = [];
  List<Map<String, dynamic>> subcategoryList = [];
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
    await fetchCategories();
    await fetchSubcategories();
  }

  Future<void> fetchCategories() async {
    final response = await supabase.from('tbl_category').select();
    setState(() {
      categorylist = List<Map<String, dynamic>>.from(response);
      if (categorylist.isNotEmpty) {
        _selectedValue = categorylist[0]['category_id'].toString();
      }
    });
  }

  Future<void> fetchSubcategories() async {
    final response = await supabase
        .from('tbl_subcategory')
        .select('*, tbl_category(category_name)');

    setState(() {
      subcategoryList = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> insertSubcategory() async {
    if (subcatecontroller.text.isEmpty || _selectedValue == null) return;

    await supabase.from('tbl_subcategory').insert({
      'subcategory_name': subcatecontroller.text,
      'category_id': int.parse(_selectedValue!),
    });

    subcatecontroller.clear();
    fetchSubcategories();
  }

  Future<void> updateSubcategory() async {
    await supabase
        .from('tbl_subcategory')
        .update({
          'subcategory_name': subcatecontroller.text,
          'category_id': int.parse(_selectedValue!),
        })
        .eq('subcategory_id', eid);

    setState(() {
      eid = 0;
      subcatecontroller.clear();
    });

    fetchSubcategories();
  }

  void deleteSubcategory(int id) async {
    await supabase.from('tbl_subcategory').delete().eq('subcategory_id', id);
    fetchSubcategories();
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
          "Subcategory Management",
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
                    "Add / Edit Subcategory",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// CATEGORY DROPDOWN
                  DropdownButtonFormField<String>(
                    value: _selectedValue,
                    dropdownColor: card,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Select Category",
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
                    items: categorylist.map((cat) {
                      return DropdownMenuItem(
                        value: cat['category_id'].toString(),
                        child: Text(cat['category_name'].toString()),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 15),

                  /// SUBCATEGORY INPUT
                  TextField(
                    controller: subcatecontroller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter subcategory name",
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
                        eid == 0 ? insertSubcategory() : updateSubcategory();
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
                            "Subcategory List",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.category, color: orange),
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
                              DataColumn(label: Text('No')),
                              DataColumn(label: Text('Category')),
                              DataColumn(label: Text('Subcategory')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: subcategoryList.asMap().entries.map((entry) {
                              int index = entry.key;
                              var subcat = entry.value;

                              final catData = subcat['tbl_category'];
                              String catName = catData is Map
                                  ? catData['category_name']
                                  : "N/A";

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
                                      catName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      subcat['subcategory_name'] ?? '',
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
                                              eid = subcat['subcategory_id'];
                                              subcatecontroller.text =
                                                  subcat['subcategory_name'] ??
                                                  '';
                                              _selectedValue =
                                                  subcat['category_id']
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
