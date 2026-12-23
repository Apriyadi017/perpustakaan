import 'dart:async';
import 'package:flutter/widgets.dart';
import '../database/db_helper.dart';

/// Membuat halaman realtime: [onDataChanged] dipanggil setiap kali salah satu
/// koleksi di [watched] berubah, termasuk perubahan dari HP lain.
mixin RealtimeReload<T extends StatefulWidget> on State<T> {
  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _delay;

  List<String> get watched;
  void onDataChanged();

  @override
  void initState() {
    super.initState();
    for (final name in watched) {
      _subscriptions.add(DbHelper.instance
          .table(name)
          .snapshots()
          .skip(1) // kiriman pertama adalah data saat ini, sudah dimuat
          .listen((_) {
        // Satu transaksi bisa mengubah beberapa koleksi: muat ulang sekali saja.
        _delay?.cancel();
        _delay = Timer(const Duration(milliseconds: 200), () {
          if (mounted) onDataChanged();
        });
      }, onError: (Object e) => debugPrint('Realtime $name: $e')));
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
