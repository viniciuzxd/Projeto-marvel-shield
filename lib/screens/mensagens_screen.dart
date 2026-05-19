import 'package:flutter/material.dart';
import '../marvel_api.dart';

class MensagensScreen extends StatelessWidget {
  MensagensScreen({super.key});

  final MarvelApi _api = MarvelApi();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MENSAGENS', style: TextStyle(letterSpacing: 2)), backgroundColor: const Color(0xFF050505)),
      backgroundColor: const Color(0xFF050505),
      // O ValueListenableBuilder refaz a tela toda vez que uma mensagem chega
      body: ValueListenableBuilder<int>(
        valueListenable: _api.atualizadorDeChat,
        builder: (context, _, __) {
          final historico = _api.chatHistory;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            reverse: true, // Começa do final (estilo WhatsApp)
            itemCount: historico.length,
            itemBuilder: (context, index) {
              final msg = historico[index];
              return _chatBubble(msg['msg'], msg['isShield'], msg['nome'], msg['foto']);
            },
          );
        },
      ),
    );
  }

  Widget _chatBubble(String msg, bool isShield, String nome, String? urlFoto) {
    return Align(
      alignment: isShield ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        constraints: const BoxConstraints(maxWidth: 320),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: isShield ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isShield && urlFoto != null) ...[
              CircleAvatar(backgroundImage: NetworkImage(urlFoto), radius: 18),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: isShield ? Colors.green[900]?.withOpacity(0.3) : Colors.blueGrey[900]?.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isShield ? Colors.green : Colors.cyan.withOpacity(0.3))
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nome.toUpperCase(), style: TextStyle(color: isShield ? Colors.greenAccent : Colors.cyan, fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(msg, style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}