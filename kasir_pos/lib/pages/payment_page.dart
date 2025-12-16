import 'package:flutter/material.dart';

class PaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> items; // {name, price, qty}
  final int total;

  const PaymentPage({
    super.key,
    required this.items,
    required this.total,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String _method = "Tunai";
  final _paidCtrl = TextEditingController();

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

  int _toInt(String s) => int.tryParse(s.replaceAll('.', '').trim()) ?? 0;

  @override
  void dispose() {
    _paidCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.total;
    final paid = _toInt(_paidCtrl.text);
    final change = paid - total;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text(
          "Pembayaran",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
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
                const Expanded(
                  child: Text(
                    "Total Tagihan",
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ),
                Text(
                  _rupiah(total),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Metode Pembayaran", style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text("Tunai"),
                      selected: _method == "Tunai",
                      onSelected: (_) => setState(() => _method = "Tunai"),
                    ),
                    ChoiceChip(
                      label: const Text("QRIS"),
                      selected: _method == "QRIS",
                      onSelected: (_) => setState(() => _method = "QRIS"),
                    ),
                    ChoiceChip(
                      label: const Text("Transfer"),
                      selected: _method == "Transfer",
                      onSelected: (_) => setState(() => _method = "Transfer"),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _paidCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Uang Dibayar",
                    hintText: "Contoh: 50000",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text("Kembalian", style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                    Text(
                      change >= 0 ? _rupiah(change) : "Kurang ${_rupiah(-change)}",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: change >= 0 ? Colors.black87 : Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: paid < total
                  ? null
                  : () {
                      final tx = <String, dynamic>{
                        "id": DateTime.now().millisecondsSinceEpoch.toString(),
                        "timestamp": DateTime.now().toIso8601String(),
                        "method": _method,
                        "items": widget.items,
                        "total": total,
                        "paid": paid,
                        "change": change,
                      };
                      Navigator.pop(context, tx);
                    },
              icon: const Icon(Icons.check_circle),
              label: const Text("Selesaikan Pembayaran"),
            ),
          ),
        ],
      ),
    );
  }
}
