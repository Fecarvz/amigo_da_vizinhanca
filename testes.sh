#!/bin/bash

# ==============================================================================
# Script de Teste para a API do App da Vizinhança
#
# Instruções:
# 1. Certifique-se de que o servidor Dart esteja rodando em outra janela do terminal:
#    dart run bin/server.dart
#
# 2. Dê permissão de execução a este script:
#    chmod +x test_api.sh
#
# 3. Execute o script:
#    ./test_api.sh
#
# Opcional: Instale o 'jq' (https://stedolan.github.io/jq/) para formatar
# a saída JSON e deixá-la mais legível.
# ==============================================================================

# Variável com a URL base da nossa API
BASE_URL="http://localhost:8080"

# Função para checar se o jq está instalado e usar se disponível
function json_pretty {
  if command -v jq &> /dev/null
  then
    jq .
  else
    cat
  fi
}

echo "🚀 Iniciando os testes da API em $BASE_URL..."
echo "------------------------------------------------"

# --- Teste 1: Health Check ---
echo "✅ Teste 1: Verificando se o servidor está no ar (Health Check)..."
curl -s -X GET "$BASE_URL/health" | json_pretty
echo "------------------------------------------------"

# --- Teste 2: Registro de Usuários ---
echo "✅ Teste 2: Registrando um novo usuário (Ana)..."
curl -s -X POST "$BASE_URL/auth/register" \
-H "Content-Type: application/json" \
-d '{
  "nome": "Ana Souza",
  "email": "ana@email.com",
  "senha": "senha123",
  "cpf": "111.111.111-11",
  "bloco": "Bloco B, Apt 202",
  "descricao": "Oi, sou a Ana!"
}' | json_pretty
echo ""

echo "✅ Teste 2.1: Tentando registrar o mesmo usuário novamente (deve dar erro)..."
curl -s -X POST "$BASE_URL/auth/register" \
-H "Content-Type: application/json" \
-d '{"nome": "Ana Souza", "email": "ana@email.com", "senha": "senha123", "cpf": "111.111.111-11"}' \
| json_pretty
echo ""

echo "✅ Teste 2.2: Registrando um segundo usuário (Carlos)..."
curl -s -X POST "$BASE_URL/auth/register" \
-H "Content-Type: application/json" \
-d '{
  "nome": "Carlos Pereira",
  "email": "carlos@email.com",
  "senha": "senha456",
  "cpf": "222.222.222-22",
  "bloco": "Bloco C, Apt 303",
  "descricao": "Oi, sou o Carlos!"
}' | json_pretty
echo "------------------------------------------------"

# --- Teste 3: Login ---
echo "✅ Teste 3: Fazendo login com a Ana (credenciais corretas)..."
# Salvando o token (simulado) para uso futuro, embora não seja validado neste backend simples
TOKEN=$(curl -s -X POST "$BASE_URL/auth/login" \
-H "Content-Type: application/json" \
-d '{"email": "ana@email.com", "password": "senha123"}' \
| json_pretty | grep "token" | awk -F '"' '{print $4}')
echo "Token recebido: $TOKEN"
echo ""

echo "✅ Teste 3.1: Tentando fazer login com senha errada (deve dar erro)..."
curl -s -X POST "$BASE_URL/auth/login" \
-H "Content-Type: application/json" \
-d '{"email": "ana@email.com", "password": "senha_errada"}' \
| json_pretty
echo "------------------------------------------------"

# --- Teste 4: Criação de Itens ---
echo "✅ Teste 4: Ana colocando um item à venda (Bolo de Chocolate)..."
# Captura o ID do item criado para usar nos próximos testes
ITEM_ID_BOLO=$(curl -s -X POST "$BASE_URL/items/sell" \
-H "Content-Type: application/json" \
-d '{
  "nome": "Bolo de Chocolate",
  "descricao": "Delicioso bolo caseiro.",
  "fotoUrl": "http://example.com/bolo.jpg",
  "cpfVendedor": "111.111.111-11",
  "preco":50.5,
  "tipo":"servico"
}' | json_pretty | grep '"id"' | awk -F '"' '{print $4}')
echo "ID do Bolo criado: $ITEM_ID_BOLO"
echo ""

echo "✅ Teste 4.1: Ana postando um pedido de ajuda (Eletricista)"
ITEM_ID_AJUDA=$(curl -s -X POST "$BASE_URL/items/sell" \
-H "Content-Type: application/json" \
-d '{
  "nome": "Ajuda para encontrar eletricista.",
  "descricao": "Bom dia pessoa. Tudo bem? Alguém tem algum contato para eletricista?",
  "fotoUrl": "http://example.com/eletricista.jpg",
  "cpfVendedor": "111.111.111-11",
  "tipo":"ajuda"
}' | json_pretty | grep '"id"' | awk -F '"' '{print $4}')
echo "ID do Pedido de Ajuda criado: $ITEM_ID_AJUDA"
echo "------------------------------------------------"


# --- Teste 5: Listar Itens (Testes de Filtro por Tipo) ---
echo "✅ Teste 5: Listando todos os itens disponíveis (sem filtro)..."
curl -s -X GET "$BASE_URL/items" | json_pretty
echo ""

echo "✅ Teste 5.1: Listando apenas itens do tipo 'ajuda'..."
curl -s -X GET "$BASE_URL/items?tipo=ajuda" | json_pretty
echo ""

echo "✅ Teste 5.2: Listando apenas itens do tipo 'servico'..."
curl -s -X GET "$BASE_URL/items?tipo=servico" | json_pretty
echo ""

echo "✅ Teste 5.3: Listando apenas itens do tipo 'doacao' (deve estar vazio)..."
curl -s -X GET "$BASE_URL/items?tipo=doacao" | json_pretty
echo "------------------------------------------------"

# --- Teste 6: Compra de Item ---
echo "✅ Teste 6: Carlos comprando o Bolo de Chocolate da Ana..."
curl -s -X POST "$BASE_URL/items/buy" \
-H "Content-Type: application/json" \
-d '{
  "itemId": "'$ITEM_ID_BOLO'",
  "buyerCpf": "222.222.222-22"
}' | json_pretty
echo "------------------------------------------------"

# --- Teste 7: Verificar Lista de Itens Após a Compra ---
echo "✅ Teste 7: Listando itens novamente (Bolo de Chocolate não deve aparecer)..."
curl -s -X GET "$BASE_URL/items" | json_pretty
echo "------------------------------------------------"

# --- Teste 8: Histórico de Itens por CPF ---
echo "✅ Teste 8: Verificando o histórico de itens da Ana (deve incluir o bolo já vendido)..."
echo "A resposta deve conter o 'Bolo de Chocolate' (vendido) e o pedido de 'Ajuda para encontrar eletricista' (ativo)."
curl -s -X GET "$BASE_URL/items?cpf=111.111.111-11" | json_pretty
echo "------------------------------------------------"

echo "✅ Teste 8.1: Verificando o histórico de itens do Carlos (deve estar vazio)..."
curl -s -X GET "$BASE_URL/items?cpf=222.222.222-22" | json_pretty
echo "------------------------------------------------"


# --- Teste 9: Atualizar e Deletar ---
echo "✅ Teste 9: Atualizando a descrição do pedido de ajuda..."
curl -s -X PUT "$BASE_URL/items/$ITEM_ID_AJUDA" \
-H "Content-Type: application/json" \
-d '{
  "descricao": "Pessoal, alguém conhece um eletricista?! URGENTE!"
}' | json_pretty
echo "------------------------------------------------"

echo "✅ Teste 9.1: Deletando o pedido de ajuda"
curl -s -X DELETE "$BASE_URL/items/$ITEM_ID_AJUDA" | json_pretty
echo "------------------------------------------------"

echo "✅ Teste 9.2: Listando itens para confirmar a deleção do pedido de ajuda..."
curl -s -X GET "$BASE_URL/items" | json_pretty
echo "------------------------------------------------"

echo "✅ Teste 9.3: Deletando o usuário Carlos..."
curl -s -X DELETE "$BASE_URL/auth/user/222.222.222-22" | json_pretty
echo "------------------------------------------------"

echo "🏁 Testes finalizados!"