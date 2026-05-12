import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _isLoading = false;
  bool _isLogin = false; // Default ke Sign Up sesuai gambar

  void _submitAuth() async {
    // Validasi input
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty || (!_isLogin && _nameController.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Harap isi semua kolom dengan benar!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isLogin) {
        // Proses Sign In (Masuk)
        await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        // Proses Sign Up (Daftar)
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        
        // Simpan Nama ke Profil Firebase
        await userCredential.user?.updateDisplayName(_nameController.text.trim());
      }
      
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainLayout()));
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Terjadi kesalahan autentikasi")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Desain kolom input yang konsisten
  Widget _buildTextField(String hint, TextEditingController controller, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: isPassword ? TextInputType.text : TextInputType.emailAddress,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400), // Lebih transparan
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black26), // Border tipis ala desain
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF1B6BA3), width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FB), 
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("MyCashflow", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'serif')),
                const SizedBox(height: 40),
                Text(_isLogin ? "Welcome back" : "Create an account", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(
                  _isLogin ? "Enter your credentials to access your account" : "Enter your details to sign up for this app", 
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                
                // Form Input Dinamis
                if (!_isLogin) _buildTextField("Full Name", _nameController),
                _buildTextField("email@domain.com", _emailController),
                _buildTextField("Password", _passwordController, isPassword: true),
                
                const SizedBox(height: 5),
                
                // Tombol Utama
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitAuth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B6BA3), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                    ),
                    child: _isLoading 
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(_isLogin ? "Sign In" : "Continue", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 20),

                // Toggle Login / Register
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isLogin = !_isLogin;
                      // Bersihkan kolom saat pindah mode
                      _nameController.clear();
                      _passwordController.clear();
                    });
                  },
                  child: Text(
                    _isLogin ? "Don't have an account? Sign Up" : "Already have an account? Sign In",
                    style: const TextStyle(color: Color(0xFF1B6BA3), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 25),

                const Row(
                  children: [
                    Expanded(child: Divider(color: Colors.black38)),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("or", style: TextStyle(color: Colors.black54))),
                    Expanded(child: Divider(color: Colors.black38)),
                  ],
                ),
                const SizedBox(height: 25),
                
                // Tombol Sosial Media
                _socialButton("Continue with Google", "assets/google_icon.png", Icons.g_mobiledata), // Nanti bisa ganti pakai image aset asli
                const SizedBox(height: 12),
                _socialButton("Continue with Apple", "assets/apple_icon.png", Icons.apple),
                
                const SizedBox(height: 30),
                const Text(
                  "By clicking continue, you agree to our Terms of Service\nand Privacy Policy",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: Colors.black54),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialButton(String text, String assetPath, IconData fallbackIcon) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fitur belum tersedia")));
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26), 
          borderRadius: BorderRadius.circular(8), 
          color: Colors.white
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(fallbackIcon, size: 28, color: Colors.black87), // Pakai ikon material sementara
            const SizedBox(width: 10), 
            Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87))
          ],
        ),
      ),
    );
  }
}