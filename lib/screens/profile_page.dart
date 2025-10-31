import 'package:flutter/material.dart';
import '../services/api.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _height = TextEditingController();
  final _weight = TextEditingController();
  String _lifestyle = 'light';
  String _goal = 'maintain';
  bool _loading = true;

  Future<void> _load() async {
    final p = await Api.getProfile();
    final prof = p['profile'] ?? {};
    setState(() {
      _height.text = (prof['height'] ?? '').toString();
      _weight.text = (prof['weight'] ?? '').toString();
      _lifestyle = (prof['lifestyle'] ?? 'light') as String;
      _goal = (prof['goal'] ?? 'maintain') as String;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final h = int.tryParse(_height.text.trim());
    final w = int.tryParse(_weight.text.trim());
    if (h == null || h <= 0 || w == null || w <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Рост/вес введи нормально')));
      return;
    }
    await Api.updateProfile({'height': h, 'weight': w, 'lifestyle': _lifestyle, 'goal': _goal});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Сохранено')));
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    const lifestyles = {
      'sedentary': 'Сидячий',
      'light': 'Лёгкая активность',
      'moderate': 'Умеренная',
      'active': 'Активный',
      'athlete': 'Спорт'
    };
    const goals = {'lose': 'Похудение', 'maintain': 'Поддержание', 'gain': 'Набор'};

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: const [
                  Icon(Icons.settings, color: Colors.white70),
                  SizedBox(width: 8),
                  Text('Параметры', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
                ]),
                const SizedBox(height: 14),
                TextFormField(controller: _height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Рост (см)')),
                const SizedBox(height: 12),
                TextFormField(controller: _weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Вес (кг)')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _lifestyle,
                  items: lifestyles.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => _lifestyle = v ?? 'light'),
                  decoration: const InputDecoration(labelText: 'Образ жизни'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _goal,
                  items: goals.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => _goal = v ?? 'maintain'),
                  decoration: const InputDecoration(labelText: 'Цель'),
                ),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _save, child: const Text('Сохранить'))),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
