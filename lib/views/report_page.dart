import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart'; // <--- Import alat grafiknya

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  String formatCurrencyCompact(double value) {
    return NumberFormat.compact(locale: 'id_ID').format(value);
  }

  String formatCurrencyFull(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: const Color(0xFFF2F8FD), // Background biru muda
        child: Column(
          children: [
            // Header Laporan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              color: Colors.white,
              child: const Center(
                child: Text("Laporan Keuangan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ),
            ),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('transactions')
                    .where("userId", isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                    .orderBy('tanggal', descending: false) // Urutkan dari yang lama ke baru untuk grafik
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red))),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text("Belum ada data untuk dianalisis.", style: TextStyle(color: Colors.grey)),
                    );
                  }

                  // 1. Olah Data dari Firebase
                  Map<String, Map<String, double>> monthlyData = {};
                  List<String> monthKeys = []; // Menyimpan urutan bulan
                  List<String> namaBulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];

                  for (var doc in snapshot.data!.docs) {
                    var data = doc.data() as Map<String, dynamic>;
                    Timestamp? ts = data['tanggal'] as Timestamp?;
                    if (ts == null) continue;

                    DateTime date = ts.toDate();
                    String monthKey = namaBulan[date.month - 1];
                    double nominal = (data['nominal'] ?? 0).toDouble();
                    String tipe = data['tipe'] ?? "Pengeluaran";

                    if (!monthlyData.containsKey(monthKey)) {
                      monthlyData[monthKey] = {"Pemasukan": 0, "Pengeluaran": 0};
                      monthKeys.add(monthKey); // Simpan nama bulan ke daftar urutan
                    }

                    if (tipe == "Pemasukan") {
                      monthlyData[monthKey]!["Pemasukan"] = monthlyData[monthKey]!["Pemasukan"]! + nominal;
                    } else {
                      monthlyData[monthKey]!["Pengeluaran"] = monthlyData[monthKey]!["Pengeluaran"]! + nominal;
                    }
                  }

                  // Ambil maksimal 6 bulan terakhir biar grafik nggak kepenuhan
                  if (monthKeys.length > 6) {
                    monthKeys = monthKeys.sublist(monthKeys.length - 6);
                  }

                  // Cari nilai tertinggi untuk batas atas Y-Axis
                  double maxY = 0;
                  for (String key in monthKeys) {
                    double inAmt = monthlyData[key]!["Pemasukan"]!;
                    double outAmt = monthlyData[key]!["Pengeluaran"]!;
                    if (inAmt > maxY) maxY = inAmt;
                    if (outAmt > maxY) maxY = outAmt;
                  }

                  // 2. Buat Tampilan
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Kartu Grafik
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Analisis Arus Kas", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                // Legend (Keterangan Warna)
                                Row(
                                  children: [
                                    Container(width: 12, height: 12, color: Colors.green.shade400),
                                    const SizedBox(width: 5),
                                    const Text("Masuk", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                    const SizedBox(width: 15),
                                    Container(width: 12, height: 12, color: Colors.red.shade400),
                                    const SizedBox(width: 5),
                                    const Text("Keluar", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                                const SizedBox(height: 30),
                                // AREA GRAFIK BARCHART
                                SizedBox(
                                  height: 250,
                                  child: BarChart(
                                    BarChartData(
                                      alignment: BarChartAlignment.spaceAround,
                                      maxY: maxY * 1.2, // Tambah ruang 20% di atas grafik
                                      barTouchData: BarTouchData(
                                        touchTooltipData: BarTouchTooltipData(
                                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                            String tipe = rodIndex == 0 ? "Pemasukan\n" : "Pengeluaran\n";
                                            return BarTooltipItem(
                                              tipe + formatCurrencyFull(rod.toY),
                                              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                            );
                                          },
                                        ),
                                      ),
                                      titlesData: FlTitlesData(
                                        show: true,
                                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // Y-Axis disembunyikan biar rapi
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (value, meta) {
                                              if (value.toInt() >= 0 && value.toInt() < monthKeys.length) {
                                                return Padding(
                                                  padding: const EdgeInsets.only(top: 10),
                                                  child: Text(
                                                    monthKeys[value.toInt()],
                                                    style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
                                                  ),
                                                );
                                              }
                                              return const SizedBox();
                                            },
                                          ),
                                        ),
                                      ),
                                      borderData: FlBorderData(show: false), // Hilangkan garis pinggir grafik
                                      gridData: FlGridData(
                                        show: true, 
                                        drawVerticalLine: false, 
                                        horizontalInterval: maxY == 0 ? 1 : maxY / 4,
                                        getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                                      ),
                                      barGroups: List.generate(monthKeys.length, (index) {
                                        String key = monthKeys[index];
                                        return BarChartGroupData(
                                          x: index,
                                          barRods: [
                                            // Batang Pemasukan (Hijau)
                                            BarChartRodData(
                                              toY: monthlyData[key]!["Pemasukan"]!,
                                              color: Colors.green.shade400,
                                              width: 15,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            // Batang Pengeluaran (Merah)
                                            BarChartRodData(
                                              toY: monthlyData[key]!["Pengeluaran"]!,
                                              color: Colors.red.shade400,
                                              width: 15,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ],
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          
                          // Rincian List di Bawah Grafik
                          const Text("Rincian per Bulan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 15),
                          ...monthKeys.reversed.map((key) {
                            double inAmt = monthlyData[key]!["Pemasukan"]!;
                            double outAmt = monthlyData[key]!["Pengeluaran"]!;
                            double balAmt = inAmt - outAmt;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 15),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("Bulan $key", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      Text(
                                        formatCurrencyFull(balAmt), 
                                        style: TextStyle(fontWeight: FontWeight.bold, color: balAmt >= 0 ? Colors.blue : Colors.orange)
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Pemasukan", style: TextStyle(color: Colors.grey, fontSize: 13)),
                                      Text(formatCurrencyFull(inAmt), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600, fontSize: 13)),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text("Pengeluaran", style: TextStyle(color: Colors.grey, fontSize: 13)),
                                      Text(formatCurrencyFull(outAmt), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 13)),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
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