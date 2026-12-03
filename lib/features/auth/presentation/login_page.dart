
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/api_client.dart';
import '../../auth/data/token_storage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  bool _loading = false;
  String? _error;
  final storage = const FlutterSecureStorage();

  @override
  void dispose() {
    _usernameCtl.dispose();
    _passwordCtl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final dio = makeDio();
      final res = await dio.post(
        '/api/auth/login',
        data: {
          'username': _usernameCtl.text.trim(),
          'password': _passwordCtl.text.trim(),
        },
      );

      final token = res.data['token'] as String?;
      if (token == null) {
        throw Exception('ያልተጠበቀ የሰርቨር ችግር አጋጥሟል');
      }

      await TokenStorage.save(token);

      await storage.write(
        key: 'username',
        value: res.data['username'],
      );

      if (!mounted) return;
      context.go('/');
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.response?.statusCode == 401
            ? 'የተሳሳተ የተጠቃሚ ስም ወይም የይለፍ ቃል'
            : 'ሰርቨሩን ማግኘት አልተቻለም። የሰርቨር አድራሻውን ያረጋግጡ።';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'የመግባት ሙከራው አልተሳካም: $e';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.asset(
                  'assets/images/logo.png',
                  height: 100,
                ),
                const SizedBox(height: 24),

                // Title
                const Text(
                  'ለመቀጠል እባክዎን ወደ አካውንትዎ ይግቡ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 24),

                // Username
                TextFormField(
                  controller: _usernameCtl,
                  decoration: const InputDecoration(
                    labelText: 'የተጠቃሚ ስም',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: _passwordCtl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'ማለፊያ ቃል',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),

                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                // Login button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('ይግቡ'),
                  ),
                ),

                const SizedBox(height: 45),

                // Server address settings (available before login)
                TextButton.icon(
                  onPressed: _loading
                      ? null
                      : () => context.push('/settings/server'),
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('የሰርቨር አድራሻ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
