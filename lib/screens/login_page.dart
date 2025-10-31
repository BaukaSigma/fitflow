import 'package:flutter/material.dart';
import '../services/api.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  String? _vUsername(String? v) {
    v = v?.trim() ?? '';
    if (v.isEmpty) return 'Введите никнейм';
    final re = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
    if (!re.hasMatch(v)) return '3-20 латиница/цифры/_';
    return null;
  }

  String? _vPass(String? v) => (v ?? '').length < 6 ? 'Минимум 6 символов' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final token = await Api.login(username: _username.text.trim(), password: _password.text);
      await Api.setToken(token);
      if (!mounted) return;
      final p = await Api.getProfile();
      final hasBasics = (p['profile']?['height'] ?? 0) != 0 && (p['profile']?['weight'] ?? 0) != 0;
      Navigator.pushReplacementNamed(context, hasBasics ? '/' : '/onboarding');
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); });
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.fitness_center, size: 80, color: Color(0xFFFF7A00)),
                  const SizedBox(height: 12),
                  const Text('FitFlow', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _username,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.person), labelText: 'Никнейм'),
                    validator: _vUsername,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.lock), labelText: 'Пароль'),
                    validator: _vPass,
                  ),
                  const SizedBox(height: 20),
                  if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    child: Text(_loading ? 'Входим...' : 'Войти'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _loading ? null : () => Navigator.pushReplacementNamed(context, '/register'),
                    child: const Text('Создать аккаунт'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
