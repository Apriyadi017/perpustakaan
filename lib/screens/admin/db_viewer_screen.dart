import 'package:flutter/material.dart';
import '../../database/db_helper.dart';
import '../../utils/realtime.dart';

/// Melihat isi database Firestore langsung dari aplikasi (khusus admin).
/// Kolom password_hash dan salt dipotong supaya tidak tampil utuh.
class DbViewerScreen extends StatefulWidget {
  const DbViewerScreen({super.key});

  @override
  State<DbViewerScreen> createState() => _DbViewerScreenState();
}

class _TableData {
  final List<String> columns;
  final List<Map<String, Object?>> rows;
  const _TableData(this.columns, this.rows);
}

class _DbViewerScreenState extends State<DbViewerScreen>
    with RealtimeReload<DbViewerScreen> {
  @override
  List<String> get watched => DbHelper.tables;

  @override
  void onDataChanged() => setState(_reload);

  final _db = DbHelper.instance;
  late Future<_TableData> _future;
  String _table = DbHelper.tables.first;

  static const _secret = {'password_hash', 'salt'};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = _load(_table);
  }

  Future<_TableData> _load(String table) async {
    final rows = await _db.rows(table);
    final columns = <String>{if (rows.isNotEmpty) 'id'};
    for (final r in rows) {
      columns.addAll(r.keys);
    }
    return _TableData(columns.toList(), rows);
  }

  String _cell(String column, Object? value) {
    if (value == null) return 'NULL';
    final s = '$value';
    if (_secret.contains(column) && s.length > 8) return '${s.substring(0, 8)}…';
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(_reload),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Cloud Firestore: ${_db.db.app.options.projectId}',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: DbHelper.tables
                  .map((t) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(t),
                          selected: _table == t,
                          onSelected: (_) => setState(() {
                            _table = t;
                            _reload();
                          }),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<_TableData>(
              future: _future,
              builder: (context, snap) {
                if (!snap.hasData && !snap.hasError) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                final d = snap.data!;
                return ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Text('${d.rows.length} baris',
                          style: Theme.of(context).textTheme.titleSmall),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: DataTable(
                          columns: d.columns
                              .map((c) => DataColumn(label: Text(c)))
                              .toList(),
                          rows: d.rows
                              .map((r) => DataRow(
                                    cells: d.columns
                                        .map((c) =>
                                            DataCell(Text(_cell(c, r[c]))))
                                        .toList(),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
