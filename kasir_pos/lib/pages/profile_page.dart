import 'package:flutter/material.dart';
import '../widgets/simple_header.dart';
import '../widgets/profile_tile.dart';
import 'my_orders_page.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;
  final String cashierName;
  final String cashierEmail;

  const ProfilePage({
    super.key,
    required this.transactions,
    required this.cashierName,
    required this.cashierEmail,
  });

  void _goTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void showPaymentInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Informasi Pembayaran"),
        content: const Text(
          "Pembayaran hanya tersedia saat checkout dari Keranjang.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              // Tutup dialog dulu
              Navigator.pop(context);

              // Kembali ke Login dan hapus semua route
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initials = cashierName.trim().isNotEmpty
        ? cashierName
              .trim()
              .split(' ')
              .take(2)
              .map((e) => e[0])
              .join()
              .toUpperCase()
        : "KS";

    return Column(
      children: [
        const SimpleHeader(
          title: "Akun Kasir",
          subtitle: "Pengaturan kasir & informasi aplikasi",
          icon: Icons.person,
          gradientColors: [Color(0xFFA855F7), Color(0xFF6366F1)],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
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
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cashierName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cashierEmail,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                ProfileTile(
                  icon: Icons.receipt_long,
                  title: "Riwayat Transaksi",
                  subtitle: "Lihat struk transaksi yang sudah selesai",
                  onTap: () =>
                      _goTo(context, MyOrdersPage(transactions: transactions)),
                ),
                ProfileTile(
                  icon: Icons.logout,
                  title: "Logout",
                  subtitle: "Keluar dari aplikasi",
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
