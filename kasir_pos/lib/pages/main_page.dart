import 'package:flutter/material.dart';

import '../widgets/bottom_nav.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'my_orders_page.dart';
import 'profile_page.dart';

class MainPage extends StatefulWidget {
  final String cashierName;
  final String cashierEmail;

  const MainPage({
    super.key,
    required this.cashierName,
    required this.cashierEmail,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  // ================== CART ==================
  final List<Map<String, dynamic>> _cartItems = [];

  // tambah 1 item ke cart (TIDAK pindah tab)
  void _addToCart(Map<String, dynamic> product) {
    final index = _cartItems.indexWhere((e) => e['name'] == product['name']);
    setState(() {
      if (index >= 0) {
        _cartItems[index]['qty'] = (_cartItems[index]['qty'] as int) + 1;
      } else {
        _cartItems.add({
          'name': product['name'],
          'price': product['price'], // int
          'qty': 1,
        });
      }
    });
  }

  // tambah banyak item sekaligus ke cart (TIDAK pindah tab)
  void _addManyToCart(List<Map<String, dynamic>> items) {
    // items: [{name, price, qty}]
    setState(() {
      for (final it in items) {
        final name = it['name'] as String;
        final price = it['price'] as int;
        final qty = it['qty'] as int;

        final idx = _cartItems.indexWhere((e) => e['name'] == name);
        if (idx >= 0) {
          _cartItems[idx]['qty'] = (_cartItems[idx]['qty'] as int) + qty;
        } else {
          _cartItems.add({
            'name': name,
            'price': price,
            'qty': qty,
          });
        }
      }
    });
  }

  void _incQty(String name) {
    final index = _cartItems.indexWhere((e) => e['name'] == name);
    if (index < 0) return;
    setState(() {
      _cartItems[index]['qty'] = (_cartItems[index]['qty'] as int) + 1;
    });
  }

  void _decQty(String name) {
    final index = _cartItems.indexWhere((e) => e['name'] == name);
    if (index < 0) return;
    setState(() {
      final qty = (_cartItems[index]['qty'] as int) - 1;
      if (qty <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index]['qty'] = qty;
      }
    });
  }

  void _clearCart() {
    setState(() => _cartItems.clear());
  }

  // ================== TRANSACTIONS ==================
  final List<Map<String, dynamic>> _transactions = [];

  void _addTransaction(Map<String, dynamic> tx) {
    setState(() {
      _transactions.insert(0, tx);
      _selectedIndex = 1; // ke tab Transaksi
    });
  }

  void _onNavTap(int index) => setState(() => _selectedIndex = index);

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        // HomePage versi bulk-select:
        return HomePage(
          onAddSingle: _addToCart,
          onAddMany: _addManyToCart,
        );

      case 1:
        return MyOrdersPage(transactions: _transactions);

      case 2:
        return CartPage(
          cartItems: _cartItems,
          onIncQty: _incQty,
          onDecQty: _decQty,
          onClearCart: _clearCart,
          onTransactionCreated: _addTransaction,
        );

      case 3:
        return ProfilePage(
          transactions: _transactions,
          cashierName: widget.cashierName,
          cashierEmail: widget.cashierEmail,
        );

      default:
        return HomePage(
          onAddSingle: _addToCart,
          onAddMany: _addManyToCart,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5F3FF), Color(0xFFFFFFFF)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: _buildBody()),
        bottomNavigationBar: BottomNav(
          selectedIndex: _selectedIndex,
          onTap: _onNavTap,
        ),
      ),
    );
  }
}
