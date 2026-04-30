// In-Class Activity #07 — Flutter SQLite (Local Storage Part 1)
// CSC 4360 — Mobile App Development — Spring 2026
// Luci Liu

import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter SQLite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _idCtrl = TextEditingController(); // for update / delete / query-by-id

  List<Map<String, dynamic>> _results = [];
  String _statusMsg = 'Ready. Use the buttons below to test CRUD operations.';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _idCtrl.dispose();
    super.dispose();
  }

  // ── CRUD handlers ─────────────────────────────────────────

  Future<void> _insert() async {
    final name = _nameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim());
    if (name.isEmpty || age == null) {
      _setStatus('Enter a valid name and age first.');
      return;
    }
    int id = await _dbHelper.insert({'name': name, 'age': age});
    _setStatus('Inserted → row id: $id');
    _nameCtrl.clear();
    _ageCtrl.clear();
    await _queryAll();
  }

  Future<void> _queryAll() async {
    List<Map<String, dynamic>> rows = await _dbHelper.queryAll();
    setState(() {
      _results = rows;
      _statusMsg = rows.isEmpty
          ? 'Table is empty.'
          : 'Query returned ${rows.length} record(s).';
    });
  }

  // Part 2: query by ID
  Future<void> _queryById() async {
    final id = int.tryParse(_idCtrl.text.trim());
    if (id == null) {
      _setStatus('Enter a valid ID to search.');
      return;
    }
    final row = await _dbHelper.queryById(id);
    setState(() {
      _results = row != null ? [row] : [];
      _statusMsg = row != null
          ? 'Found record: ${row['name']}, age ${row['age']}'
          : 'No record found for ID $id.';
    });
  }

  Future<void> _update() async {
    final id = int.tryParse(_idCtrl.text.trim());
    final name = _nameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim());
    if (id == null || name.isEmpty || age == null) {
      _setStatus('Enter ID, new name, and new age to update.');
      return;
    }
    int count =
        await _dbHelper.update({'_id': id, 'name': name, 'age': age});
    _setStatus('Updated $count row(s) with ID $id.');
    await _queryAll();
  }

  Future<void> _delete() async {
    final id = int.tryParse(_idCtrl.text.trim());
    if (id == null) {
      _setStatus('Enter the ID of the record to delete.');
      return;
    }
    int count = await _dbHelper.delete(id);
    _setStatus('Deleted $count row(s) with ID $id.');
    await _queryAll();
  }

  // Part 2: delete all
  Future<void> _deleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Delete All'),
        content: const Text(
            'This will permanently remove all records. Are you sure?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete All',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      int count = await _dbHelper.deleteAll();
      _setStatus('Deleted all records ($count row(s) removed).');
      await _queryAll();
    }
  }

  void _setStatus(String msg) => setState(() => _statusMsg = msg);

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter SQLite'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Input fields ──────────────────────────────
            _SectionLabel('Input Fields'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _Field(controller: _nameCtrl, label: 'Name'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _Field(
                      controller: _ageCtrl,
                      label: 'Age',
                      numeric: true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _Field(
              controller: _idCtrl,
              label: 'Record ID (for update / delete / query by ID)',
              numeric: true,
            ),

            const SizedBox(height: 20),

            // ── Core CRUD buttons ─────────────────────────
            _SectionLabel('Core CRUD'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _DbButton(
                    label: 'Insert',
                    icon: Icons.add_circle_outline,
                    color: Colors.green.shade700,
                    onTap: _insert,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DbButton(
                    label: 'Query All',
                    icon: Icons.search,
                    color: Colors.blue.shade700,
                    onTap: _queryAll,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _DbButton(
                    label: 'Update',
                    icon: Icons.edit,
                    color: Colors.orange.shade700,
                    onTap: _update,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DbButton(
                    label: 'Delete by ID',
                    icon: Icons.delete_outline,
                    color: Colors.red.shade700,
                    onTap: _delete,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Part 2 buttons ────────────────────────────
            _SectionLabel('Part 2 Features'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _DbButton(
                    label: 'Query by ID',
                    icon: Icons.manage_search,
                    color: Colors.indigo.shade600,
                    onTap: _queryById,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DbButton(
                    label: 'Delete All',
                    icon: Icons.delete_sweep,
                    color: Colors.deepPurple.shade700,
                    onTap: _deleteAll,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Status message ────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '📋 $_statusMsg',
                style: TextStyle(
                    color: scheme.onSurface, fontWeight: FontWeight.w500),
              ),
            ),

            const SizedBox(height: 16),

            // ── Results list ──────────────────────────────
            if (_results.isNotEmpty) ...[
              _SectionLabel('Results (${_results.length} record(s))'),
              const SizedBox(height: 8),
              ..._results.map((row) => _RecordCard(row: row)),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Theme.of(context).colorScheme.primary));
  }
}

class _Field extends StatelessWidget {
  const _Field(
      {required this.controller, required this.label, this.numeric = false});

  final TextEditingController controller;
  final String label;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
    );
  }
}

class _DbButton extends StatelessWidget {
  const _DbButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      onPressed: onTap,
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          child: Text('${row['_id']}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        title: Text('${row['name']}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Age: ${row['age']}'),
        trailing:
            Text('ID: ${row['_id']}', style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
