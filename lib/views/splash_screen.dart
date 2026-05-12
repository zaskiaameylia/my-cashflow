import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_page.dart';
import 'main_layout.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _expandController;
  late AnimationController _fadeController;
  late Animation<double> _expandedRadius; // Menggunakan animasi radius, bukan skala
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Controller untuk animasi lingkaran menyebar (expanding circle)
    // Durasinya kita percepat sedikit biar kerasa 'zep' gitu
    _expandController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    
    // 2. Controller untuk teks "MyCashflow" muncul pelan-pelan (fade in)
    _fadeController = AnimationController(duration: const Duration(milliseconds: 700), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    // Jalankan urutan animasi
    _jalankanAnimasi();
  }

  void _jalankanAnimasi() async {
    // Tahan 1 detik di awal (cuma nampilin lingkaran kecil)
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    // Mulai animasi lingkaran menyebar penuhi layar
    await _expandController.forward();
    if (!mounted) return;

    // Setelah layar full biru, munculkan teksnya
    await _fadeController.forward();
    if (!mounted) return;

    // Tahan bentar biar user bisa baca teksnya, baru pindah halaman
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainLayout()));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Hitung radius maksimal untuk menutupi seluruh layar (diagonal)
    final double maxRadius = MediaQuery.of(context).size.longestSide * 2;
    // Radius lingkaran awal kita set 60 (setengah dari 120)
    _expandedRadius = Tween<double>(begin: 60.0, end: maxRadius).animate(CurvedAnimation(parent: _expandController, curve: Curves.easeInOut));

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FB), // Layar awal warna biru muda
      body: Stack(
        alignment: Alignment.center,
        children: [
          // TAHAP 1 & 2: Lingkaran gradien yang menyebar
          // Kita pakai ClipPath untuk masking, jauh lebih web-friendly!
          AnimatedBuilder(
            animation: _expandedRadius,
            builder: (context, child) {
              return ClipPath(
                clipper: CircleExpandClipper(_expandedRadius.value), // Masking lingkaran yang membesar
                child: Container(
                  // Ini container full-screen yang isinya gradien, tidak di-scale
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF5AB3E8), Color(0xFF1B6BA3)],
                    ),
                  ),
                ),
              );
            },
          ),
          
          // TAHAP 3: Teks yang akan muncul belakangan
          FadeTransition(
            opacity: _fadeAnimation,
            child: const Text(
              "MyCashflow",
              style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'serif'),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Clipper untuk membuat masking lingkaran yang membesar
class CircleExpandClipper extends CustomClipper<Path> {
  final double radius;

  CircleExpandClipper(this.radius);

  @override
  Path getClip(Size size) {
    Path path = Path();
    // Gambar oval berbentuk lingkaran tepat di tengah-tengah layar
    Offset center = Offset(size.width / 2, size.height / 2);
    path.addOval(Rect.fromCircle(center: center, radius: radius));
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true; // Reclip setiap frame animasi
}