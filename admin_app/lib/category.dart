import 'package:admin_app/main.dart';
import 'package:flutter/material.dart';

class cate extends StatefulWidget {
  const cate({super.key});

  @override
  State<cate> createState() => _cateState();
}

class _cateState extends State<cate> {
  TextEditingController category_controller = TextEditingController();
  List<Map<String, dynamic>> categoryList = [];
  int eid = 0;

  /// 🎨 THEME
  final Color bg = const Color(0xFF0B0B0B);
  final Color card = const Color(0xFF171717);
  final Color orange = const Color(0xFFFF6A00);

  Future<void> insert() async {
    try {
      await supabase.from('tbl_category').insert({
        'category_name': category_controller.text,
      });

      category_controller.clear();
      fetchCategory();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Inserted Successfully")));
    } catch (e) {
      print(e);
    }
  }

  Future<void> updateCategory() async {
    try {
      await supabase
          .from('tbl_category')
          .update({'category_name': category_controller.text})
          .eq('category_id', eid);

      setState(() {
        eid = 0;
        category_controller.clear();
      });

      fetchCategory();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Updated Successfully")));
    } catch (e) {
      print(e);
    }
  }

  Future<void> fetchCategory() async {
    final response = await supabase.from('tbl_category').select();
    setState(() {
      categoryList = List<Map<String, dynamic>>.from(response);
    });
  }

  void deletedcategory(int id) async {
    await supabase.from('tbl_category').delete().eq('category_id', id);
    fetchCategory();
  }

  @override
  void initState() {
    super.initState();
    fetchCategory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      /// 🔝 APPBAR
      appBar: AppBar(
        backgroundColor: card,
        elevation: 0,
        title: Text(
          "Category Management",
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
                    "Add / Edit Category",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: category_controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter category name",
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
                        eid == 0 ? insert() : updateCategory();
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
                            "Category List",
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
                              DataColumn(label: Text("Category")),
                              DataColumn(label: Text("Actions")),
                            ],
                            rows: categoryList.asMap().entries.map((entry) {
                              int index = entry.key;
                              var category = entry.value;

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
                                      category['category_name'] ?? '',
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
                                              eid = category['category_id'];
                                              category_controller.text =
                                                  category['category_name'];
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
                                            deletedcategory(
                                              category['category_id'],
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
