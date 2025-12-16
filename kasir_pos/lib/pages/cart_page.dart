import 'package:flutter/material.dart';
import '../widgets/simple_header.dart';
import 'payment_page.dart';

class CartPage extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  final void Function(String name) onIncQty;
  final void Function(String name) onDecQty;
  final VoidCallback onClearCart;
  final void Function(Map<String, dynamic> tx) onTransactionCreated;

  const CartPage({
    super.key,
    required this.cartItems,
    required this.onIncQty,
    required this.onDecQty,
    required this.onClearCart,
    required this.onTransactionCreated,
  });

  int _total() {
    int t = 0;
    for (final e in cartItems) {
      t += (e['price'] as int) * (e['qty'] as int);
    }
    return t;
  }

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

  @override
  Widget build(BuildContext context) {
    final total = _total();

    return Column(
      children: [
        const SimpleHeader(
          title: "Keranjang",
          subtitle: "Atur qty, lalu lanjutkan pembayaran.",
          icon: Icons.shopping_cart,
          gradientColors: [Color(0xFFA855F7), Color(0xFF6366F1)],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: cartItems.isEmpty
              ? const Center(
                  child: Text(
                    "Keranjang kosong.\nTambahkan produk dulu.",
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: cartItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = cartItems[i];
                    final name = item['name'] as String;
                    final price = item['price'] as int;
                    final qty = item['qty'] as int;

                    return Container(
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${_rupiah(price)} • Subtotal: ${_rupiah(price * qty)}",
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => onDecQty(name),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text(
                                "$qty",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              IconButton(
                                onPressed: () => onIncQty(name),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Total",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      _rupiah(total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: cartItems.isEmpty ? null : onClearCart,
                      child: const Text("Kosongkan"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: cartItems.isEmpty
                          ? null
                          : () async {
                              final tx = await Navigator.push<Map<String, dynamic>>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PaymentPage(
                                    items: cartItems
                                        .map((e) => {
                                              "name": e["name"],
                                              "price": e["price"],
                                              "qty": e["qty"],
                                            })
                                        .toList(),
                                    total: total,
                                  ),
                                ),
                              );

                              if (tx != null) {
                                onTransactionCreated(tx);
                                // bersihkan keranjang setelah transaksi sukses
                                onClearCart();
                              }
                            },
                      child: const Text("Bayar"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
