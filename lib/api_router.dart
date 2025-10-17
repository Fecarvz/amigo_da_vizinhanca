import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'auth_api.dart';
import 'items_api.dart';
import 'database_service.dart';

// Este arquivo centraliza todas as rotas da nossa aplicação.
// Ele funciona como um "guarda de trânsito", direcionando as requisições
// para os controladores específicos (AuthApi, ItemsApi, etc.).
class ApiRouter {
  final DatabaseService _db;
  final AuthApi _authApi;
  final ItemsApi _itemsApi;

  ApiRouter()
      : _db = DatabaseService(),
        _authApi = AuthApi(DatabaseService()),
        _itemsApi = ItemsApi(DatabaseService());

  Handler get handler {
    final router = Router();

    // Monta as rotas de autenticação (ex: /auth/register, /auth/login)
    router.mount('/auth', _authApi.router);

    // Monta as rotas de itens (ex: /items/, /items/comprar)
    router.mount('/items', _itemsApi.router);

    // Endpoint de "health check" para verificar se a API está no ar.
    router.get('/health', (Request request) {
      return Response.ok('{"status": "ok"}',
          headers: {'Content-Type': 'application/json'});
    });

    // Handler para rotas não encontradas
    router.all('/<.*>', (Request request) {
      return Response.notFound('Endpoint não encontrado.');
    });

    return router;
  }
}
