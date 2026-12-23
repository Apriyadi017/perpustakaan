import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../utils/formatters.dart';

/// Kartu satu peminjaman. Dipakai di halaman user dan admin.
class LoanTile extends StatelessWidget {
  final Loan loan;
  final bool showBorrower;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry margin;

  const LoanTile({
    super.key,
    required this.loan,
    this.showBorrower = false,
    this.actionLabel,
    this.onAction,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final String statusText;
    final Color statusColor;
    if (!loan.aktif) {
      statusText = 'Dikembalikan';
      statusColor = Colors.green.shade100;
    } else if (loan.terlambat) {
      statusText = 'Terlambat';
      statusColor = Colors.red.shade100;
    } else {
      statusText = 'Dipinjam';
      statusColor = Colors.orange.shade100;
    }

    final lines = <String>[
      if (showBorrower) 'Peminjam: ${loan.namaPeminjam ?? '-'}',
      'Pinjam: ${formatTanggal(loan.tglPinjam)}',
      if (loan.aktif)
        'Jatuh tempo: ${formatTanggal(loan.tglJatuhTempo)}'
      else if (loan.tglKembali != null)
        'Kembali: ${formatTanggal(loan.tglKembali!)}',
    ];

    return Card(
      margin: margin,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(loan.judul ?? '-',
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Chip(
                  label: Text(statusText),
                  backgroundColor: statusColor,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(lines.join('\n')),
            if (loan.aktif && actionLabel != null && onAction != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
