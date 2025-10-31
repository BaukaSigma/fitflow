import 'package:flutter/material.dart';
import '../services/api.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _form = GlobalKey<FormState>();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  String _lifestyle = 'light';
  String _goal = 'maintain';
  bool _loading = false;
  String? _error;

  String? _vNum(String? v, String label) {
    final n = int.tryParse((v ?? '').trim());
    if (n == null || n <= 0) return '$label должно быть числом > 0';
    return null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await Api.updateProfile({
        'height': int.parse(_height.text.trim()),
        'weight': int.parse(_weight.text.trim()),
        'lifestyle': _lifestyle,
        'goal': _goal,
      });
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/');
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); });
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    const lifestyles = {
      'sedentary': 'Сидячий',
      'light': 'Лёгкая активность',
      'moderate': 'Умеренная',
      'active': 'Активный',
      'athlete': 'Спорт'
    };
    const goals = { 'lose': 'Похудение', 'maintain': 'Поддержание', 'gain': 'Набор' };

    return Scaffold(
      appBar: AppBar(title: const Text('Анкета')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: const [
                  Icon(Icons.account_circle, color: Colors.white70),
                  SizedBox(width: 8),
                  Text('Базовые параметры', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
                ]),
                const SizedBox(height: 14),
                TextFormField(controller: _height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Рост (см)'), validator: (v)=>_vNum(v,'Рост')),
                const SizedBox(height: 14),
                TextFormField(controller: _weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Вес (кг)'), validator: (v)=>_vNum(v,'Вес')),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _lifestyle,
                  items: lifestyles.entries.map((e)=>DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v)=> setState(()=> _lifestyle = v ?? 'light'),
                  decoration: const InputDecoration(labelText: 'Образ жизни'),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _goal,
                  items: goals.entries.map((e)=>DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v)=> setState(()=> _goal = v ?? 'maintain'),
                  decoration: const InputDecoration(labelText: 'Цель'),
                ),
                const SizedBox(height: 18),
                if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                const SizedBox(height: 18),
                ElevatedButton(onPressed: _loading ? null : _save, child: Text(_loading ? 'Сохраняю...' : 'Сохранить')),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
