import 'package:flutter/material.dart';
import '../services/api.dart';

class MealsPage extends StatefulWidget {
  const MealsPage({super.key});

  @override
  State<MealsPage> createState() => _MealsPageState();
}

class _MealsPageState extends State<MealsPage> {
  final _title = TextEditingController();
  final _kcal = TextEditingController();
  List<Map<String, dynamic>> _meals = [];
  int _total = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });
      final data = await Api.getMeals();
      final meals = (data['meals'] ?? []) as List<dynamic>;
      final total = (data['total'] ?? 0) as int;
      setState(() {
        _meals = meals.cast<Map<String, dynamic>>();
        _total = total;
      });
    } catch (e) {
      setState(() => _error = 'Ошибка: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final title = _title.text.trim();
    final kcal = int.tryParse(_kcal.text.trim()) ?? 0;
    if (title.isEmpty || kcal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите блюдо и калории')),
      );
      return;
    }

    try {
      final meal = await Api.addMeal(title, kcal);
      setState(() {
        _meals.insert(0, meal);
        _total += kcal;
        _title.clear();
        _kcal.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    }
  }

  Future<void> _delete(String id, int kcal) async {
    try {
      await Api.deleteMeal(id);
      setState(() {
        _meals.removeWhere((m) => m['_id'] == id);
        _total -= kcal;
        if (_total < 0) _total = 0;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка удаления: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Питание'),
        actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: 'Блюдо',
                          prefixIcon: Icon(Icons.fastfood),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: _kcal,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Ккал',
                          prefixIcon: Icon(Icons.local_fire_department),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: const Text('OK'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text('Итого за день:',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text('$_total ккал'),
                      backgroundColor: Colors.orange.shade800,
                    ),
                  ],
                ),
              ),
              const Divider(height: 0),
              if (_loading)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ))
              else if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                    textAlign: TextAlign.center,
                  ),
                )
              else if (_meals.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Пока ничего не добавлено 🍽️',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._meals.map((m) {
                  final kcal = (m['kcal'] ?? 0) as int;
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.restaurant),
                      title: Text(m['title'] ?? ''),
                      subtitle: Text('$kcal ккал'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(m['_id'] ?? '', kcal),
                      ),
                    ),
                  );
                }).toList(),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}
