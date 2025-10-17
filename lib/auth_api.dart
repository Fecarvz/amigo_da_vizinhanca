import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'database_service.dart';
import 'models.dart';

// Gerencia o CRUD de usuários e os processos de login/registro.
class AuthApi {
  final DatabaseService _db;

  AuthApi(this._db);

  Router get router {
    final router = Router();

    // Rota para registrar um novo usuário
    router.post('/register', _register);

    // Rota para fazer login
    router.post('/login', _login);

    // Rota para obter um usuário pelo CPF
    router.get('/user/<cpf>', _getUser);

    // Rota para atualizar um usuário
    router.put('/user/<cpf>', _updateUser);

    // Rota para deletar um usuário
    router.delete('/user/<cpf>', _deleteUser);

    return router;
  }

  // --- Handlers (Controladores) ---

  Future<Response> _register(Request request) async {
    try {
      final body = await request.readAsString();
      final user = User.fromJson(jsonDecode(body));

      final success = await _db.createUser(user);

      if (success) {
        return Response(201, // 201 Created
            body: jsonEncode({
              'message': 'Usuário criado com sucesso!',
              'user': user.toJson()
            }),
            headers: {'Content-Type': 'application/json'});
      } else {
        return Response(409, // 409 Conflict
            body: jsonEncode({'error': 'Usuário com este CPF ou Email já existe.'}),
            headers: {'Content-Type': 'application/json'});
      }
    } catch (e) {
      return Response(400, // 400 Bad Request
          body: jsonEncode({'error': 'Dados inválidos. Erro: $e'}),
          headers: {'Content-Type': 'application/json'});
    }
  }

  Future<Response> _login(Request request) async {
     try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final email = data['email'];
      final password = data['password'];

      if (email == null || password == null) {
        return Response(400, body: jsonEncode({'error': 'Email e senha são obrigatórios.'}));
      }

      final user = await _db.loginUser(email, password);

      if (user != null) {
        // Em um app real, aqui você geraria e retornaria um token JWT.
        return Response.ok(jsonEncode({
          'message': 'Login bem-sucedido!',
          'user': user.toJson(),
          'token': 'fake-jwt-token-for-${user.cpf}' // Token simulado
        }),
        headers: {'Content-Type': 'application/json'});
      } else {
        return Response(401, // 401 Unauthorized
            body: jsonEncode({'error': 'Email ou senha inválidos.'}),
            headers: {'Content-Type': 'application/json'});
      }
    } catch (e) {
      return Response(500, body: jsonEncode({'error': 'Erro interno no servidor.'}));
    }
  }

  Future<Response> _getUser(Request request, String cpf) async {
    final user = await _db.getUserByCpf(cpf);
    if (user != null) {
      return Response.ok(jsonEncode(user.toJson()), headers: {'Content-Type': 'application/json'});
    }
    return Response.notFound(jsonEncode({'error': 'Usuário não encontrado.'}));
  }

  Future<Response> _updateUser(Request request, String cpf) async {
    final body = await request.readAsString();
    final updatedData = jsonDecode(body);
    final user = await _db.updateUser(cpf, updatedData);
    if (user != null) {
      return Response.ok(jsonEncode(user.toJson()), headers: {'Content-Type': 'application/json'});
    }
    return Response.notFound(jsonEncode({'error': 'Usuário não encontrado para atualizar.'}));
  }

  Future<Response> _deleteUser(Request request, String cpf) async {
    final success = await _db.deleteUser(cpf);
    if (success) {
      return Response.ok(jsonEncode({'message': 'Usuário deletado com sucesso.'}));
    }
    return Response.notFound(jsonEncode({'error': 'Usuário não encontrado para deletar.'}));
  }
}
