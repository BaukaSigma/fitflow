import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../auth_store.dart';

class AuthPage extends StatefulWidget {
  @override
  State createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  var email = TextEditingController();
  var password = TextEditingController();
  var loading = false;

  // ВАЖНО: если Android-эмулятор, меняй на http://10.0.2.2:3000
  final baseUrl = 'http://localhost:3000';

  _auth(String path) async {
    if (email.text.isEmpty || password.text.isEmpty) {
      _show('введите email и пароль');
      return;
    }
    setState(() => loading = true);
    try {
      final r = await http.post(
        Uri.parse('$baseUrl/api/auth/$path'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.text.trim(), 'password': password.text}),
      );
      if (r.statusCode >= 200 && r.statusCode < 300) {
        final data = jsonDecode(r.body);
        AuthStore.token = data['token'];
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/meals');
      } else {
        final err = _safeErr(r.body);
        _show(err);
      }
    } catch (_) {
      _show('сервер недоступен');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _safeErr(String body) {
    try {
      final m = jsonDecode(body);
      return m['error']?.toString() ?? 'ошибка';
    } catch (_) {
      return 'ошибка';
    }
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(context) {
    return Scaffold(
      appBar: AppBar(title: Text('Вход / Регистрация')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: email, decoration: InputDecoration(hintText: 'email')),
          SizedBox(height: 8),
          TextField(controller: password, decoration: InputDecoration(hintText: 'пароль'), obscureText: true),
          SizedBox(height: 12),
          if (loading) CircularProgressIndicator()
          else Row(children: [
            ElevatedButton(onPressed: () => _auth('login'), child: Text('Войти')),
            SizedBox(width: 8),
            ElevatedButton(onPressed: () => _auth('register'), child: Text('Регистрация')),
          ])
        ]),
      ),
    );
  }
}
