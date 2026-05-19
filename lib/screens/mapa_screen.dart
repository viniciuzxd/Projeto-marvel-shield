import 'package:flutter/material.dart';
import '../marvel_api.dart';
import 'dossie_screen.dart';

class MapaScreen extends StatelessWidget {
  MapaScreen({super.key});

  final MarvelApi _api = MarvelApi();

  @override
  Widget build(BuildContext context) {
    final viloes = _api.viloesMapa; // Pega os mesmos vilões sorteados no começo

    return Scaffold(
      appBar: AppBar(title: const Text('MAPA DE AMEAÇAS', style: TextStyle(letterSpacing: 2)), backgroundColor: Colors.black),
      backgroundColor: Colors.black,
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: viloes.length,
        itemBuilder: (context, index) {
          // Mantém um local aleatório da lista por imersão
          String local = _api.locaisDeRisco[index % _api.locaisDeRisco.length];

          return InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DossieScreen(heroi: viloes[index]))),
            child: Card(
              color: Colors.black,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.orangeAccent.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(4)
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(8),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(viloes[index].urlImagem),
                ),
                title: Text(viloes[index].nome.toUpperCase(), style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                subtitle: Text('LOCALIZADO: $local\nRISCO: CRÍTICO', style: const TextStyle(color: Colors.white54, height: 1.5)),
                trailing: const Icon(Icons.radar, color: Colors.orangeAccent),
              ),
            ),
          );
        },
      ),
    );
  }
}