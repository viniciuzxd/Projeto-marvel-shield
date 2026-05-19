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
    // Define a lista base baseada no catálogo selecionado
    final listaBase = _exibirViloes ? _api.todosViloes : _api.herois;    final listaFiltrada = listaBase.where((h) => h.nome.toLowerCase().contains(_filtro)).toList();
    final Color corTema = _exibirViloes ? Colors.redAccent : Colors.cyan;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
            _exibirViloes ? 'CATÁLOGO VILÕES' : 'DIRETÓRIO HERÓIS',
            style: TextStyle(letterSpacing: 2, color: corTema)
        ),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: corTema),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: _exibirViloes ? 'Pesquisar vilão...' : 'Pesquisar herói...',
                      filled: true,
                      fillColor: Colors.white10,
                      prefixIcon: Icon(Icons.search, color: corTema),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                    style: TextStyle(color: corTema),
                    onChanged: (v) => setState(() => _filtro = v.toLowerCase()),
                  ),
                ),
                const SizedBox(width: 10),
                // Botão ao lado da pesquisa para acessar/alternar catálogo
                IconButton(
                  icon: Icon(_exibirViloes ? Icons.shield : Icons.gavel),
                  color: corTema,
                  onPressed: () {
                    setState(() {
                      _exibirViloes = !_exibirViloes;
                      _filtro = ""; // Limpa a busca ao mudar de lista
                    });
                  },
                  tooltip: _exibirViloes ? 'Ver Heróis' : 'Ver Vilões',
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 10, mainAxisSpacing: 10,
              ),
              itemCount: listaFiltrada.length,
              itemBuilder: (context, i) {
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DossieScreen(heroi: listaFiltrada[i]))),
                  child: Card(
                    color: Colors.white10,
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: corTema.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            child: Image.network(listaFiltrada[i].urlImagem, fit: BoxFit.cover),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(border: Border(top: BorderSide(color: corTema, width: 0.5))),
                          child: Text(
                            listaFiltrada[i].nome.toUpperCase(),
                            textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: corTema, fontWeight: FontWeight.bold, fontSize: 12),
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