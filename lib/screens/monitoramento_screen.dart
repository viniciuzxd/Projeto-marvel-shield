import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../personagem.dart';
import 'dossie_screen.dart';

class MonitoramentoScreen extends StatefulWidget {
  const MonitoramentoScreen({super.key});

  @override
  State<MonitoramentoScreen> createState() => _MonitoramentoScreenState();
}

class _MonitoramentoScreenState extends State<MonitoramentoScreen> {
  List<Personagem> _alvosMonitorados = [];
  bool _carregando = true;
  final Random _rand = Random(); // Usado apenas para gerar IDs táticos visuais

  @override
  void initState() {
    super.initState();
    _carregarAlvos();
  }

  // Busca os dados no disco rígido do celular (Lógica mantida)
  Future<void> _carregarAlvos() async {
    final prefs = await SharedPreferences.getInstance();
    final listaSalva = prefs.getStringList('alvos_shield') ?? [];

    setState(() {
      _alvosMonitorados = listaSalva
          .map((item) => Personagem.fromJson(jsonDecode(item)))
          .toList();
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Estética Dark HUD
      appBar: AppBar(
        title: const Text('VIGILÂNCIA ATIVA',
            style: TextStyle(fontSize: 14, letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.redAccent)),
        backgroundColor: Colors.black,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.redAccent),
        // Barra de progresso contínua de varredura
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            color: Colors.redAccent.withAlpha(100),
            minHeight: 2,
          ),
        ),
      ),
      body: Column(
        children: [
          // Painel Tático Superior
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.redAccent.withAlpha(50))),
              color: Colors.redAccent.withAlpha(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('> STATUS: CONEXÃO SEGURA', style: TextStyle(color: Colors.redAccent, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                Text('ALVOS: ${_alvosMonitorados.length}', style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ],
            ),
          ),

          Expanded(
            child: _carregando
            // Estado de Loading Estilo Terminal
                ? Center(
              child: SizedBox(
                width: 200,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LinearProgressIndicator(color: Colors.redAccent, backgroundColor: Colors.white10),
                    const SizedBox(height: 15),
                    const Text('> LENDO MEMÓRIA SECRETA...', style: TextStyle(color: Colors.redAccent, fontSize: 10, letterSpacing: 2)),
                  ],
                ),
              ),
            )
                : _alvosMonitorados.isEmpty
            // Estado Vazio Cyberpunk
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.radar_sharp, color: Colors.white24, size: 60),
                  SizedBox(height: 20),
                  Text('> NENHUM ALVO SOB RASTREAMENTO.',
                      style: TextStyle(color: Colors.white54, letterSpacing: 1, fontSize: 12)),
                ],
              ),
            )
            // Lista de Alvos
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _alvosMonitorados.length,
              itemBuilder: (context, index) {
                final heroi = _alvosMonitorados[index];
                // Gera um ID visual falso baseado no índice para imersão
                final trackerId = 'TRK-${1000 + index}-${_rand.nextInt(99)}';

                return InkWell(
                  onTap: () async {
                    // Vai para o Dossiê e recarrega a lista quando voltar
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DossieScreen(heroi: heroi),
                      ),
                    );
                    _carregarAlvos();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: Colors.redAccent.withAlpha(50)),
                      borderRadius: BorderRadius.circular(2), // Quina viva
                    ),
                    child: Column(
                      children: [
                        // Cabeçalho do Card (ID e Status)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.redAccent.withAlpha(50))),
                            color: Colors.redAccent.withAlpha(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('SINAL: $trackerId', style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                              Row(
                                children: [
                                  Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                                  const SizedBox(width: 4),
                                  const Text('INTERCEPTADO', style: TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                ],
                              )
                            ],
                          ),
                        ),
                        // Corpo do Card (Imagem e Dados)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Foto com Filtro Vermelho Militar
                            Container(
                              width: 80,
                              height: 100,
                              decoration: BoxDecoration(
                                border: Border(right: BorderSide(color: Colors.redAccent.withAlpha(50))),
                                image: DecorationImage(
                                  image: NetworkImage(heroi.urlImagem),
                                  fit: BoxFit.cover,
                                  colorFilter: ColorFilter.mode(Colors.redAccent.withAlpha(50), BlendMode.colorBurn), // Filtro Tático
                                ),
                              ),
                            ),
                            // Informações Base
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      heroi.nome.toUpperCase(),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'OCUPAÇÃO:\n${heroi.ocupacao.toUpperCase()}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 9, color: Colors.white54, fontFamily: 'monospace', height: 1.5),
                                    ),
                                    const SizedBox(height: 12),
                                    // Barra visual de Sinal de Frequência
                                    Row(
                                      children: [
                                        const Icon(Icons.wifi_tethering_sharp, color: Colors.redAccent, size: 12),
                                        const SizedBox(width: 5),
                                        Expanded(child: Container(height: 1, color: Colors.redAccent.withAlpha(50))),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                            // Seta Tática
                            const Padding(
                              padding: EdgeInsets.only(top: 40.0, right: 10.0),
                              child: Icon(Icons.arrow_forward_ios_sharp, color: Colors.white24, size: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}