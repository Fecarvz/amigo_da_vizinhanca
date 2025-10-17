# **Backend para App de Vendas na Vizinhança**

Este é um servidor backend completo, escrito em Dart, projetado para ser consumido por um aplicativo front-end em Flutter.

## **Como Executar o Projeto**

1. **Instale o Dart SDK:** Se você já desenvolve com Flutter, o Dart já está instalado. Se não, [siga as instruções oficiais](https://dart.dev/get-dart).  
2. **Baixe as dependências:** Navegue até a pasta raiz do projeto no terminal e execute:  
   dart pub get

3. **Inicie o servidor:**  
   dart run bin/server.dart

O servidor estará rodando em http://localhost:8080.

## **Endpoints da API**

Aqui estão os endpoints disponíveis e como seu app Flutter pode interagir com eles.

### **Autenticação e Usuários (/auth)**

* **POST /auth/register**: Registra um novo usuário.  
  * **Corpo (JSON):**  
    {  
      "nome": "João da Silva",  
      "email": "joao@email.com",  
      "senha": "senha123",  
      "cpf": "123.456.789-00",  
      "bloco": "Bloco A, Apt 101",  
      "descricao": "Olá, sou o João e adoro jardinagem\!"  
    }

  * **Resposta (Sucesso 201):**  
    {  
      "message": "Usuário criado com sucesso\!",  
      "user": { /\* dados do usuário sem a senha \*/ }  
    }

* **POST /auth/login**: Autentica um usuário.  
  * **Corpo (JSON):**  
    {  
      "email": "joao@email.com",  
      "password": "senha123"  
    }

  * **Resposta (Sucesso 200):**  
    {  
      "message": "Login bem-sucedido\!",  
      "user": { /\* dados do usuário \*/ },  
      "token": "fake-jwt-token-for-123.456.789-00"  
    }

  * **Observação:** O token deve ser salvo no app Flutter (usando shared\_preferences, por exemplo) e enviado em todas as requisições futuras que exigem autenticação.  
* **GET /auth/user/{cpf}**: Retorna os dados de um usuário específico.  
* **PUT /auth/user/{cpf}**: Atualiza os dados de um usuário.  
* **DELETE /auth/user/{cpf}**: Deleta um usuário.

### **Itens e Transações (/items)**

* **GET /items**: Lista todos os itens disponíveis para venda.  
* **POST /items/sell**: Coloca um novo item à venda.  
  * **Corpo (JSON):**  
    {  
        "nome": "Bolo de Cenoura",  
        "descricao": "Feito com ingredientes frescos, serve 8 pessoas.",  
        "fotoUrl": "\[https://url.da.imagem.com/bolo.jpg\](https://url.da.imagem.com/bolo.jpg)",  
        "cpfVendedor": "123.456.789-00"  
    }

* **POST /items/buy**: Realiza a compra de um item.  
  * **Corpo (JSON):**  
    {  
        "itemId": "1678886400000",  
        "buyerCpf": "987.654.321-99"  
    }

* **PUT /items/{itemId}**: Atualiza um item.  
* **DELETE /items/{itemId}**: Deleta um item.

## **Próximos Passos e Boas Práticas**

1. **Banco de Dados Real:** Substitua o DatabaseService para usar um banco de dados persistente como **PostgreSQL** (com o pacote postgres) ou um BaaS como **Firebase Firestore** (pacote googleapis).  
2. **Autenticação com JWT:** Em vez de um token falso, use o pacote dart\_jsonwebtoken para gerar e validar tokens JWT (JSON Web Tokens) no login e em cada requisição autenticada.  
3. **Gerenciamento de Fotos:** Para o campo fotoUrl, o fluxo ideal é:  
   * O app Flutter faz o upload da imagem para um serviço de armazenamento de objetos (como **Firebase Storage**, **AWS S3** ou **Cloudinary**).  
   * O serviço de armazenamento retorna uma URL pública para a imagem.  
   * O app Flutter envia essa URL no corpo da requisição POST /items/sell.  
4. **Validação de Dados:** Adicione validações mais robustas para os dados de entrada (ex: verificar se o email é válido, se o CPF tem o formato correto) usando pacotes como o validators.  
5. **Tratamento de Erros:** Melhore as mensagens de erro para serem mais específicas e úteis para o desenvolvedor do front-end.

Esta estrutura fornece uma base sólida e escalável para o seu projeto.