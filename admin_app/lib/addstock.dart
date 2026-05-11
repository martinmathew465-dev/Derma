import 'package:admin_app/addpro.dart';
import 'package:flutter/material.dart';

class Stock extends StatefulWidget {
  const Stock({super.key, required this.pid, Object? productId});

  final int pid;

  @override
  State<Stock> createState() => _StockState();
}

class _StockState extends State<Stock> {
  final TextEditingController _stockcount = TextEditingController();

  List<Map<String, dynamic>> stockList = [];
  int eid = 0;

  @override
  void initState() {
    super.initState();
    fetchStock();
  }

  Future<void> fetchStock() async {
    final response = await supabase.from('tbl_stock').select();

    setState(() {
      stockList = List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> insertOrUpdate() async {
    final stockCount = int.tryParse(_stockcount.text.trim()) ?? 0;

    if (eid == 0) {
      await supabase.from('tbl_stock').insert({
        'product_id': widget.pid,
        'stock_count': stockCount,
      });
    } else {
      await supabase
          .from('tbl_stock')
          .update({'stock_count': stockCount})
          .eq('stock_id', eid);
    }

    _stockcount.clear();
    eid = 0;
    fetchStock();
  }

  Future<void> deleteStock(int id) async {
    await supabase.from('tbl_stock').delete().eq('stock_id', id);
    fetchStock();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),

      appBar: AppBar(
        title: const Text("Stock Management"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.orangeAccent,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Manage Stock",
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
                    "Stock Count",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: _stockcount,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Enter stock count",
                      hintStyle: const TextStyle(color: Colors.white54),
                      enabledBorder: OutlineInputBorder(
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
                      onPressed: insertOrUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        eid == 0 ? "Add Stock" : "Update Stock",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Stock List",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.orangeAccent,
              ),
            ),

            const SizedBox(height: 10),

            /// LIST
            Expanded(
              child: stockList.isEmpty
                  ? const Center(
                      child: Text(
                        "No stock available",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: stockList.length,
                      itemBuilder: (context, index) {
                        final stock = stockList[index];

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
                                "Stock: ${stock['stock_count']}",
                                style: const TextStyle(color: Colors.white),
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
                                        eid = stock['stock_id'];
                                        _stockcount.text = stock['stock_count']
                                            .toString();
                                      });
                                    },
                                  ),

                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      deleteStock(stock['stock_id']);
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
