import 'package:flutter/material.dart';

class MyOrdersPage extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;

  const MyOrdersPage({super.key, required this.transactions});

  String _rupiah(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buf.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) buf.write('.');
    }
    return 'Rp ${buf.toString()}';
  }

  String _time(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year}  ${two(dt.hour)}:${two(dt.minute)}';
  }

  int _toInt(dynamic v) => (v is num) ? v.toInt() : int.tryParse('$v') ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        title: const Text("Transaksi", style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: transactions.isEmpty
          ? const Center(
              child: Text(
                "Belum ada transaksi.\nSelesaikan checkout untuk membuat transaksi baru.",
                textAlign: TextAlign.center,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final tx = transactions[index];
                final id = (tx['id'] ?? '').toString();
                final total = _toInt(tx['total']);
                final method = (tx['method'] ?? '').toString();
                final ts = (tx['timestamp'] ?? '').toString();

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    backgroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                    ),
                    builder: (_) => _ReceiptSheet(
                      tx: tx,
                      rupiah: _rupiah,
                      time: _time,
                      toInt: _toInt,
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3FF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.receipt_long, color: Color(0xFF6366F1)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "TRX-$id",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${_time(ts)} • $method",
                                style: const TextStyle(color: Colors.black54, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _rupiah(total),
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ReceiptSheet extends StatelessWidget {
  final Map<String, dynamic> tx;
  final String Function(int) rupiah;
  final String Function(String) time;
  final int Function(dynamic) toInt;

  const _ReceiptSheet({
    required this.tx,
    required this.rupiah,
    required this.time,
    required this.toInt,
  });

  @override
  Widget build(BuildContext context) {
    final rawItems = (tx['items'] as List?) ?? [];
    final items = rawItems.map((e) => Map<String, dynamic>.from(e as Map)).toList();

    final id = (tx['id'] ?? '').toString();
    final ts = (tx['timestamp'] ?? '').toString();
    final method = (tx['method'] ?? '').toString();
    final total = toInt(tx['total']);
    final paid = toInt(tx['paid']);
    final change = toInt(tx['change']);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("STRUK • TRX-$id", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 6),
          Text("${time(ts)} • $method", style: const TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                ...items.map((e) {
                  final name = (e['name'] ?? '').toString();
                  final qty = toInt(e['qty']);
                  final price = toInt(e['price']);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "$name  x$qty",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(rupiah(price * qty)),
                      ],
                    ),
                  );
                }),
                const Divider(height: 22),
                _line("Total", rupiah(total), bold: true),
                const SizedBox(height: 6),
                _line("Dibayar", rupiah(paid)),
                _line("Kembalian", rupiah(change)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              label: const Text("Tutup"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(String left, String right, {bool bold = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600),
          ),
        ),
        Text(
          right,
          style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600),
        ),
      ],
    );
  }
}
