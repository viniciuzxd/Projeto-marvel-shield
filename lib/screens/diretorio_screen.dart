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

  @override
  Widget build(BuildContext context) {
    // Busca a lista que já foi baixada no Dashboard
    final listaFiltrada = _api.herois.where((h) => h.nome.toLowerCase().contains(_filtro)).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('DIRETÓRIO HERÓIS', style: TextStyle(letterSpacing: 2)), backgroundColor: Colors.black),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Pesquisar herói...', filled: true, fillColor: Colors.white10,
                prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
              style: const TextStyle(color: Colors.cyan),
              onChanged: (v) => setState(() => _filtro = v.toLowerCase()),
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
                      side: BorderSide(color: Colors.cyan.withOpacity(0.3)),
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
                          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.cyan, width: 0.5))),
                          child: Text(
                            listaFiltrada[i].nome.toUpperCase(),
                            textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold, fontSize: 12),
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