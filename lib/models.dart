// Define as estruturas de dados (schemas) para Usuário e Item.
// Inclui métodos para converter os objetos para e de JSON, o que é
// essencial para a comunicação com o front-end.

class User {
  final String nome;
  final String email;
  final String senha; // Em um app real, isso seria o hash da senha
  final String cpf;
  final String? bloco;
  final String? descricao;

  User({
    required this.nome,
    required this.email,
    required this.senha,
    required this.cpf,
    this.bloco,
    this.descricao,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      nome: json['nome'],
      email: json['email'],
      senha: json['senha'],
      cpf: json['cpf'],
      bloco: json['bloco'] ?? null,
      descricao: json['descricao'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'email': email,
      // NUNCA retorne a senha para o front-end após o login/registro!
      // 'senha': senha, 
      'cpf': cpf,
      'bloco': bloco,
      'descricao': descricao,
    };
  }
}

class Item {
  final String id;
  final String nome;
  final String descricao;
  final String fotoUrl; // URL da imagem
  final String cpfVendedor;
  final String tipo;
  final double preco;
  bool topicoEncerrado;

  Item({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.fotoUrl,
    required this.cpfVendedor,
    required this.preco,
    required this.tipo,
    this.topicoEncerrado = false,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      // O ID é gerado no backend, então pode ser nulo no JSON inicial
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      nome: json['nome'],
      descricao: json['descricao'],
      fotoUrl: json['fotoUrl'],
      cpfVendedor: json['cpfVendedor'],
      preco: json['preco'] ?? 0.0,
      tipo: json['tipo'] ?? 'ajuda', // ajuda, servico ou doacao
      topicoEncerrado: json['topicoEncerrado'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'fotoUrl': fotoUrl,
      'cpfVendedor': cpfVendedor,
      'preco': preco,
      'topicoEncerrado': topicoEncerrado,
      'tipo': tipo
    };
  }
}
