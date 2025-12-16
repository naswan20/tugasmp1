import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTap;

  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onTap,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.storefront), label: "Produk"),
        NavigationDestination(icon: Icon(Icons.receipt_long), label: "Transaksi"),
        NavigationDestination(icon: Icon(Icons.shopping_cart), label: "Keranjang"),
        NavigationDestination(icon: Icon(Icons.person), label: "Akun"),
      ],
    );
  }
}
