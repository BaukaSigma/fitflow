import 'package:flutter/material.dart';
import '../services/api.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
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

  String? _vEmail(String? v) {
    v = v?.trim().toLowerCase() ?? '';
    if (v.isEmpty) return 'Введите email';
    final re = RegExp(r'^[^@\s]+@[^@\s]+\.com$'); // .com как просил
    if (!re.hasMatch(v)) return 'email должен содержать @ и оканчиваться на .com';
    return null;
  }

  String? _vPhone(String? v) {
    v = v?.trim() ?? '';
    if (v.isEmpty) return 'Введите номер';
    final re = RegExp(r'^\+?\d{10,15}$');
    if (!re.hasMatch(v)) return 'Пример: +77001234567';
    return null;
  }

  String? _vPass(String? v) => (v ?? '').length < 6 ? 'Минимум 6 символов' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final token = await Api.register(
        username: _username.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
      );
      await Api.setToken(token);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/onboarding');
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); });
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: ListView(
                shrinkWrap: true,
                children: [
                  const SizedBox(height: 24),
                  const Icon(Icons.fitness_center, size: 72, color: Color(0xFFFF7A00)),
                  const SizedBox(height: 16),
                  const Text('Создание аккаунта', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 24),
                  TextFormField(controller: _username, decoration: const InputDecoration(prefixIcon: Icon(Icons.person), labelText: 'Никнейм'), validator: _vUsername),
                  const SizedBox(height: 14),
                  TextFormField(controller: _email, decoration: const InputDecoration(prefixIcon: Icon(Icons.mail), labelText: 'Email'), validator: _vEmail, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 14),
                  TextFormField(controller: _phone, decoration: const InputDecoration(prefixIcon: Icon(Icons.phone), labelText: 'Телефон'), validator: _vPhone, keyboardType: TextInputType.phone),
                  const SizedBox(height: 14),
                  TextFormField(controller: _password, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock), labelText: 'Пароль'), validator: _vPass, obscureText: true),
                  const SizedBox(height: 18),
                  if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  const SizedBox(height: 18),
                  ElevatedButton(onPressed: _loading ? null : _submit, child: Text(_loading ? 'Создаю...' : 'Зарегистрироваться')),
                  const SizedBox(height: 10),
                  TextButton(onPressed: _loading ? null : () => Navigator.pushReplacementNamed(context, '/auth'), child: const Text('У меня уже есть аккаунт')),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
