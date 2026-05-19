import 'package:flutter/material.dart';
import 'dart:math';
import '../marvel_api.dart';
import 'dossie_screen.dart';

class MapaScreen extends StatelessWidget {
  MapaScreen({super.key});

  final MarvelApi _api = MarvelApi();
  final Random _rand = Random();

  // Função puramente visual para gerar coordenadas táticas imersivas
  String _gerarCoordenadas() {
    final lat = (_rand.nextDouble() * 180 - 90).toStringAsFixed(4);
    final lon = (_rand.nextDouble() * 360 - 180).toStringAsFixed(4);
    return 'LAT: $lat  |  LON: $lon';
  }

  @override
  Widget build(BuildContext context) {
    final viloes = _api.viloesMapa;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MAPA ESTRATÉGICO', style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        centerTitle: true,
        // Barra de progresso contínua para simular a varredura do satélite
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            color: Colors.cyan.withAlpha(150),
            minHeight: 2,
          ),
        ),
      ),
      backgroundColor: Colors.black,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // HUD Header: Status do Satélite
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.cyan.withAlpha(50))),
              color: Colors.cyan.withAlpha(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('> UPLINK SATÉLITE: ESTÁVEL', style: TextStyle(color: Colors.cyan, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Container(
                        width: 8, height: 8,
                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.redAccent, blurRadius: 4)])
                    ),
                    const SizedBox(width: 6),
                    Text('${viloes.length} ALVOS ATIVOS', style: const TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ],
                )
              ],
            ),
          ),

          // Lista de Alvos em formato de Cartão de Monitoramento
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: viloes.length,
              itemBuilder: (context, index) {
                String local = _api.locaisDeRisco[index % _api.locaisDeRisco.length];
                String coords = _gerarCoordenadas();
                // Tenta pegar a força do alvo para a barra de ameaça, ou assume 50 se não houver
                int forca = int.tryParse(viloes[index].powerstats['power'].toString()) ?? 50;

                return InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DossieScreen(heroi: viloes[index]))),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(color: Colors.white10),
                      borderRadius: BorderRadius.circular(2), // Bordas secas/táticas
                    ),
                    child: Column(
                      children: [
                        // Cabeçalho de Identificação do Cartão
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          color: Colors.white.withAlpha(10), // Fundo translúcido muito leve
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('ID ALVO: #00${index + 7}${_rand.nextInt(99)}', style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                              const Icon(Icons.satellite_alt_sharp, color: Colors.cyan, size: 14),
                            ],
                          ),
                        ),
                        // Corpo do Cartão (Dados da Varredura)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Imagem com Sobreposição de Mira
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 70, height: 70,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.redAccent.withAlpha(100)),
                                      borderRadius: BorderRadius.circular(2),
                                      image: DecorationImage(image: NetworkImage(viloes[index].urlImagem), fit: BoxFit.cover),
                                    ),
                                  ),
                                  // Retícula de mira minimalista (target)
                                  Icon(Icons.center_focus_weak_sharp, size: 85, color: Colors.redAccent.withAlpha(200)),
                                ],
                              ),
                              const SizedBox(width: 15),
                              // Informações Táticas
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(viloes[index].nome.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1)),
                                    const SizedBox(height: 6),
                                    Text('LOC: $local\n$coords', style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.6, fontFamily: 'monospace')),
                                    const SizedBox(height: 10),
                                    // Mini-barra de Ameaça Baseada no 'Power'
                                    Row(
                                      children: [
                                        const Text('NÍVEL AMEAÇA: ', style: TextStyle(color: Colors.white38, fontSize: 8, fontWeight: FontWeight.bold)),
                                        Expanded(
                                          child: Container(
                                            height: 4,
                                            color: Colors.white10,
                                            alignment: Alignment.centerLeft,
                                            child: FractionallySizedBox(
                                              widthFactor: forca / 100,
                                              child: Container(
                                                color: forca > 80 ? Colors.redAccent : Colors.cyan, // Vermelho se for muito forte, Ciano se for padrão
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                              // Ícone lateral de navegação
                              const Align(
                                alignment: Alignment.center,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 25.0),
                                  child: Icon(Icons.arrow_forward_ios_sharp, color: Colors.white24, size: 16),
                                ),
                              ),
                            ],
                          ),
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