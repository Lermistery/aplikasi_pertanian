import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController loginController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  Future<void> login() async {
    setState(() => isLoading = true);

    try {
      // PENTING: Ganti 10.0.2.2 sesuai device lo (Emulator Android)
      String url = "http://localhost/aplikasi_pertanian/login.php";

      var response = await http.post(
        Uri.parse(url),
        body: {
          "login": loginController.text,
          "password": passwordController.text,
        },
      );

      print("Response Body: ${response.body}"); // Debug

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data['status'] == "success") {
          // ... di dalam if (data['status'] == "success") ...

          String userID = data['user']['id'].toString();
          String userName = data['user']['username'];

          // Ambil data Level & XP (Pastikan di-convert ke int karena dari JSON bisa jadi string)
          int userLevel = int.parse(data['user']['level'].toString());
          int userXP = int.parse(data['user']['xp'].toString());

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                // Kirim semua data ke HomePage
                builder: (context) => HomePage(
                  userId: userID,
                  username: userName,
                  initialLevel: userLevel, // Kirim Level
                  initialXP: userXP, // Kirim XP
                ),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(data['message'] ?? "Login gagal"),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Gagal connect ke server (Status bukan 200)"),
            ),
          );
        }
      }
    } catch (e) {
      print("Error Log: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Terjadi kesalahan jaringan. Pastikan XAMPP nyala."),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.green,
        title: const Text(
          "Login Pertanian",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          // Biar gak overflow pas keyboard muncul
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo atau Icon biar cakep dikit
              const Icon(Icons.spa, size: 80, color: Colors.green),
              const SizedBox(height: 20),

              // Input Username/Email
              TextField(
                controller: loginController,
                decoration: const InputDecoration(
                  labelText: "Username / Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),

              // Input Password
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 24),

              // Tombol Login
              SizedBox(
                width: double.infinity,
                height: 50,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: login,
                        child: const Text("MASUK SEKARANG"),
                      ),
              ),
              const SizedBox(height: 20),

              // Link Daftar Akun
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Belum punya akun?"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Daftar Disini",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
