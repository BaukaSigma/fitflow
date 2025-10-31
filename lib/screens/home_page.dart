import 'package:flutter/material.dart';
import '../services/api.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _username;
  int _todayTotal = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await Api.getProfile();
      final meals = await Api.getMeals();
      setState(() {
        _username = (profile != null && profile['username'] != null)
            ? profile['username']
            : 'Пользователь';
        _todayTotal = (meals != null && meals['total'] != null)
            ? (meals['total'] as int)
            : 0;
        _loading = false;
      });
    } catch (e) {
      debugPrint('HomePage load error: $e');
      setState(() {
        _username = 'Пользователь';
        _todayTotal = 0;
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await Api.setToken(null);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/auth');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('FitFlow — ${_username ?? ""}'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/meals')
            .then((_) => _load()),
        icon: const Icon(Icons.add),
        label: const Text('Добавить еду'),
        backgroundColor: const Color(0xFFFF7A00),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF282838),
                  child: Icon(Icons.local_fire_department, color: Colors.white),
                ),
                title: const Text('Сегодняшние калории'),
                subtitle: Text('$_todayTotal ккал'),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.restaurant_menu),
                      title: const Text('Питание'),
                      subtitle: const Text('Добавляй блюда и считай калории'),
                      onTap: () =>
                          Navigator.pushNamed(context, '/meals').then((_) => _load()),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: const Text('Профиль'),
                      subtitle: const Text('Рост, вес, цель'),
                      onTap: () => Navigator.pushNamed(context, '/profile'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.fitness_center),
                title: const Text('Твоя цель'),
                subtitle: const Text('Не пропускай дни, иди к результату'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/onboarding'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
