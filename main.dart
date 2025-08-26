// ---------------------------------------------
// Aplikasi Banking-Style (Edukasi) – Flutter + Supabase Auth
// Fitur: Register & Login (Supabase), Home sederhana
// ---------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const supabaseUrl = 'https://deqlpjbddjirfurhyatu.supabase.co'
  const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRlcWxwamJkZGppcmZ1cmh5YXR1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyMjc1MTgsImV4cCI6MjA3MTgwMzUxOH0.lJ361JgUEb3iRHadB9zCkg_0GTs_-wReA7Bw4GOw0TE
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const MobilePayApp());
}

// ================== APP ROOT ==================
class MobilePayApp extends StatelessWidget {
  const MobilePayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MobilePay',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const LoginPage(),
    );
  }
}

// ================== HELPERS ==================
SnackBar sb(String msg) => SnackBar(content: Text(msg));

// ================== LOGIN ==================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pwd.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pwd = _pwd.text;
    if (email.isEmpty || pwd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(sb('Email & kata sandi wajib.'));
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: pwd);
      if (res.session == null) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(sb('Login gagal. Periksa email/password.'));
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } on AuthException catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(sb(e.message));
    } catch (_) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(sb('Terjadi kesalahan.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text('MobilePay',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('Masuk untuk melanjutkan'),
              const SizedBox(height: 24),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pwd,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Kata sandi'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Masuk'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Belum punya akun? '),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const RegisterPage()),
                            ),
                    child: const Text('Daftar'),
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

// ================== REGISTER ==================
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _email = TextEditingController();
  final _pwd = TextEditingController();
  final _pwd2 = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pwd.dispose();
    _pwd2.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final email = _email.text.trim();
    final p1 = _pwd.text;
    final p2 = _pwd2.text;
    if (email.isEmpty || p1.isEmpty || p2.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(sb('Semua kolom wajib diisi.'));
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context)
          .showSnackBar(sb('Format email tidak valid.'));
      return;
    }
    if (p1.length < 6) {
      ScaffoldMessenger.of(context)
          .showSnackBar(sb('Kata sandi minimal 6 karakter.'));
      return;
    }
    if (p1 != p2) {
      ScaffoldMessenger.of(context)
          .showSnackBar(sb('Konfirmasi kata sandi tidak cocok.'));
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await Supabase.instance.client.auth
          .signUp(email: email, password: p1);
      if (res.user != null) {
        if (!mounted) return;
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
            sb('Daftar berhasil. Cek email untuk verifikasi, lalu login.'));
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(sb('Gagal mendaftar.'));
      }
    } on AuthException catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(sb(e.message));
    } catch (_) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(sb('Terjadi kesalahan.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Baru')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pwd,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata sandi'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pwd2,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'Ulangi kata sandi'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _register,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}

// ================== HOME ==================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Selamat datang, ${user?.email ?? '-'}'),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (r) => false,
                );
              },
              child: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}
