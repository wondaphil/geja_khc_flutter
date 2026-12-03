
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../../core/config.dart';

class ServerAddressPage extends StatefulWidget {
  const ServerAddressPage({super.key});

  @override
  State<ServerAddressPage> createState() => _ServerAddressPageState();
}

class _ServerAddressPageState extends State<ServerAddressPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _url;

  bool _saving = false;
  bool _testing = false;
  bool? _connectionSuccess;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(text: AppConfig.I.baseUrl);
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    final s = (v ?? '').trim();

    if (s.isEmpty) return 'Required';

    final uri = Uri.tryParse(s);

    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Enter a valid http:// or https:// URL';
    }

    return null;
  }

  // Test the entered URL without saving it.
  Future<void> _testConnection() async {
    if (!_form.currentState!.validate()) return;

    setState(() {
      _testing = true;
      _connectionSuccess = null;
    });

    final baseUrl = _url.text.trim().replaceAll(RegExp(r'/+$'), '');

    // Use a separate Dio instance so the normal JWT
    // interceptor does not affect this unauthenticated test.
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        followRedirects: false,
      ),
    );

    bool success = false;

    try {
      // AuthController supports POST /api/auth/login.
      // GET should return HTTP 405 (Method Not Allowed),
      // confirming that the API endpoint is reachable.
      // No username, password, or JWT is required.
      final response = await dio.get(
        '$baseUrl/api/auth/login',
        options: Options(
          validateStatus: (status) =>
              status != null && status < 500,
        ),
      );

      success = response.statusCode == 405;
    } catch (_) {
      success = false;
    } finally {
      dio.close(force: true);
    }

    if (!mounted) return;

    setState(() {
      _testing = false;
      _connectionSuccess = success;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await AppConfig.I.setBaseUrl(_url.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved'),
        ),
      );

      context.pop();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save server address'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('የሰርቨር አድራሻ'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Server Base URL',
                hintText: 'https://example.com',
              ),
              validator: _validate,
              onChanged: (_) {
                if (_connectionSuccess != null) {
                  setState(() => _connectionSuccess = null);
                }
              },
            ),

            const SizedBox(height: 20),

            // Save button
            ElevatedButton(
              onPressed: (_saving || _testing) ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('ሴቭ አድርግ'),
            ),

            const SizedBox(height: 20),

            // Test Connection button
            OutlinedButton.icon(
              onPressed: (_testing || _saving)
                  ? null
                  : _testConnection,
              icon: _testing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.wifi_find),
              label: Text(
                _testing ? 'በመፈተሽ ላይ...' : 'ግንኙነት ፈትሽ',
              ),
            ),

            // Connection result
            if (_connectionSuccess != null) ...[
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _connectionSuccess!
                        ? Icons.check_circle
                        : Icons.error,
                    color: _connectionSuccess!
                        ? Colors.green
                        : Colors.red,
                  ),
                  const SizedBox(width: 20),

                  Expanded(
                    child: Text(
                      _connectionSuccess!
                          ? 'ሰርቨሩን በትክክል ማግኘት ተችሏል'
                          : 'ሰርቨሩን ማግኘት አልተቻለም',
                      style: TextStyle(
                        color: _connectionSuccess!
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
