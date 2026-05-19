import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'personagem.dart';

class MarvelApi {
  // Padrão Singleton: Garante que só exista uma instância da API rodando no app
  static final MarvelApi _instancia = MarvelApi._interno();
  factory MarvelApi() => _instancia;
  MarvelApi._interno();

  final String urlConfig = 'https://akabab.github.io/superhero-api/api/all.json';

  bool isLoaded = false;
  List<Personagem> herois = []; // Apenas 'good'
  List<Personagem> viloesMapa = []; // Apenas 'bad' (Sorteados 1x)
  List<Personagem> agentesMensagens = []; // Aliados para o chat

  // Sistema de Notificação e Chat
  ValueNotifier<int> novasMensagens = ValueNotifier(0);
  ValueNotifier<int> atualizadorDeChat = ValueNotifier(0);
  List<Map<String, dynamic>> chatHistory = [];
  Timer? _timerMensagens;

  final List<String> locaisDeRisco = ['NOVA YORK', 'LATVERIA', 'WAKANDA', 'LONDRES', 'MADRIPOOR', 'ESPAÇO PROFUNDO'];
  final List<String> comunicacoes = [
    'Solicitando suporte aéreo no setor 7.',
    'Alvo avistado. Iniciando perseguição.',
    'Anomalia temporal detectada nas coordenadas.',
    'A movimentação civil foi contida. Área segura.',
    'Câmbio, S.H.I.E.L.D. Precisamos de extração médica.',
  ];

  Future<void> carregarDadosGlobais() async {
    if (isLoaded) return; // Se já carregou, não faz de novo

    final resposta = await http.get(Uri.parse(urlConfig));
    if (resposta.statusCode == 200) {
      List lista = jsonDecode(resposta.body);

      // Filtra Marvel
      List marvel = lista.where((h) => h['biography']['publisher'] == 'Marvel Comics' && h['images']['lg'] != null).toList();

      // Separação Tática: Heróis vs Vilões
      List good = marvel.where((h) => h['biography']['alignment'] == 'good').toList();
      List bad = marvel.where((h) => h['biography']['alignment'] == 'bad').toList();

      good.sort((a, b) => b['powerstats']['power'].compareTo(a['powerstats']['power']));
      herois = good.map((json) => Personagem.fromJson(json)).toList();

      // Sorteia vilões para o Mapa UMA ÚNICA VEZ
      bad.shuffle();
      viloesMapa = bad.take(5).map((json) => Personagem.fromJson(json)).toList();

      // Sorteia agentes para simular as mensagens
      List ag = List.from(good)..shuffle();
      agentesMensagens = ag.take(5).map((json) => Personagem.fromJson(json)).toList();

      // Mensagem inicial de Boas-vindas
      chatHistory.add({
        'msg': 'SISTEMA: Encriptação AES-256 ativa. Canal de escuta militar aberto.',
        'isShield': true,
        'nome': 'BASE S.H.I.E.L.D.',
        'foto': null
      });

      _iniciarGeradorDeMensagens();
      isLoaded = true;
    }
  }

  void _iniciarGeradorDeMensagens() {
    if (_timerMensagens != null) return;
    // Roda a cada 60 segundos
    _timerMensagens = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (agentesMensagens.isNotEmpty) {
        agentesMensagens.shuffle();
        comunicacoes.shuffle();

        chatHistory.insert(0, { // Insere no topo da lista
          'msg': comunicacoes.first,
          'isShield': false,
          'nome': agentesMensagens.first.nome,
          'foto': agentesMensagens.first.urlImagem
        });

        novasMensagens.value++; // Apita a notificação no Dashboard
        atualizadorDeChat.value++; // Atualiza a tela de chat se estiver aberta
      }
    });
  }

  void limparNotificacoes() => novasMensagens.value = 0;
}