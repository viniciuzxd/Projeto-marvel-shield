class Personagem {
  final String nome;
  final String urlImagem;
  final Map<String, dynamic> powerstats;

  // NOVOS CAMPOS PARA A LORE
  final String nomeReal;
  final String localNascimento;
  final String primeiraAparicao;
  final String ocupacao;
  final String alinhamento;

  Personagem({
    required this.nome,
    required this.urlImagem,
    required this.powerstats,
    required this.nomeReal,
    required this.localNascimento,
    required this.primeiraAparicao,
    required this.ocupacao,
    required this.alinhamento,
  });

  factory Personagem.fromJson(Map<String, dynamic> json) {
    return Personagem(
      nome: json['name'] ?? 'DESCONHECIDO',
      urlImagem: json['images']['lg'] ?? '',
      powerstats: json['powerstats'] ?? {},
      // Mapeando a biografia e trabalho da API
      nomeReal: json['biography']['fullName'] == "" || json['biography']['fullName'] == null
          ? json['name']
          : json['biography']['fullName'],
      localNascimento: json['biography']['placeOfBirth'] == "-" || json['biography']['placeOfBirth'] == null
          ? 'Desconhecido'
          : json['biography']['placeOfBirth'],
      primeiraAparicao: json['biography']['firstAppearance'] == "-" || json['biography']['firstAppearance'] == null
          ? 'Dado Classificado'
          : json['biography']['firstAppearance'],
      ocupacao: json['work']['occupation'] == "-" || json['work']['occupation'] == null
          ? 'Desconhecida'
          : json['work']['occupation'],
      alinhamento: json['biography']['alignment'] ?? 'neutral',
    );
  }
}