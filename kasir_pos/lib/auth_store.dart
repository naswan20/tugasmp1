class AuthStore {
  // Penyimpanan sementara (in-memory). Nanti bisa diganti Hive/SQLite.
  static final List<Map<String, String>> _users = [];

  static bool register({
    required String name,
    required String username,
    required String password,
  }) {
    name = name.trim();
    username = username.trim().toLowerCase();
    password = password.trim();

    if (name.isEmpty || username.isEmpty || password.isEmpty) return false;

    final exists = _users.any((u) => u['username'] == username);
    if (exists) return false;

    _users.add({
      "name": name,
      "username": username,
      "password": password,
    });
    return true;
  }

  static Map<String, String>? login({
    required String username,
    required String password,
  }) {
    username = username.trim().toLowerCase();
    password = password.trim();

    // Demo akun
    if (username == "kasir" && password == "12345") {
      return {"name": "Kasir", "username": "kasir"};
    }

    final user = _users.cast<Map<String, String>?>().firstWhere(
          (u) => u?['username'] == username && u?['password'] == password,
          orElse: () => null,
        );

    if (user == null) return null;
    return {"name": user["name"]!, "username": user["username"]!};
  }

  static bool exists(String username) {
    username = username.trim().toLowerCase();
    return _users.any((u) => u['username'] == username);
  }
}
