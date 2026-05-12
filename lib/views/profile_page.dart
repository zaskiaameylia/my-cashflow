import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Fungsi Log Out Asli
  void _handleLogout(BuildContext context) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Log Out"),
        content: const Text("Apakah Anda yakin ingin keluar dari akun ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("Keluar", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    }
  }

  // Fungsi Pindah Halaman & Refresh Nama saat kembali
  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page)).then((_) {
      // Saat user kembali dari halaman Settings, refresh halaman profil (buat update nama)
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    final String userName = currentUser?.displayName ?? "Pengguna Baru";
    final String userEmail = currentUser?.email ?? "Belum ada email terkait";

    return SafeArea(
      child: Container(
        color: const Color(0xFFEAF4FB),
        child: Column(
          children: [
            const SizedBox(height: 30),
            // Header Akun
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Row(
                children: [
                  const Icon(Icons.account_circle_outlined, size: 65, color: Colors.black87),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(userEmail, style: TextStyle(fontSize: 13, color: Colors.grey.shade700), overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Card Pertama (Recommend to friends)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: InkWell(
                onTap: () => _navigateTo(context, const RecommendPage()),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                  child: Row(
                    children: const [
                      Icon(Icons.workspace_premium, color: Colors.amber, size: 28),
                      SizedBox(width: 15),
                      Text("Recommend to friends", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Card Menu Utama
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
                child: Column(
                  children: [
                    // Ganti yang double jadi Beri Rating
                    _buildMenuItem(context, Icons.star_border_outlined, "Beri Rating Aplikasi", const RatingPage()),
                    _buildDivider(),
                    _buildMenuItem(context, Icons.block_outlined, "Block Ads", const BlockAdsPage()),
                    _buildDivider(),
                    _buildMenuItem(context, Icons.settings_outlined, "Settings", const SettingsPage()),
                    _buildDivider(),
                    _buildMenuItem(context, Icons.grid_view, "Our Other Apps", const OtherAppsPage(), isLast: true),
                  ],
                ),
              ),
            ),
            
            const Spacer(),
            
            // Tombol LOG OUT
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _handleLogout(context),
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  label: const Text("Log Out", style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, Widget targetPage, {bool isLast = false}) {
    return InkWell(
      onTap: () => _navigateTo(context, targetPage),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: Colors.black87, size: 24),
            const SizedBox(width: 15),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400)),
            const Spacer(),
            Icon(Icons.chevron_right, color: Colors.grey.shade400)
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Divider(color: Colors.grey.shade200, height: 1),
    );
  }
}

// ============================================================================
// KUMPULAN HALAMAN SUB-MENU DINAMIS
// ============================================================================

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isNotifOn = true;
  String _currentLang = "Indonesia";

  // Fungsi Ganti Nama
  void _editNameDialog() {
    TextEditingController nameCtrl = TextEditingController(text: FirebaseAuth.instance.currentUser?.displayName);
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Ubah Nama Akun", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                hintText: "Ketik nama baru...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
              ElevatedButton(
                onPressed: isSaving ? null : () async {
                  setStateDialog(() => isSaving = true);
                  await FirebaseAuth.instance.currentUser?.updateDisplayName(nameCtrl.text.trim());
                  if (context.mounted) {
                    Navigator.pop(context); // Tutup Dialog
                    setState(() {}); // Refresh halaman Settings
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nama berhasil diperbarui!")));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: isSaving ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text("Simpan", style: TextStyle(color: Colors.white)),
              )
            ],
          );
        }
      ),
    );
  }

  // Fungsi Ganti Bahasa
  void _showLanguageBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Pilih Bahasa", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              ListTile(
                title: const Text("Indonesia"),
                trailing: _currentLang == "Indonesia" ? const Icon(Icons.check_circle, color: Colors.blue) : null,
                onTap: () {
                  setState(() => _currentLang = "Indonesia");
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text("English (US)"),
                trailing: _currentLang == "English (US)" ? const Icon(Icons.check_circle, color: Colors.blue) : null,
                onTap: () {
                  setState(() => _currentLang = "English (US)");
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      }
    );
  }

  // Fungsi Mock PIN
  void _showSecurityDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Keamanan & PIN"),
        content: const Text("Fitur Fingerprint dan Face ID aktif. Perangkat Anda sudah aman."),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tutup"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FD),
      appBar: AppBar(title: const Text("Settings"), backgroundColor: const Color(0xFFEAF4FB), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Profil Section
          ListTile(
            tileColor: Colors.white,
            leading: const Icon(Icons.person_outline, color: Colors.blue),
            title: const Text("Ganti Nama Akun", style: TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text(FirebaseAuth.instance.currentUser?.displayName ?? "Belum ada nama", style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            trailing: const Icon(Icons.edit, size: 20, color: Colors.grey),
            // ---> INI BAGIAN YANG AKU PERBAIKI <---
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10), 
              side: BorderSide(color: Colors.grey.shade200) 
            ),
            onTap: _editNameDialog,
          ),
          const SizedBox(height: 15),

          // Toggles & Options
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: const Text("Notifikasi"),
                  trailing: Switch(
                    value: _isNotifOn, 
                    activeColor: Colors.blue,
                    onChanged: (val) => setState(() => _isNotifOn = val)
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text("Bahasa"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_currentLang, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(width: 5),
                      const Icon(Icons.chevron_right, color: Colors.grey),
                    ],
                  ),
                  onTap: _showLanguageBottomSheet,
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text("Keamanan & PIN"),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: _showSecurityDialog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Halaman-halaman Statis Lainnya
class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FD),
      appBar: AppBar(title: const Text("Recommend to Friends"), backgroundColor: const Color(0xFFEAF4FB), elevation: 0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.share, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text("Bagikan MyCashflow ke Temanmu!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Dapatkan fitur premium gratis dengan mengundang teman.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {}, icon: const Icon(Icons.link, color: Colors.white), label: const Text("Salin Link Undangan", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
            )
          ],
        ),
      ),
    );
  }
}

class RatingPage extends StatelessWidget {
  const RatingPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FD),
      appBar: AppBar(title: const Text("Beri Rating"), backgroundColor: const Color(0xFFEAF4FB), elevation: 0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) => const Icon(Icons.star, color: Colors.amber, size: 45)),
            ),
            const SizedBox(height: 20),
            const Text("Suka dengan MyCashflow?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Beri kami 5 bintang di Play Store\nuntuk mendukung developer!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class BlockAdsPage extends StatelessWidget {
  const BlockAdsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FD),
      appBar: AppBar(title: const Text("Block Ads"), backgroundColor: const Color(0xFFEAF4FB), elevation: 0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.do_not_disturb_alt, size: 80, color: Colors.redAccent),
            const SizedBox(height: 20),
            const Text("Hilangkan Iklan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Nikmati pengalaman mencatat keuangan\ntanpa gangguan selamanya.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15)),
              child: const Text("Upgrade Premium - Rp 15.000/bln", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}

class OtherAppsPage extends StatelessWidget {
  const OtherAppsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F8FD),
      appBar: AppBar(title: const Text("Our Other Apps"), backgroundColor: const Color(0xFFEAF4FB), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text("Proyek Lainnya dari Developer", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          _buildAppCard(Icons.checkroom, "MyOOTD Minimalist", "Planner outfit untuk gaya oversize & imut."),
          const SizedBox(height: 12),
          _buildAppCard(Icons.extension, "Twin Chambers", "Game puzzle co-op 2D detektif vs hacker."),
        ],
      ),
    );
  }

  Widget _buildAppCard(IconData icon, String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFEAF4FB), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: Colors.blue, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 3),
                Text(desc, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEAF4FB), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12)),
            child: const Text("Install", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
          )
        ],
      ),
    );
  }
}