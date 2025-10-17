import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'database_service.dart';
import 'models.dart';

// Gerencia o CRUD de itens e a lógica de compra/venda.
class ItemsApi {
  final DatabaseService _db;

  ItemsApi(this._db);

  Router get router {
    final router = Router();
    
    // Lista todos os itens à venda
    router.get('/', _getItems);
    
    // Cria um novo item para vender
    router.post('/sell', _sellItem);
    
    // Simula a compra de um item
    router.post('/buy', _buyItem);

    // Atualiza um item
    router.put('/<itemId>', _updateItem);

    // Deleta um item
    router.delete('/<itemId>', _deleteItem);

    return router;
  }

  Future<Response> _getItems(Request request) async {
    // Pega os parâmetros da URL. Ex: /items?tipo=ajuda -> {'tipo': 'ajuda'}
    final params = request.url.queryParameters;
    final tipo = params['tipo'];
    final cpf = params['cpf']; // Parâmetro opcional para filtrar por CPF do vendedor

    List<Item> items;

    // Se o parâmetro 'tipo' foi fornecido e não está vazio...
    if (tipo != null && tipo.isNotEmpty) {
      print('API Info: Filtrando itens pelo tipo: $tipo');
      // ...chama a função de filtragem do banco de dados.
      items = await _db.getItemsByType(tipo);
    } 
    else if (cpf != null && cpf.isNotEmpty) {
      print('API Info: Filtrando itens pelo CPF do vendedor: $cpf');
      // ...chama a função de filtragem do banco de dados por CPF.
      items = await _db.getItemsBySellerCpf(cpf);
    }

    else {
      print('API Info: Buscando todos os itens.');
      // ...senão, chama a função que retorna todos os itens.
      items = await _db.getAllItems();
    }

    final itemsJson = items.map((item) => item.toJson()).toList();
    return Response.ok(jsonEncode(itemsJson), headers: {'Content-Type': 'application/json'});
  }

  Future<Response> _sellItem(Request request) async {
    // Em um app real, verificaríamos o token de autenticação aqui.
    try {
      final body = await request.readAsString();
      final item = Item.fromJson(jsonDecode(body));
      await _db.createItem(item);
      return Response(201,
          body: jsonEncode({
            'message': 'Item adicionado à venda!',
            'item': item.toJson()
          }),
          headers: {'Content-Type': 'application/json'});
    } catch (e) {
      return Response(400, body: jsonEncode({'error': 'Dados do item inválidos. Erro: $e'}));
    }
  }

  Future<Response> _buyItem(Request request) async {
    // Em um app real, verificaríamos o token de autenticação aqui.
    try {
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final itemId = data['itemId'];
      final buyerCpf = data['buyerCpf']; // CPF de quem está comprando

      if (itemId == null || buyerCpf == null) {
        return Response(400, body: jsonEncode({'error': 'itemId e buyerCpf são obrigatórios.'}));
      }

      final success = await _db.purchaseItem(itemId);

      if (success) {
        // Aqui você poderia adicionar lógicas como notificar o vendedor, etc.
        return Response.ok(jsonEncode({'message': 'Compra realizada com sucesso!'}));
      } else {
        return Response(404, body: jsonEncode({'error': 'Item não encontrado ou já topicoEncerrado.'}));
      }
    } catch (e) {
      return Response(500, body: jsonEncode({'error': 'Erro ao processar a compra.'}));
    }
  }

   Future<Response> _updateItem(Request request, String itemId) async {
    final body = await request.readAsString();
    final updatedData = jsonDecode(body);
    final item = await _db.updateItem(itemId, updatedData);
    if (item != null) {
      return Response.ok(jsonEncode(item.toJson()), headers: {'Content-Type': 'application/json'});
    }
    return Response.notFound(jsonEncode({'error': 'Item não encontrado para atualizar.'}));
  }

  Future<Response> _deleteItem(Request request, String itemId) async {
    final success = await _db.deleteItem(itemId);
    if (success) {
      return Response.ok(jsonEncode({'message': 'Item deletado com sucesso.'}));
    }
    return Response.notFound(jsonEncode({'error': 'Item não encontrado para deletar.'}));
  }
}
