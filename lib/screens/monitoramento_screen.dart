import 'package:flutter/material.dart';
import 'dart:convert';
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

  @override
  void initState() {
    super.initState();
    _carregarAlvos();
  }

  // Busca os dados no disco rígido do celular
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
      appBar: AppBar(
        title: const Text('ALVOS EM MONITORAMENTO',
            style: TextStyle(fontSize: 14, letterSpacing: 2, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.redAccent), // Vermelho para alerta
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: Colors.redAccent.withOpacity(0.1),
            child: const Text('STATUS: LENDO MEMÓRIA INTERNA SECRETA...',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: Colors.redAccent)),
          ),

          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator(color: Colors.redAccent))
                : _alvosMonitorados.isEmpty
                ? const Center(
              child: Text(
                'NENHUM ALVO SENDO MONITORADO NO MOMENTO.',
                style: TextStyle(color: Colors.white54, letterSpacing: 1),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _alvosMonitorados.length,
              itemBuilder: (context, index) {
                final heroi = _alvosMonitorados[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  color: Colors.black,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: InkWell(
                    onTap: () async {
                      // Vai para o Dossiê e recarrega a lista quando voltar
                      // (caso o agente tenha removido o alvo lá dentro)
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DossieScreen(heroi: heroi),
                        ),
                      );
                      _carregarAlvos();
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 100,
                          height: 120,
                          decoration: BoxDecoration(
                            border: const Border(right: BorderSide(color: Colors.white10)),
                            image: DecorationImage(
                              image: NetworkImage(heroi.urlImagem),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  heroi.nome.toUpperCase(),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.redAccent
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  heroi.ocupacao,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                                ),
                              ],
                            ),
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