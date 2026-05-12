import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

void showAddTransactionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFEAF4FB),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        // Padding ini bikin form ikut naik saat keyboard HP muncul
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.90, // Ditinggikan sedikit biar muat
          child: const AddTransactionForm(),
        ),
      );
    },
  );
}

class AddTransactionForm extends StatefulWidget {
  const AddTransactionForm({super.key});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  bool isPengeluaran = true;
  String amount = "0";
  String selectedCategory = "Belanja";
  
  // Controller untuk Keterangan dan Kategori Kustom
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _customCategoryController = TextEditingController();

  // Tambah opsi "Lainnya" di urutan ke-5
  final List<Map<String, dynamic>> pengeluaranKategori = [
    {"icon": Icons.shopping_cart, "name": "Belanja"},
    {"icon": Icons.restaurant, "name": "Makan"},
    {"icon": Icons.directions_bus, "name": "Transport"}, // Disingkat biar rapi
    {"icon": Icons.menu_book, "name": "Edukasi"},        // Disingkat
    {"icon": Icons.more_horiz, "name": "Lainnya"},       // <--- Opsi Baru
  ];

  final List<Map<String, dynamic>> pemasukanKategori = [
    {"icon": Icons.credit_card, "name": "Gaji"},
    {"icon": Icons.account_balance_wallet, "name": "Investasi"},
    {"icon": Icons.schedule, "name": "Paruh Waktu"},
    {"icon": Icons.card_giftcard, "name": "Bonus"},
    {"icon": Icons.more_horiz, "name": "Lainnya"},       // <--- Opsi Baru
  ];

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
        // Abaikan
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nominal tidak boleh 0!")),
        );
        return;
      }

      // Logika Penentuan Nama Kategori
      String finalCategory = selectedCategory;
      if (selectedCategory == "Lainnya") {
        if (_customCategoryController.text.trim().isNotEmpty) {
          finalCategory = _customCategoryController.text.trim(); // Ambil dari ketikan user
        } else {
          finalCategory = "Lain-lain"; // Default kalau user lupa ngetik
        }
      }

      try {
        await FirebaseFirestore.instance.collection('transactions').add({
          "userId": FirebaseAuth.instance.currentUser?.uid,
          "nominal": int.parse(amount),
          "tipe": isPengeluaran ? "Pengeluaran" : "Pemasukan",
          "kategori": finalCategory, // <--- Kategori yang udah difilter
          "keterangan": _noteController.text.trim(),
          "tanggal": FieldValue.serverTimestamp(),
        });
        
        if (context.mounted) Navigator.pop(context); 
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
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batalkan", style: TextStyle(color: Colors.grey, fontSize: 16)),
              ),
              const Text("Tambahkan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(width: 80),
            ],
          ),
        ),

        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black87),
            borderRadius: BorderRadius.circular(5),
          ),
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

        // GRID KATEGORI
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 15,
            ),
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
                    Text(
                      currentCategories[index]["name"], 
                      style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.blue : Colors.black), 
                      overflow: TextOverflow.ellipsis
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // KOLOM INPUT KATEGORI KUSTOM (Muncul otomatis kalau klik "Lainnya")
        if (selectedCategory == "Lainnya")
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
            child: TextField(
              controller: _customCategoryController,
              decoration: InputDecoration(
                hintText: "Ketik nama kategori baru...",
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                prefixIcon: const Icon(Icons.category, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.blue)),
              ),
            ),
          ),

        // KOLOM INPUT KETERANGAN
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
          child: TextField(
            controller: _noteController,
            decoration: InputDecoration(
              hintText: "Tambah keterangan (opsional)...",
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              prefixIcon: const Icon(Icons.edit_note, color: Colors.grey),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.blue)),
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Text("Rp ${formatNumber(amount)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w400)),
              ),
              const SizedBox(height: 15),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                childAspectRatio: 1.8,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  _buildNumpadBtn("1"), _buildNumpadBtn("2"), _buildNumpadBtn("3"), _buildNumpadBtn("-", color: const Color(0xFFD9F2FF)),
                  _buildNumpadBtn("4"), _buildNumpadBtn("5"), _buildNumpadBtn("6"), _buildNumpadBtn("U", icon: Icons.keyboard_return, color: const Color(0xFFD9F2FF)),
                  _buildNumpadBtn("7"), _buildNumpadBtn("8"), _buildNumpadBtn("9"), _buildNumpadBtn("DEL", icon: Icons.backspace, color: const Color(0xFFEAF4FB), iconColor: Colors.red),
                  _buildNumpadBtn(","), _buildNumpadBtn("0"), _buildNumpadBtn("."), _buildNumpadBtn("SEND", icon: Icons.send, color: const Color(0xFFEAF4FB), iconColor: Colors.indigo),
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
        child: Center(
          child: icon != null ? Icon(icon, color: iconColor) : Text(value, style: const TextStyle(fontSize: 20)),
        ),
      ),
    );
  }
}