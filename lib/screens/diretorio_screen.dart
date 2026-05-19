import 'package:flutter/material.dart';
import '../marvel_api.dart';
import '../personagem.dart';
import 'dossie_screen.dart';

class DiretorioScreen extends StatefulWidget {
  const DiretorioScreen({super.key});
  @override
  State<DiretorioScreen> createState() => _DiretorioScreenState();
}

class _DiretorioScreenState extends State<DiretorioScreen> {
  final MarvelApi _api = MarvelApi();
  String _filtro = "";
  bool _exibirViloes = false; // Controle de catálogo ativo

  @override
  Widget build(BuildContext context) {
    // Define a lista base e as cores do painel baseadas no estado
    final listaBase = _exibirViloes ? _api.todosViloes : _api.herois;
    final listaFiltrada = listaBase.where((h) => h.nome.toLowerCase().contains(_filtro)).toList();
    final Color corTema = _exibirViloes ? Colors.redAccent : Colors.cyan;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
            _exibirViloes ? 'REGISTRO DE AMEAÇAS' : 'DIRETÓRIO DE ALIADOS',
            style: TextStyle(letterSpacing: 2, color: corTema, fontSize: 14, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: corTema),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            color: corTema.withAlpha(100),
            minHeight: 2,
          ),
        ),
      ),
      body: Column(
        children: [
          // Painel Superior de Busca e Controle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: corTema.withAlpha(15),
              border: Border(bottom: BorderSide(color: corTema.withAlpha(50))),
            ),
            child: Column(
              children: [
                // NOVO: Controle Segmentado Intuitivo
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white24),
                    borderRadius: BorderRadius.circular(2), // Linhas secas
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (_exibirViloes) setState(() { _exibirViloes = false; _filtro = ""; });
                          },
                          child: Container(
                            color: !_exibirViloes ? Colors.cyan.withAlpha(70) : Colors.transparent,
                            child: Center(
                              child: Text('AGENTES (HERÓIS)',
                                  style: TextStyle(
                                      color: !_exibirViloes ? Colors.white : Colors.white54,
                                      fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1
                                  )
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(width: 1, color: Colors.white24), // Divisória
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (!_exibirViloes) setState(() { _exibirViloes = true; _filtro = ""; });
                          },
                          child: Container(
                            color: _exibirViloes ? Colors.redAccent.withAlpha(70) : Colors.transparent,
                            child: Center(
                              child: Text('ALVOS (VILÕES)',
                                  style: TextStyle(
                                      color: _exibirViloes ? Colors.white : Colors.white54,
                                      fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1
                                  )
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                // Barra de Busca Estilo Terminal
                SizedBox(
                  height: 45,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: _exibirViloes ? '> INSERIR NOME DO ALVO...' : '> INSERIR NOME DO AGENTE...',
                      hintStyle: TextStyle(color: corTema.withAlpha(100), fontSize: 12),
                      filled: true,
                      fillColor: Colors.black,
                      prefixIcon: Icon(Icons.search_sharp, color: corTema, size: 20),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide(color: corTema.withAlpha(50))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: BorderSide(color: corTema)),
                    ),
                    style: TextStyle(color: corTema, fontSize: 14),
                    onChanged: (v) => setState(() => _filtro = v.toLowerCase()),
                  ),
                ),
              ],
            ),
          ),

          // Grid de Identificação de Personagens
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: listaFiltrada.length,
              itemBuilder: (context, i) {
                final personagem = listaFiltrada[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DossieScreen(heroi: personagem))),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: corTema.withAlpha(70)),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Tag de identificação tática no topo da imagem
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                          color: corTema.withAlpha(30),
                          child: Text(
                            _exibirViloes ? 'ALVO #${1000 + i}' : 'AGENTE #${1000 + i}',
                            style: TextStyle(color: corTema, fontSize: 9, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                          ),
                        ),
                        // Imagem do Personagem
                        Expanded(
                          child: Image.network(
                            personagem.urlImagem,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image_sharp, color: corTema.withAlpha(100), size: 50),
                          ),
                        ),
                        // Rodapé com o nome
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: corTema.withAlpha(70))),
                            color: Colors.black,
                          ),
                          child: Text(
                            personagem.nome.toUpperCase(),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1),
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