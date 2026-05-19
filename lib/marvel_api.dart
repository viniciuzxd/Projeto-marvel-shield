import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'personagem.dart';

class MarvelApi {
  static final MarvelApi _instancia = MarvelApi._interno();
  factory MarvelApi() => _instancia;
  MarvelApi._interno();

  final String urlConfig = 'https://akabab.github.io/superhero-api/api/all.json';

  bool isLoaded = false;
  List<Personagem> herois = [];
  List<Personagem> todosViloes = [];
  List<Personagem> viloesMapa = [];
  List<Personagem> agentesMensagens = [];

  ValueNotifier<int> novasMensagens = ValueNotifier(0);
  ValueNotifier<int> atualizadorDeChat = ValueNotifier(0);
  List<Map<String, dynamic>> chatHistory = [];
  Timer? _timerMensagens;

  final List<String> locaisDeRisco = ['NOVA YORK', 'LATVERIA', 'WAKANDA', 'LONDRES', 'MADRIPOOR', 'ESPAÇO PROFUNDO'];

  // MODIFICADO: Banco de dados de transmissões expandido com mais opções aleatórias
  final List<String> comunicacoes = [
    'Solicitando suporte aéreo no setor 7.',
    'Alvo avistado. Iniciando perseguição tática.',
    'Anomalia temporal detectada nas coordenadas registradas.',
    'A movimentação civil foi contida. Área sob controle.',
    'Câmbio, S.H.I.E.L.D. Precisamos de extração médica imediata.',
    'Frequência criptografada interceptada. Possível atividade remanescente da Hidra.',
    'Artefato de origem desconhecida emitindo radiação gama. Isolando o perímetro.',
    'Reforços solicitados no Triskelion em caráter de urgência.',
    'Quinjet pronto para decolagem no hangar 03. Aguardando plano de voo.',
    'Diretor Fury solicitando relatório completo das últimas ameaças detectadas.',
    'Sinais vitais do agente de campo oscilando. Enviando equipe de resgate.',
    'Pulsos eletromagnéticos de alta intensidade detectados na região de Sokovia.',
    'Varredura de satélite indica assinatura energética altamente incomum na órbita.',
    'Alerta de intrusão mágica emitido nas proximidades do Sanctum Sanctorum.'
  ];

  Future<void> carregarDadosGlobais() async {
    if (isLoaded) return;

    final dp = Personagem.deadpoolEasterEgg();
    _forcarMonitoramentoDeadpool(dp);

    final resposta = await http.get(Uri.parse(urlConfig));
    if (resposta.statusCode == 200) {
      List lista = jsonDecode(resposta.body);

      List marvel = lista.where((h) => h['biography']['publisher'] == 'Marvel Comics' && h['images']['lg'] != null && h['name'] != 'Deadpool').toList();

      List good = marvel.where((h) => h['biography']['alignment'] == 'good').toList();
      List bad = marvel.where((h) => h['biography']['alignment'] == 'bad').toList();

      good.sort((a, b) => b['powerstats']['power'].compareTo(a['powerstats']['power']));
      herois = good.map((json) => Personagem.fromJson(json)).toList();

      bad.sort((a, b) => b['powerstats']['power'].compareTo(a['powerstats']['power']));
      todosViloes = bad.map((json) => Personagem.fromJson(json)).toList();

      todosViloes.insert(0, dp);

      bad.shuffle();
      viloesMapa = bad.take(5).map((json) => Personagem.fromJson(json)).toList();

      List ag = List.from(good)..shuffle();
      agentesMensagens = ag.take(5).map((json) => Personagem.fromJson(json)).toList();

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

  Future<void> _forcarMonitoramentoDeadpool(Personagem dp) async {
    final prefs = await SharedPreferences.getInstance();
    final listaSalva = prefs.getStringList('alvos_shield') ?? [];

    bool jahExiste = listaSalva.any((item) => jsonDecode(item)['name'] == dp.nome);

    if (!jahExiste) {
      final erroMap = {
        'name': dp.nome,
        'images': {'lg': dp.urlImagem},
        'powerstats': dp.powerstats,
        'biography': {
          'fullName': dp.nomeReal,
          'placeOfBirth': dp.localNascimento,
          'firstAppearance': dp.primeiraAparicao,
          'alignment': dp.alinhamento,
        },
        'work': {
          'occupation': dp.ocupacao,
        }
      };
      listaSalva.add(jsonEncode(erroMap));
      await prefs.setStringList('alvos_shield', listaSalva);
    }
  }

  void _iniciarGeradorDeMensagens() {
    if (_timerMensagens != null) return;

    // Mantém o loop enviando mensagens dos agentes de campo a cada 60 segundos
    _timerMensagens = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (agentesMensagens.isNotEmpty) {
        agentesMensagens.shuffle();
        comunicacoes.shuffle();

        chatHistory.insert(0, {
          'msg': comunicacoes.first,
          'isShield': false,
          'nome': agentesMensagens.first.nome,
          'foto': agentesMensagens.first.urlImagem
        });

        novasMensagens.value++;
        atualizadorDeChat.value++;
      }
    });

    // --- NOVO EASTER EGG: Transmissão do J.A.R.V.I.S. após 1m30s de sistema iniciado ---
    Timer(const Duration(minutes: 1, seconds: 30), () {
      chatHistory.insert(0, {
        'msg': 'PROTOCOLO URGENTE STARK: Conexão externa estabelecida. Transmitindo aviso prioritário: O DOOM ESTÁ PRÓXIMO.',
        'isShield': false, // Exibe do lado esquerdo estilizado como canal externo
        'nome': 'J.A.R.V.I.S.',
        'foto': 'https://robohash.org/jarvis.png?set=set1&bgset=bg1' // Avatar digital gerado dinamicamente para o J.A.R.V.I.S.
      });

      novasMensagens.value++; // Notifica o Badge no Dashboard
      atualizadorDeChat.value++; // Atualiza instantaneamente a tela de mensagens
    });
  }

  void limparNotificacoes() => novasMensagens.value = 0;
}