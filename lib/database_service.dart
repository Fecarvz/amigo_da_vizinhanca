import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'models.dart';

// Esta classe simula um banco de dados em memória.
// Em um projeto real, você substituiria a lógica aqui para se conectar
// a um banco de dados de verdade (PostgreSQL, MySQL, Firebase Firestore, etc.).
// A vantagem é que o resto da sua API não precisaria mudar.
class DatabaseService {
  // Padrão Singleton para garantir uma única instância do "banco de dados"
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final List<User> _users = [];
  final List<Item> _items = [];

  // --- Funções de Hashing de Senha ---
  String _hashPassword(String password) {
    final bytes = utf8.encode(password); // Converte a senha para bytes
    final digest = sha256.convert(bytes); // Aplica o hash SHA-256
    return digest.toString();
  }

  // --- CRUD de Usuários ---

  Future<bool> createUser(User user) async {
    if (_users.any((u) => u.cpf == user.cpf || u.email == user.email)) {
      return false; // Usuário já existe
    }
    final hashedPassword = _hashPassword(user.senha);
    final newUser = User(
      nome: user.nome,
      email: user.email,
      senha: hashedPassword, // Salva o hash, não a senha original
      cpf: user.cpf,
      bloco: user.bloco,
      descricao: user.descricao,
    );
    _users.add(newUser);
    print('DB Info: Usuário ${newUser.nome} adicionado.');
    return true;
  }

  Future<User?> loginUser(String email, String password) async {
    final hashedPassword = _hashPassword(password);
    final user = _users.firstWhere(
      (u) => u.email == email && u.senha == hashedPassword,
      orElse: () => User(nome: '', email: '', senha: '', cpf: '', bloco: '', descricao: ''),
    );
    return user.cpf.isNotEmpty ? user : null;
  }
  
  Future<User?> getUserByCpf(String cpf) async {
    try {
      return _users.firstWhere((user) => user.cpf == cpf);
    } catch (e) {
      return null;
    }
  }

  Future<User?> updateUser(String cpf, Map<String, dynamic> data) async {
    final userIndex = _users.indexWhere((user) => user.cpf == cpf);
    if (userIndex != -1) {
      final currentUser = _users[userIndex];
      final updatedUser = User(
        nome: data['nome'] ?? currentUser.nome,
        email: data['email'] ?? currentUser.email,
        senha: currentUser.senha, // Senha não deve ser alterada aqui
        cpf: currentUser.cpf,
        bloco: data['bloco'] ?? currentUser.bloco,
        descricao: data['descricao'] ?? currentUser.descricao,
      );
      _users[userIndex] = updatedUser;
      return updatedUser;
    }
    return null;
  }

  Future<bool> deleteUser(String cpf) async {
    final initialLength = _users.length;
    _users.removeWhere((user) => user.cpf == cpf);
    return _users.length < initialLength;
  }

  // --- CRUD de Itens ---

  Future<void> createItem(Item item) async {
    _items.add(item);
     print('DB Info: Item ${item.nome} adicionado.');
  }

  Future<List<Item>> getAllItems() async {
    // Retorna apenas itens que não foram fechados
    return _items.where((item) => !item.topicoEncerrado).toList();
  }
  Future<List<Item>> getItemsByType(String tipo) async {
    final tipoLower = tipo.toLowerCase();
    return _items
        .where((item) => item.tipo.toLowerCase() == tipoLower && !item.topicoEncerrado)
        .toList();
  }

  Future<List<Item>> getItemsBySellerCpf(String cpf) async {
    // Retorna todo o histórico do vendedor (itens ativos e encerrados).
    return _items.where((item) => item.cpfVendedor == cpf).toList();
  }
  
  // Método utilitário para testes: limpa os dados em memória.
  Future<void> clear() async {
    _users.clear();
    _items.clear();
  }

  Future<bool> purchaseItem(String itemId) async {
    final itemIndex = _items.indexWhere((item) => item.id == itemId && !item.topicoEncerrado);
    if (itemIndex != -1) {
      _items[itemIndex].topicoEncerrado = true;
       print('DB Info: Item de ID $itemId foi encerrado.');
      return true;
    }
    return false;
  }

  Future<Item?> updateItem(String itemId, Map<String, dynamic> data) async {
    final itemIndex = _items.indexWhere((item) => item.id == itemId);
    if (itemIndex != -1) {
      final currentItem = _items[itemIndex];
      final updatedItem = Item(
        id: currentItem.id,
        nome: data['nome'] ?? currentItem.nome,
        descricao: data['descricao'] ?? currentItem.descricao,
        fotoUrl: data['fotoUrl'] ?? currentItem.fotoUrl,
        cpfVendedor: currentItem.cpfVendedor,
        preco: data['preco'] ?? currentItem.preco,
        topicoEncerrado: data['topicoEncerrado'] ?? currentItem.topicoEncerrado,
        tipo: data['tipo'] ?? currentItem.tipo
      );
      _items[itemIndex] = updatedItem;
      return updatedItem;
    }
    return null;
  }

  Future<bool> deleteItem(String itemId) async {
    final initialLength = _items.length;
    _items.removeWhere((item) => item.id == itemId);
    return _items.length < initialLength;
  }
}
