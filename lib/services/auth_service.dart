import '../models/user_model.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  static final List<Map<String, dynamic>> _users = [
    {
      'id': '1',
      'name': 'Admin User',
      'email': 'admin@doit.com',
      'password': 'admin123',
      'role': 'admin',
      'createdAt': DateTime.now().toIso8601String(),
    },
    {
      'id': '2',
      'name': 'John Doe',
      'email': 'user@doit.com',
      'password': 'user123',
      'role': 'user',
      'createdAt': DateTime.now().toIso8601String(),
    },
  ];

  static final Uuid _uuid = const Uuid();

  Future<UserModel?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    try {
      final user = _users.firstWhere(
        (u) => u['email'] == email && u['password'] == password,
      );
      return UserModel.fromJson(user);
    } catch (e) {
      return null;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    final existingUser = _users.any((u) => u['email'] == email);
    if (existingUser) {
      return false;
    }

    _users.add({
      'id': _uuid.v4(),
      'name': name,
      'email': email,
      'password': password,
      'role': 'user',
      'createdAt': DateTime.now().toIso8601String(),
    });

    return true;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}