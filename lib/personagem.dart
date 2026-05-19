class Personagem {
  final String nome;
  final String urlImagem;
  final Map<String, dynamic> powerstats;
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
    // ... (código original do fromJson permanece igual)
    return Personagem(
      nome: json['name'] ?? 'DESCONHECIDO',
      urlImagem: json['images']['lg'] ?? '',
      powerstats: json['powerstats'] ?? {},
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

  // --- NOVO: Construtor Easter Egg (Deadpool) ---
  // Cria o personagem corrompido com tudo '?????????' e stats 100
  factory Personagem.deadpoolEasterEgg() {
    return Personagem(
      nome: '?????????', // Nome quebrado
      // URL direta da imagem do Deadpool na API para manter a wibe
      urlImagem: 'https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/images/lg/213-deadpool.jpg',
      powerstats: {
        'intelligence': 100,
        'strength': 100,
        'speed': 100,
        'durability': 100,
        'power': 100,
        'combat': 100,
      },
      nomeReal: '?????????',
      localNascimento: '?????????',
      primeiraAparicao: '?????????',
      ocupacao: '?????????',
      alinhamento: 'bad', // Tratado como vilão para aparecer no catálogo vermelho
    );
  }
}