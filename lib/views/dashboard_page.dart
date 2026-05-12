import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; 
import 'edit_transaction_sheet.dart'; 

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String formatCurrency(int value) {
    return value.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
  }

  IconData getIcon(String category) {
    switch (category) {
      case "Belanja": return Icons.shopping_bag_outlined;
      case "Makan": return Icons.restaurant_outlined;
      case "Transportasi": return Icons.directions_bus_outlined;
      case "Pendidikan": return Icons.menu_book_outlined;
      case "Gaji": return Icons.account_balance_wallet_outlined;
      case "Investasi": return Icons.trending_up;
      case "Paruh Waktu": return Icons.schedule;
      case "Bonus": return Icons.card_giftcard;
      default: return Icons.category_outlined;
    }
  }

  // Fungsi Menghapus Data
  void _deleteTransaction(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Transaksi", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Yakin ingin menghapus riwayat ini? Data yang dihapus tidak bisa dikembalikan."),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50, elevation: 0),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('transactions').doc(docId).delete();
              if (context.mounted) {
                Navigator.pop(context); 
                Navigator.pop(context); 
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Transaksi berhasil dihapus!")));
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Pop-up Detail
  void _showTransactionDetail(BuildContext context, Map<String, dynamic> data, String docId, IconData icon, Color amountColor, String formattedDate) {
    String kategori = data['kategori'] ?? "Lainnya";
    String keterangan = data['keterangan'] ?? "";
    int nominal = data['nominal'] ?? 0;
    String tipe = data['tipe'] ?? "Pengeluaran";
    String prefix = tipe == "Pemasukan" ? "+ Rp " : "- Rp ";

    showModalBottomSheet(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 50, height: 5, margin: const EdgeInsets.only(bottom: 25), decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
              Container(height: 70, width: 70, decoration: BoxDecoration(color: amountColor.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, size: 35, color: amountColor)),
              const SizedBox(height: 15),
              Text(kategori, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 5),
              Text("$prefix${formatCurrency(nominal)}", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: amountColor)),
              const SizedBox(height: 25),
              Divider(color: Colors.grey.shade200, thickness: 1.5),
              const SizedBox(height: 20),
              
              _buildDetailRow("Status", "Berhasil", isStatus: true),
              _buildDetailRow("Tipe Transaksi", tipe),
              _buildDetailRow("Waktu", formattedDate),
              _buildDetailRow("Catatan", keterangan.isEmpty ? "-" : keterangan),
              
              const SizedBox(height: 35),
              
              // TOMBOL EDIT & HAPUS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _deleteTransaction(context, docId),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(color: Colors.red.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text("Hapus", style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); 
                        showEditTransactionSheet(context, data, docId); 
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: const Color(0xFF1B6BA3),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: const Text("Edit", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      }
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(width: 20),
          Expanded(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isStatus ? Colors.green.shade600 : Colors.black87))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: const Color(0xFFF4F9FD), // Latar belakang abu-abu kebiruan yang sangat soft
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('transactions')
              .where("userId", isEqualTo: FirebaseAuth.instance.currentUser?.uid) 
              .orderBy('tanggal', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return const Center(child: Text("Error memuat data"));

            int totalPemasukan = 0;
            int totalPengeluaran = 0;

            if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
              for (var doc in snapshot.data!.docs) {
                var data = doc.data() as Map<String, dynamic>;
                if (data['tipe'] == "Pemasukan") {
                  totalPemasukan += (data['nominal'] ?? 0) as int;
                } else {
                  totalPengeluaran += (data['nominal'] ?? 0) as int;
                }
              }
            }

            int saldo = totalPemasukan - totalPengeluaran;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPremiumHeader(context, saldo, totalPemasukan, totalPengeluaran),
                const SizedBox(height: 25),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 25),
                  child: Text("Riwayat Transaksi", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey.shade300),
                              const SizedBox(height: 10),
                              Text("Belum ada transaksi,\nyuk catat keuanganmu!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            var doc = snapshot.data!.docs[index];
                            String docId = doc.id; 
                            var data = doc.data() as Map<String, dynamic>;
                            
                            String kategori = data['kategori'] ?? "Lainnya";
                            String keterangan = data['keterangan'] ?? "";
                            int nominal = data['nominal'] ?? 0;
                            String tipe = data['tipe'] ?? "Pengeluaran";
                            
                            String formattedDate = "";
                            if (data['tanggal'] != null) {
                              DateTime dt = (data['tanggal'] as Timestamp).toDate();
                              formattedDate = DateFormat('dd MMM yyyy • HH:mm').format(dt);
                            }
                            
                            Color amountColor = tipe == "Pemasukan" ? Colors.green.shade600 : Colors.red.shade500;
                            String prefix = tipe == "Pemasukan" ? "+ Rp " : "- Rp ";

                            return _buildTransactionItem(
                              context, getIcon(kategori), kategori, keterangan, formattedDate, "$prefix${formatCurrency(nominal)}", amountColor, data, docId
                            );
                          },
                        ),
                )
              ],
            );
          },
        ),
      ),
    );
  }

  // DESAIN HEADER BARU: KARTU PREMIUM
  Widget _buildPremiumHeader(BuildContext context, int saldo, int pemasukan, int pengeluaran) {
    String namaUser = FirebaseAuth.instance.currentUser?.displayName ?? "Pengguna";
    // Ambil kata pertama saja dari nama
    String namaDepan = namaUser.split(' ')[0]; 

    return Container(
      padding: const EdgeInsets.only(top: 20, left: 25, right: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sapaan Personal
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.person, color: Colors.blue),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Halo, $namaDepan 👋", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  Text("Selamat datang kembali!", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          
          // Kartu Gradien Saldo
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1B6BA3), Color(0xFF5AB3E8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(color: const Color(0xFF1B6BA3).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Saldo", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                const SizedBox(height: 5),
                Text("Rp ${formatCurrency(saldo)}", style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1)),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSubCardItem(Icons.arrow_downward, "Pemasukan", "Rp ${formatCurrency(pemasukan)}", Colors.greenAccent),
                    Container(height: 35, width: 1, color: Colors.white30), // Garis pembatas tengah
                    _buildSubCardItem(Icons.arrow_upward, "Pengeluaran", "Rp ${formatCurrency(pengeluaran)}", Colors.redAccent.shade100),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubCardItem(IconData icon, String title, String amount, Color iconColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            const SizedBox(height: 2),
            Text(amount, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  // DESAIN ITEM TRANSAKSI BARU
  Widget _buildTransactionItem(BuildContext context, IconData icon, String title, String subtitle, String dateStr, String amount, Color amountColor, Map<String, dynamic> rawData, String docId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: InkWell( 
        onTap: () => _showTransactionDetail(context, rawData, docId, icon, amountColor, dateStr), 
        borderRadius: BorderRadius.circular(20), 
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 55, width: 55, 
                decoration: BoxDecoration(color: amountColor.withOpacity(0.1), borderRadius: BorderRadius.circular(15)), 
                child: Icon(icon, color: amountColor, size: 28)
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500), overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 4),
                    Text(dateStr, style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Text(amount, style: TextStyle(fontSize: 15, color: amountColor, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}