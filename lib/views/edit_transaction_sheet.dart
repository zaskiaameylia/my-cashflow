import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Fungsi untuk memunculkan Form Edit
void showEditTransactionSheet(BuildContext context, Map<String, dynamic> initialData, String docId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFEAF4FB),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.90,
          child: EditTransactionForm(initialData: initialData, docId: docId),
        ),
      );
    },
  );
}

class EditTransactionForm extends StatefulWidget {
  final Map<String, dynamic> initialData;
  final String docId;

  const EditTransactionForm({super.key, required this.initialData, required this.docId});

  @override
  State<EditTransactionForm> createState() => _EditTransactionFormState();
}

class _EditTransactionFormState extends State<EditTransactionForm> {
  late bool isPengeluaran;
  late String amount;
  late String selectedCategory;
  
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _customCategoryController = TextEditingController();

  final List<Map<String, dynamic>> pengeluaranKategori = [
    {"icon": Icons.shopping_cart, "name": "Belanja"},
    {"icon": Icons.restaurant, "name": "Makan"},
    {"icon": Icons.directions_bus, "name": "Transport"},
    {"icon": Icons.menu_book, "name": "Edukasi"},
    {"icon": Icons.more_horiz, "name": "Lainnya"},
  ];

  final List<Map<String, dynamic>> pemasukanKategori = [
    {"icon": Icons.credit_card, "name": "Gaji"},
    {"icon": Icons.account_balance_wallet, "name": "Investasi"},
    {"icon": Icons.schedule, "name": "Paruh Waktu"},
    {"icon": Icons.card_giftcard, "name": "Bonus"},
    {"icon": Icons.more_horiz, "name": "Lainnya"},
  ];

  @override
  void initState() {
    super.initState();
    // Tarik data lama untuk ditampilkan di Form Edit
    isPengeluaran = widget.initialData['tipe'] == "Pengeluaran";
    amount = widget.initialData['nominal'].toString();
    _noteController.text = widget.initialData['keterangan'] ?? "";

    String oldCategory = widget.initialData['kategori'] ?? "";
    List<String> stdCategories = ["Belanja", "Makan", "Transport", "Edukasi", "Gaji", "Investasi", "Paruh Waktu", "Bonus"];

    if (stdCategories.contains(oldCategory)) {
      selectedCategory = oldCategory;
    } else {
      selectedCategory = "Lainnya";
      _customCategoryController.text = oldCategory;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  String formatNumber(String s) {
    if (s == "0") return "0";
    return s.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  void _onNumpadTap(String value) async {
    setState(() {
      if (value == "DEL") {
        if (amount.length > 1) {
          amount = amount.substring(0, amount.length - 1);
        } else {
          amount = "0";
        }
      } else if (value == "-" || value == "U") {
      } else if (value != "SEND") {
        if (amount == "0") {
          amount = value;
        } else {
          amount += value;
        }
      }
    });

    if (value == "SEND") {
      if (amount == "0" || amount.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nominal tidak boleh 0!")));
        return;
      }

      String finalCategory = selectedCategory;
      if (selectedCategory == "Lainnya") {
        finalCategory = _customCategoryController.text.trim().isNotEmpty ? _customCategoryController.text.trim() : "Lain-lain";
      }

      try {
        // UPDATE Data lama di Firebase
        await FirebaseFirestore.instance.collection('transactions').doc(widget.docId).update({
          "nominal": int.parse(amount),
          "tipe": isPengeluaran ? "Pengeluaran" : "Pemasukan",
          "kategori": finalCategory,
          "keterangan": _noteController.text.trim(),
          // Kita tidak update 'tanggal' supaya waktu aslinya tidak berubah
        });
        
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Transaksi berhasil diubah!")));
        }
      } catch (e) {
        print("Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> currentCategories = isPengeluaran ? pengeluaranKategori : pemasukanKategori;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey, fontSize: 16))),
              const Text("Edit Transaksi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(width: 60), // Spasi penyeimbang
            ],
          ),
        ),

        // Toggle Pengeluaran / Pemasukan
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          height: 40,
          decoration: BoxDecoration(border: Border.all(color: Colors.black87), borderRadius: BorderRadius.circular(5)),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() { isPengeluaran = true; selectedCategory = "Belanja"; }),
                  child: Container(
                    color: isPengeluaran ? Colors.black : Colors.transparent,
                    alignment: Alignment.center,
                    child: Text("Pengeluaran", style: TextStyle(color: isPengeluaran ? Colors.white : Colors.black)),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() { isPengeluaran = false; selectedCategory = "Gaji"; }),
                  child: Container(
                    color: !isPengeluaran ? Colors.black : Colors.transparent,
                    alignment: Alignment.center,
                    child: Text("Pemasukan", style: TextStyle(color: !isPengeluaran ? Colors.white : Colors.black)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),

        // Grid Kategori
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 15),
            itemCount: currentCategories.length,
            itemBuilder: (context, index) {
              bool isSelected = selectedCategory == currentCategories[index]["name"];
              return GestureDetector(
                onTap: () => setState(() => selectedCategory = currentCategories[index]["name"]),
                child: Column(
                  children: [
                    Container(
                      height: 50, width: 50,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue.withOpacity(0.2) : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: isSelected ? Colors.blue : Colors.black12, width: isSelected ? 2 : 1),
                      ),
                      child: Icon(currentCategories[index]["icon"], color: isSelected ? Colors.blue : Colors.black87),
                    ),
                    const SizedBox(height: 5),
                    Text(currentCategories[index]["name"], style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.blue : Colors.black), overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            },
          ),
        ),

        if (selectedCategory == "Lainnya")
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
            child: TextField(
              controller: _customCategoryController,
              decoration: InputDecoration(
                hintText: "Ketik nama kategori baru...", prefixIcon: const Icon(Icons.category, color: Colors.grey), filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.blue)),
              ),
            ),
          ),

        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
          child: TextField(
            controller: _noteController,
            decoration: InputDecoration(
              hintText: "Tambah keterangan (opsional)...", prefixIcon: const Icon(Icons.edit_note, color: Colors.grey), filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.blue)),
            ),
          ),
        ),

        // Numpad Area
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            children: [
              Align(alignment: Alignment.centerRight, child: Text("Rp ${formatNumber(amount)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400))),
              const SizedBox(height: 15),
              GridView.count(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 4, childAspectRatio: 1.8, mainAxisSpacing: 10, crossAxisSpacing: 10,
                children: [
                  _buildNumpadBtn("1"), _buildNumpadBtn("2"), _buildNumpadBtn("3"), _buildNumpadBtn("-", color: const Color(0xFFD9F2FF)),
                  _buildNumpadBtn("4"), _buildNumpadBtn("5"), _buildNumpadBtn("6"), _buildNumpadBtn("U", icon: Icons.keyboard_return, color: const Color(0xFFD9F2FF)),
                  _buildNumpadBtn("7"), _buildNumpadBtn("8"), _buildNumpadBtn("9"), _buildNumpadBtn("DEL", icon: Icons.backspace, color: const Color(0xFFEAF4FB), iconColor: Colors.red),
                  _buildNumpadBtn(","), _buildNumpadBtn("0"), _buildNumpadBtn("."), _buildNumpadBtn("SEND", icon: Icons.check, color: Colors.blue.shade100, iconColor: Colors.blue.shade800), // Icon ganti jadi centang simpan
                ],
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _buildNumpadBtn(String value, {IconData? icon, Color color = const Color(0xFFF5F7F9), Color iconColor = Colors.black}) {
    return InkWell(
      onTap: () => _onNumpadTap(value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Center(child: icon != null ? Icon(icon, color: iconColor) : Text(value, style: const TextStyle(fontSize: 20))),
      ),
    );
  }
}