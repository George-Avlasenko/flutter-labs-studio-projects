import 'package:flutter/material.dart';
import 'dart:io';
import '../database/db_helper.dart';
import '../models/pizza_entity.dart';
import '../services/file_service.dart';
import 'pizza_edit_screen.dart';

class PizzaListScreen extends StatefulWidget {
  @override
  _PizzaListScreenState createState() => _PizzaListScreenState();
}

class _PizzaListScreenState extends State<PizzaListScreen> {
  final DBHelper _db = DBHelper();
  final FileService _fileService = FileService();

  List<PizzaEntity> _items = [];
  String _search = '';
  String _sortBy = 'id';
  bool _asc = true;
  final TextEditingController _searchCtrl = TextEditingController();

  Map<String, String> _directories = {};

  @override
  void initState() {
    super.initState();
    _reload();
    _loadDirectories();
  }

  Future<void> _reload() async {
    final list = await _db.getAll(query: _search, sortBy: _sortBy, asc: _asc);
    setState(() => _items = list);
  }

  Future<void> _loadDirectories() async {
    final dirs = await _fileService.getDirectoriesWithInfo();
    setState(() => _directories = dirs);
  }

  Future<void> _onDelete(PizzaEntity pizza) async {
    if (pizza.id != null) await _db.deletePizza(pizza.id!);

    for (final entry in _directories.entries) {
      final path = entry.value;
      if (path.startsWith('не доступна')) continue;
      final file = File('$path/pizza_${pizza.name}_${pizza.flavor}.json');
      if (await file.exists()) await file.delete();
    }

    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Список пицц'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: () async {
            await _reload();
            await _loadDirectories();
          }),
          PopupMenuButton<String>(
            onSelected: (v) {
              setState(() {
                if (v == 'price' || v == 'name' || v == 'flavor' || v == 'restaurant')
                  _sortBy = v;
                else if (v == 'toggle') _asc = !_asc;
              });
              _reload();
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'price', child: Text('Сортировать по цене')),
              PopupMenuItem(value: 'name', child: Text('Сортировать по имени')),
              PopupMenuItem(value: 'toggle', child: Text('Перевернуть порядок')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Вывод поиска
          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Поиск по имени/вкусу/ресторану',
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _search = '';
                    _reload();
                  },
                )
                    : null,
              ),
              onChanged: (v) {
                _search = v;
                _reload();
              },
            ),
          ),
          // Вывод директорий
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _directories.entries
                  .map((e) => Text('${e.key}: ${e.value}'))
                  .toList(),
            ),
          ),
          Divider(),
          // Список пицц
          Expanded(
            child: ListView.builder(
              itemExtent: 80.0,
              itemCount: _items.length,
              itemBuilder: (ctx, idx) {
                final p = _items[idx];
                return ListTile(
                  title: Text('${p.name} — ${p.flavor}'),
                  subtitle: Text('${p.restaurant} • \$${p.price.toStringAsFixed(2)}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () async {
                        final changed = await Navigator.push<PizzaEntity>(
                          context,
                          MaterialPageRoute(builder: (_) => PizzaEditScreen(pizza: p)),
                        );
                        if (changed != null) _reload();
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => _onDelete(p),
                    ),
                  ]),
                  onTap: () async {
                    final changed = await Navigator.push<PizzaEntity>(
                      context,
                      MaterialPageRoute(builder: (_) => PizzaEditScreen(pizza: p)),
                    );
                    if (changed != null) _reload();
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final created = await Navigator.push<PizzaEntity>(
            context,
            MaterialPageRoute(builder: (_) => PizzaEditScreen()),
          );
          if (created != null) _reload();
        },
      ),
    );
  }
}
