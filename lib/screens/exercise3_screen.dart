import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AttendeeEntry {
  final int? id;
  final String name;
  final DateTime registeredAt;

  AttendeeEntry({
    this.id,
    required this.name,
    required this.registeredAt,
  });

  factory AttendeeEntry.fromMap(Map<String, dynamic> map) => AttendeeEntry(
        id: map['id'] as int?,
        name: map['name'] as String,
        registeredAt: DateTime.parse(map['registered_at'] as String),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'registered_at': registeredAt.toIso8601String(),
      };
}

class AttendanceDatabase {
  static const _dbName = 'attendance.db';
  static const _tableName = 'attendees';
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            name       TEXT NOT NULL,
            registered_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static Future<int> insertAttendee(AttendeeEntry entry) async {
    final db = await database;
    return db.insert(_tableName, entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<AttendeeEntry>> fetchAll() async {
    final db = await database;
    final rows = await db.query(_tableName, orderBy: 'registered_at DESC');
    return rows.map(AttendeeEntry.fromMap).toList();
  }

  static Future<void> deleteAttendee(int id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> clearAll() async {
    final db = await database;
    await db.delete(_tableName);
  }
}

class Exercise3Screen extends StatefulWidget {
  const Exercise3Screen({super.key});

  @override
  State<Exercise3Screen> createState() => _Exercise3ScreenState();
}

class _Exercise3ScreenState extends State<Exercise3Screen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<AttendeeEntry> _attendees = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadAttendees();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadAttendees() async {
    try {
      final list = await AttendanceDatabase.fetchAll();
      setState(() => _attendees = list);
    } catch (e) {
      _showSnackBar('Erro ao carregar dados: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addAttendee() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final entry = AttendeeEntry(
        name: _nameController.text.trim(),
        registeredAt: DateTime.now(),
      );
      final id = await AttendanceDatabase.insertAttendee(entry);
      final saved = AttendeeEntry(
          id: id, name: entry.name, registeredAt: entry.registeredAt);

      setState(() {
        _attendees.insert(0, saved);
        _nameController.clear();
      });
      _showSnackBar('Presença registrada!');
    } catch (e) {
      _showSnackBar('Erro ao salvar: $e', isError: true);
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteAttendee(AttendeeEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        title: const Text('Remover registro'),
        content: Text('Remover "${entry.name}" da lista?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar')),
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed != true || entry.id == null) return;

    await AttendanceDatabase.deleteAttendee(entry.id!);
    setState(() => _attendees.removeWhere((e) => e.id == entry.id));
    _showSnackBar('Registro removido.');
  }

  Future<void> _clearAll() async {
    if (_attendees.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        title: const Text('Limpar lista'),
        content: const Text(
            'Apagar todos os registros? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Limpar tudo', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await AttendanceDatabase.clearAll();
    setState(() => _attendees.clear());
    _showSnackBar('Lista limpa.');
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade800 : Colors.blueGrey.shade800,
        behavior: SnackBarBehavior.fixed,
      ),
    );
  }

  String _formatDateTime(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} - '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Frequência'),
        actions: [
          if (_attendees.isNotEmpty)
            TextButton.icon(
              onPressed: _clearAll,
              icon: const Icon(Icons.clear_all),
              label: const Text('Limpar'),
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nome do Aluno/Participante',
                              border: OutlineInputBorder(borderRadius: BorderRadius.zero),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty ? 'Obrigatório' : null,
                            onFieldSubmitted: (_) => _addAttendee(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _addAttendee,
                            style: ElevatedButton.styleFrom(shape: const RoundedRectangleBorder()),
                            child: _isSaving
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
                                : const Icon(Icons.add),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Text('Total de presenças: ${_attendees.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: _attendees.isEmpty
                      ? const Center(child: Text('Ninguém registrou presença.'))
                      : ListView.separated(
                          itemCount: _attendees.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final entry = _attendees[index];
                            final position = _attendees.length - index;

                            return ListTile(
                              leading: Text(
                                '#$position',
                                style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                              ),
                              title: Text(entry.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text('Chegou em: ${_formatDateTime(entry.registeredAt)}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.close, color: Colors.redAccent, size: 20),
                                onPressed: () => _deleteAttendee(entry),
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