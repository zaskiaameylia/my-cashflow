import 'package:flutter/material.dart';
// Nanti kita import halaman-halaman aslinya di sini
import 'dashboard_page.dart';
import 'add_transaction_sheet.dart';
import 'profile_page.dart';
import 'report_page.dart';
import 'analytics_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // Daftar halaman yang sudah disesuaikan agar pas 5 slot
  final List<Widget> _pages = [
    const DashboardPage(), // Index 0: Ikon List (Paling Kiri)
    const AnalyticsPage(), // Index 1: Ikon Pie Chart
    const SizedBox(),      // Index 2: Slot kosong buat tombol (+) tengah
    const ReportPage(),    // Index 3: Ikon Koran/Dokumen
    const ProfilePage(),   // Index 4: Ikon Profil (Paling Kanan)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FB), // Warna latar biru sangat muda
      body: _pages[_currentIndex],
      
      // Tombol Tambah (+) di tengah
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        backgroundColor: Colors.white,
        onPressed: () {
          // Aksi untuk membuka lembar Tambah Transaksi yang meluncur dari bawah
          showAddTransactionSheet(context);
        },
        child: const Icon(Icons.add, color: Colors.black, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      // Navigasi Bawah
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: const Color(0xFF81C7F5), // Warna biru dasar navigasi
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.list_alt),
                color: _currentIndex == 0 ? Colors.black : Colors.black54,
                onPressed: () => setState(() => _currentIndex = 0),
              ),
              IconButton(
                icon: const Icon(Icons.pie_chart_outline),
                color: _currentIndex == 1 ? Colors.black : Colors.black54,
                onPressed: () => setState(() => _currentIndex = 1),
              ),
              const SizedBox(width: 48), // Ruang kosong untuk melompati tombol FAB
              IconButton(
                icon: const Icon(Icons.newspaper),
                color: _currentIndex == 3 ? Colors.black : Colors.black54,
                onPressed: () => setState(() => _currentIndex = 3),
              ),
              IconButton(
                icon: const Icon(Icons.person_outline),
                color: _currentIndex == 4 ? Colors.black : Colors.black54,
                onPressed: () => setState(() => _currentIndex = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}