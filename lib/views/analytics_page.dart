import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String dropdownValue = 'Pemasukan';
  int selectedTab = 0;

  String formatCurrency(int value) {
    return value.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  IconData getIcon(String category) {
    switch (category) {
      case "Belanja": return Icons.shopping_cart;
      case "Makan": return Icons.restaurant;
      case "Transportasi": return Icons.directions_bus;
      case "Pendidikan": return Icons.menu_book;
      case "Gaji": return Icons.credit_card;
      case "Investasi": return Icons.account_balance_wallet;
      case "Paruh Waktu": return Icons.schedule;
      case "Bonus": return Icons.card_giftcard;
      default: return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 15, bottom: 25),
            color: const Color(0xFFEAF4FB),
            child: Column(
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: dropdownValue,
                    icon: const Padding(padding: EdgeInsets.only(left: 8.0), child: Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 20)),
                    style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w600),
                    items: <String>['Pemasukan', 'Pengeluaran'].map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (String? newValue) => setState(() => dropdownValue = newValue!),
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  height: 35,
                  decoration: BoxDecoration(border: Border.all(color: Colors.black87, width: 1), borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    children: [
                      _buildTab(0, "Pekan"),
                      Container(width: 1, color: Colors.black87),
                      _buildTab(1, "Bulan"),
                      Container(width: 1, color: Colors.black87),
                      _buildTab(2, "Tahun"),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Container(
              color: Colors.white,
              width: double.infinity,
              child: StreamBuilder<QuerySnapshot>(
                // <--- Filter userId ditambahkan di sini
                stream: FirebaseFirestore.instance
                    .collection('transactions')
                    .where("userId", isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                    .orderBy('tanggal', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                  DateTime now = DateTime.now();
                  List<Map<String, dynamic>> filteredData = [];

                  if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    for (var doc in snapshot.data!.docs) {
                      var data = doc.data() as Map<String, dynamic>;
                      String tipe = data['tipe'] ?? 'Pengeluaran';
                      if (tipe != dropdownValue) continue;

                      Timestamp? ts = data['tanggal'] as Timestamp?;
                      if (ts == null) continue;
                      DateTime txDate = ts.toDate();

                      bool isInclude = false;
                      if (selectedTab == 0) {
                        if (now.difference(txDate).inDays <= 7) isInclude = true;
                      } else if (selectedTab == 1) {
                        if (txDate.month == now.month && txDate.year == now.year) isInclude = true;
                      } else if (selectedTab == 2) {
                        if (txDate.year == now.year) isInclude = true;
                      }

                      if (isInclude) filteredData.add(data);
                    }
                  }

                  String judulPeriode = "";
                  String subJudulPeriode = "";
                  List<String> namaBulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];

                  if (selectedTab == 0) {
                    judulPeriode = "7 Hari Terakhir";
                    DateTime tujuhHariLalu = now.subtract(const Duration(days: 7));
                    subJudulPeriode = "${tujuhHariLalu.day} ${namaBulan[tujuhHariLalu.month - 1]} - ${now.day} ${namaBulan[now.month - 1]}";
                  } else if (selectedTab == 1) {
                    judulPeriode = "Bulan Ini";
                    subJudulPeriode = "${namaBulan[now.month - 1]} ${now.year}";
                  } else {
                    judulPeriode = "Tahun Ini";
                    subJudulPeriode = "${now.year}";
                  }

                  return Column(
                    children: [
                      const SizedBox(height: 25),
                      Text(judulPeriode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                      const SizedBox(height: 5),
                      Text(subJudulPeriode, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                      const SizedBox(height: 25),
                      Expanded(
                        child: filteredData.isEmpty
                            ? const Center(child: Text("Tidak ada transaksi di periode ini.", style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                                itemCount: filteredData.length,
                                itemBuilder: (context, index) {
                                  var item = filteredData[index];
                                  String kategori = item['kategori'] ?? "Lainnya";
                                  int nominal = item['nominal'] ?? 0;
                                  Color txtColor = dropdownValue == "Pemasukan" ? Colors.green.shade600 : Colors.red.shade600;
                                  String prefix = dropdownValue == "Pemasukan" ? "+ " : "- ";

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 25),
                                    child: Column(
                                      children: [
                                        if (index == 0) Divider(color: Colors.grey.shade300, thickness: 1.5),
                                        const SizedBox(height: 15),
                                        Row(
                                          children: [
                                            Container(
                                              width: 55, height: 55,
                                              decoration: BoxDecoration(color: const Color(0xFFEAF4FB), shape: BoxShape.circle, border: Border.all(color: Colors.blue.withOpacity(0.15), width: 2)),
                                              child: Icon(getIcon(kategori), size: 30, color: Colors.black87),
                                            ),
                                            const SizedBox(width: 15),
                                            Expanded(
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                                decoration: BoxDecoration(color: const Color(0xFFEAF4FB), borderRadius: BorderRadius.circular(30)),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(kategori, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                                    Text("$prefix${formatCurrency(nominal)},00", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: txtColor)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 15),
                                        Divider(color: Colors.grey.shade300, thickness: 1.5),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      )
                    ],
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title) {
    bool isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          color: isSelected ? Colors.black : Colors.transparent,
          alignment: Alignment.center,
          child: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 13, fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal)),
        ),
      ),
    );
  }
}