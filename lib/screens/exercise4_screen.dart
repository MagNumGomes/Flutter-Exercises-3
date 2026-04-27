import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class Product {
  final int? id;
  final String name;
  final int quantity;

  const Product({this.id, required this.name, required this.quantity});

  factory Product.fromMap(Map<String, dynamic> map) => Product(
        id: map['id'] as int?,
        name: map['name'] as String,
        quantity: map['quantity'] as int,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'quantity': quantity,
      };

  Product copyWith({int? id, String? name, int? quantity}) => Product(
        id: id ?? this.id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
      );
}

class InventoryDatabase {
  static const _dbName = 'inventory.db';
  static const _table = 'products';
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $_table (
          id       INTEGER PRIMARY KEY AUTOINCREMENT,
          name     TEXT NOT NULL,
          quantity INTEGER NOT NULL DEFAULT 0
        )
      '''),
    );
  }

  static Future<int> insert(Product product) async {
    final db = await database;
    return db.insert(_table, product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Product>> fetchAll({String? search}) async {
    final db = await database;
    final rows = search != null && search.isNotEmpty
        ? await db.query(_table,
            where: 'name LIKE ?',
            whereArgs: ['%$search%'],
            orderBy: 'name COLLATE NOCASE ASC')
        : await db.query(_table, orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(Product.fromMap).toList();
  }

  static Future<void> update(Product product) async {
    final db = await database;
    await db.update(_table, product.toMap(),
        where: 'id = ?', whereArgs: [product.id]);
  }

  static Future<void> delete(int id) async {
    final db = await database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}

class Exercise4Screen extends StatefulWidget {
  const Exercise4Screen({super.key});

  @override
  State<Exercise4Screen> createState() => _Exercise4ScreenState();
}

class _Exercise4ScreenState extends State<Exercise4Screen> {
  List<Product> _products = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchController.addListener(() => _load(search: _searchController.text));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({String? search}) async {
    final list = await InventoryDatabase.fetchAll(search: search);
    setState(() {
      _products = list;
      _isLoading = false;
    });
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        title: const Text('Excluir produto'),
        content: Text('Apagar "${product.name}" do banco de dados?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || product.id == null) return;
    await InventoryDatabase.delete(product.id!);
    _load(search: _searchController.text);
    _showSnackBar('Produto excluído.');
  }

  void _openForm({Product? editing}) {
    final nameController =
        TextEditingController(text: editing?.name ?? '');
    final qtyController =
        TextEditingController(text: editing != null ? '${editing.quantity}' : '');
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            shape: const RoundedRectangleBorder(),
            title: Text(editing == null ? 'Cadastrar Item' : 'Editar Item'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Descrição do Produto'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Informe a descrição.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Quantidade em Estoque'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Informe a quantidade.';
                      if (int.tryParse(v) == null) return 'Inválido';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() => saving = true);

                        final product = Product(
                          id: editing?.id,
                          name: nameController.text.trim(),
                          quantity: int.parse(qtyController.text.trim()),
                        );

                        if (editing == null) {
                          await InventoryDatabase.insert(product);
                          _showSnackBar('Produto salvo!');
                        } else {
                          await InventoryDatabase.update(product);
                          _showSnackBar('Produto atualizado!');
                        }

                        await _load(search: _searchController.text);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                child: saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Salvar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.fixed));
  }

  @override
  Widget build(BuildContext context) {
    final totalItems = _products.fold<int>(0, (s, p) => s + p.quantity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estoque SQLite'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box),
            onPressed: () => _openForm(),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Itens cadastrados: ${_products.length}'),
                          Text('Total em estoque: $totalItems', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Pesquisar...',
                          prefixIcon: Icon(Icons.search),
                          border: UnderlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _products.isEmpty
                      ? const Center(child: Text('Nenhum item localizado no estoque.'))
                      : ListView.builder(
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final product = _products[index];
                            final isLowStock = product.quantity == 0;

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              shape: RoundedRectangleBorder(
                                side: BorderSide(color: isLowStock ? Colors.red.shade200 : Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              elevation: 0,
                              child: ListTile(
                                title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                subtitle: Text(
                                  isLowStock ? 'SEM ESTOQUE' : 'Qtd: ${product.quantity}',
                                  style: TextStyle(color: isLowStock ? Colors.red : Colors.grey.shade700, fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 20),
                                      onPressed: () => _openForm(editing: product),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                      onPressed: () => _deleteProduct(product),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}