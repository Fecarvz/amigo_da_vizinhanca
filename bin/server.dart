import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:vizinhanca_backend/api_router.dart';

// Este arquivo é o ponto de entrada do nosso servidor.
// Ele inicializa o servidor e o faz "escutar" por requisições HTTP.
void main() async {
  // Define a porta do servidor. A variável de ambiente é útil para deploy.
  final port = int.parse(Platform.environment['PORT'] ?? '8080');

  // Cria uma instância do nosso roteador principal.
  final apiRouter = ApiRouter();

  // Cria um "pipeline" para as requisições.
  // 1. logRequests(): Imprime detalhes de cada requisição no console (ótimo para debug).
  // 2. apiRouter.handler: Direciona a requisição para o endpoint correto.
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(apiRouter.handler);

  // Inicia o servidor na porta e endereço definidos.
  final server = await io.serve(handler, 'localhost', port);

  print('✅ Servidor rodando em http://localhost:${server.port}');
  print('Pressione Ctrl+C para parar o servidor.');
}
