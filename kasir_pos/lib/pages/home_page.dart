import 'package:flutter/material.dart';
import '../widgets/simple_header.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  final void Function(Map<String, dynamic> product) onAddSingle;
  final void Function(List<Map<String, dynamic>> items) onAddMany;

  const HomePage({
    super.key,
    required this.onAddSingle,
    required this.onAddMany,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ===== DATA PRODUK =====
  final List<Map<String, dynamic>> _products = [
    {"name": "Air Mineral 600ml", "price": 4000, "icon": Icons.water_drop},
    {"name": "Kopi Susu", "price": 12000, "icon": Icons.coffee},
    {"name": "Roti Coklat", "price": 9000, "icon": Icons.bakery_dining},
    {"name": "Mie Instan", "price": 4500, "icon": Icons.ramen_dining},
    {"name": "Snack Ringan", "price": 7000, "icon": Icons.cookie},
    {"name": "Pulpen", "price": 5000, "icon": Icons.edit},
  ];

  // ===== MODE =====
  bool _bulkMode = false;

  // ===== BULK PICK =====
  final Map<String, int> _pickedQty = {};

  bool _picked(String name) => (_pickedQty[name] ?? 0) > 0;

  int _pickedItemsCount() {
    int c = 0;
    _pickedQty.forEach((_, qty) {
      if (qty > 0) c += qty;
    });
    return c;
  }

  int _pickedUniqueCount() {
    int c = 0;
    _pickedQty.forEach((_, qty) {
      if (qty > 0) c += 1;
    });
    return c;
  }

  void _togglePick(String name, bool value) {
    setState(() {
      if (value) {
        _pickedQty[name] = (_pickedQty[name] ?? 1).clamp(1, 999);
      } else {
        _pickedQty.remove(name);
      }
    });
  }

  void _incPick(String name) {
    setState(() {
      final cur = _pickedQty[name] ?? 1;
      _pickedQty[name] = (cur + 1).clamp(1, 999);
    });
  }

  void _decPick(String name) {
    setState(() {
      final cur = _pickedQty[name] ?? 1;
      final next = cur - 1;
      if (next <= 0) {
        _pickedQty.remove(name);
      } else {
        _pickedQty[name] = next;
      }
    });
  }

  void _clearPicked() => setState(() => _pickedQty.clear());

  void _commitPicked() {
    final items = <Map<String, dynamic>>[];

    for (final p in _products) {
      final name = p['name'] as String;
      final qty = _pickedQty[name] ?? 0;
      if (qty <= 0) continue;

      items.add({"name": name, "price": p['price'], "qty": qty});
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih produk dulu (centang + atur qty).")),
      );
      return;
    }

    widget.onAddMany(items);
    _clearPicked();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Produk dimasukkan ke keranjang.")),
    );
  }

  // ===== TAMBAH / EDIT / HAPUS PRODUK =====
  Future<void> _openAddProductSheet() async {
    final result = await _openProductForm(
      title: "Tambah Produk",
      submitText: "Simpan",
      initialName: "",
      initialPrice: 0,
      initialIcon: Icons.shopping_bag,
    );

    if (result == null) return;

    final name = (result['name'] ?? '').toString().trim();
    final price = result['price'] as int? ?? 0;
    final icon = result['icon'] as IconData? ?? Icons.shopping_bag;

    if (name.isEmpty || price <= 0) return;

    // jika nama sama -> update
    final idx = _products.indexWhere(
      (e) => (e['name'] as String).toLowerCase() == name.toLowerCase(),
    );

    setState(() {
      if (idx >= 0) {
        _products[idx]['price'] = price;
        _products[idx]['icon'] = icon;
      } else {
        _products.insert(0, {"name": name, "price": price, "icon": icon});
      }
    });
  }

  Future<void> _editProduct(int index) async {
    final current = _products[index];
    final oldName = current['name'] as String;

    final result = await _openProductForm(
      title: "Edit Produk",
      submitText: "Simpan",
      initialName: current['name']?.toString() ?? '',
      initialPrice: current['price'] as int? ?? 0,
      initialIcon: current['icon'] as IconData? ?? Icons.shopping_bag,
    );

    if (result == null) return;

    final name = (result['name'] ?? '').toString().trim();
    final price = result['price'] as int? ?? 0;
    final icon = result['icon'] as IconData? ?? Icons.shopping_bag;

    if (name.isEmpty || price <= 0) return;

    setState(() {
      _products[index] = {"name": name, "price": price, "icon": icon};

      // pindahkan draft bulk jika rename
      if (oldName != name && _pickedQty.containsKey(oldName)) {
        final qty = _pickedQty.remove(oldName)!;
        _pickedQty[name] = (_pickedQty[name] ?? 0) + qty;
      }
    });
  }

  Future<void> _deleteProduct(int index) async {
    final name = _products[index]['name'] as String;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Produk"),
        content: Text("Yakin hapus produk \"$name\"?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ok == true) {
      setState(() {
        _products.removeAt(index);
        _pickedQty.remove(name);
      });
    }
  }

  Future<Map<String, dynamic>?> _openProductForm({
    required String title,
    required String submitText,
    required String initialName,
    required int initialPrice,
    required IconData initialIcon,
  }) {
    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _ProductFormSheet(
        title: title,
        submitText: submitText,
        initialName: initialName,
        initialPrice: initialPrice,
        initialIcon: initialIcon,
      ),
    );
  }

  // ===== HEADER DROPDOWN =====
  Widget _headerDropdownMenu() {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (v) {
        if (v == 'add') _openAddProductSheet();
        if (v == 'mode') {
          setState(() {
            _bulkMode = !_bulkMode;
            _pickedQty.clear();
          });
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'add',
          child: Row(
            children: [
              Icon(Icons.add),
              SizedBox(width: 10),
              Text("Tambah Produk"),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'mode',
          child: Row(
            children: [
              Icon(_bulkMode ? Icons.done_all : Icons.touch_app),
              SizedBox(width: 10),
              Text("Mode: ${_bulkMode ? "Banyak" : "Satu"}"),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pickedItems = _pickedItemsCount();
    final pickedUnique = _pickedUniqueCount();

    return Column(
      children: [
        Stack(
          children: [
            const SimpleHeader(
              title: "Kasir POS",
              subtitle: "Kelola produk & transaksi kasir",
              icon: Icons.storefront,
              gradientColors: [Color(0xFF6366F1), Color(0xFFA855F7)],
            ),
            Positioned(
              right: 12,
              top: 12,
              child: _headerDropdownMenu(),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Expanded(
          child: _products.isEmpty
              ? const Center(
                  child: Text(
                    "Produk kosong.\nBuka menu (⋮) lalu pilih 'Tambah Produk'.",
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, _bulkMode ? 110 : 16),
                  itemCount: _products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final p = _products[i];
                    final name = p['name'] as String;
                    final price = p['price'] as int;
                    final icon = p['icon'] as IconData;

                    final isPicked = _picked(name);
                    final qty = (_pickedQty[name] ?? 1).clamp(1, 999);

                    return Row(
                      children: [
                        if (_bulkMode)
                          Container(
                            width: 44,
                            height: 44,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Checkbox(
                              value: isPicked,
                              onChanged: (v) => _togglePick(name, v ?? false),
                            ),
                          ),

                        Expanded(
                          child: ProductCard(
                            name: name,
                            price: price,
                            icon: icon,
                            onAdd: () {
                              if (_bulkMode) {
                                _togglePick(name, true);
                              } else {
                                widget.onAddSingle({"name": name, "price": price});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Ditambahkan ke keranjang.")),
                                );
                              }
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        // kanan: bulk -> stepper qty | single -> menu ⋮
                        if (_bulkMode)
                          Container(
                            width: 124,
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: isPicked ? () => _decPick(name) : null,
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(Icons.remove, size: 18),
                                  ),
                                ),
                                Text("$qty",
                                    style: const TextStyle(fontWeight: FontWeight.w900)),
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: isPicked ? () => _incPick(name) : null,
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(Icons.add, size: 18),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // menu edit/hapus (SELALU ADA)
                        const SizedBox(width: 10),
                        _ItemMenuButton(
                          onEdit: () => _editProduct(i),
                          onDelete: () => _deleteProduct(i),
                        ),
                      ],
                    );
                  },
                ),
        ),

        if (_bulkMode)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    pickedItems == 0
                        ? "Belum ada pilihan"
                        : "$pickedUnique produk • $pickedItems item",
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                OutlinedButton(
                  onPressed: pickedItems == 0 ? null : _clearPicked,
                  child: const Text("Reset"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: pickedItems == 0 ? null : _commitPicked,
                  child: const Text("Masukkan ke Keranjang"),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ItemMenuButton extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ItemMenuButton({
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: PopupMenuButton<String>(
        tooltip: "Menu Produk",
        icon: const Icon(Icons.more_vert),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        onSelected: (v) {
          if (v == 'edit') onEdit();
          if (v == 'delete') onDelete();
        },
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, size: 18),
                SizedBox(width: 10),
                Text("Edit"),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 18, color: Colors.red),
                SizedBox(width: 10),
                Text("Hapus"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  final String title;
  final String submitText;
  final String initialName;
  final int initialPrice;
  final IconData initialIcon;

  const _ProductFormSheet({
    required this.title,
    required this.submitText,
    required this.initialName,
    required this.initialPrice,
    required this.initialIcon,
  });

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late IconData _icon;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _priceCtrl = TextEditingController(
      text: widget.initialPrice > 0 ? widget.initialPrice.toString() : '',
    );
    _icon = widget.initialIcon;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  int _toInt(String s) => int.tryParse(s.replaceAll('.', '').trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: "Nama Produk",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Harga (angka)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // ikon sederhana (opsional)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Ikon",
              style: TextStyle(
                color: Colors.black.withOpacity(0.65),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _IconPick(icon: Icons.shopping_bag, selected: _icon == Icons.shopping_bag, onTap: () => setState(() => _icon = Icons.shopping_bag)),
              _IconPick(icon: Icons.fastfood, selected: _icon == Icons.fastfood, onTap: () => setState(() => _icon = Icons.fastfood)),
              _IconPick(icon: Icons.coffee, selected: _icon == Icons.coffee, onTap: () => setState(() => _icon = Icons.coffee)),
              _IconPick(icon: Icons.cookie, selected: _icon == Icons.cookie, onTap: () => setState(() => _icon = Icons.cookie)),
              _IconPick(icon: Icons.local_drink, selected: _icon == Icons.local_drink, onTap: () => setState(() => _icon = Icons.local_drink)),
              _IconPick(icon: Icons.edit, selected: _icon == Icons.edit, onTap: () => setState(() => _icon = Icons.edit)),
            ],
          ),

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                final name = _nameCtrl.text.trim();
                final price = _toInt(_priceCtrl.text);

                if (name.isEmpty || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Nama dan harga wajib diisi.")),
                  );
                  return;
                }

                Navigator.pop(context, {"name": name, "price": price, "icon": _icon});
              },
              icon: const Icon(Icons.save),
              label: Text(widget.submitText),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal"),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconPick extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _IconPick({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1).withOpacity(0.15) : const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? const Color(0xFF6366F1) : Colors.black12),
        ),
        child: Icon(icon, color: selected ? const Color(0xFF6366F1) : Colors.black54),
      ),
    );
  }
}
