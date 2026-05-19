import 'package:flutter/material.dart';
import '../marvel_api.dart';

class MensagensScreen extends StatefulWidget {
  const MensagensScreen({super.key});

  @override
  State<MensagensScreen> createState() => _MensagensScreenState();
}

class _MensagensScreenState extends State<MensagensScreen> {
  final MarvelApi _api = MarvelApi();

  @override
  void initState() {
    super.initState();
    // Verifica se o Jarvis acionou a flag ANTES de a tela ser aberta
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_api.jarvisTriggered) {
        _api.jarvisTriggered = false; // Desativa para não mostrar duas vezes
        _exibirPopupJarvis();
      }
    });

    // Fica escutando novas mensagens. Se for o Jarvis AGORA, mostra o pop-up
    _api.atualizadorDeChat.addListener(_verificarAlertaJarvis);
  }

  @override
  void dispose() {
    _api.atualizadorDeChat.removeListener(_verificarAlertaJarvis);
    super.dispose();
  }

  void _verificarAlertaJarvis() {
    if (_api.jarvisTriggered) {
      _api.jarvisTriggered = false;
      _exibirPopupJarvis();
    }
  }

  // Easter Egg Visul: O pop-up amarelo hackeando a interface da SHIELD
  void _exibirPopupJarvis() {
    showDialog(
      context: context,
      barrierColor: Colors.amber.withAlpha(20), // Fundo levemente amarelo
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.amberAccent, width: 1.5),
          borderRadius: BorderRadius.circular(2), // Bordas táticas
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_sharp, color: Colors.amberAccent, size: 24),
            const SizedBox(width: 10),
            const Text('OVERRIDE DE SISTEMA', style: TextStyle(color: Colors.amberAccent, letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.amberAccent),
                  borderRadius: BorderRadius.circular(2),
                  image: const DecorationImage(image: NetworkImage('https://robohash.org/jarvis.png?set=set1&bgset=bg1'), fit: BoxFit.cover)
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'A.I. STARK IDENTIFICADA.\n\n"Senhor, perdoe a intrusão não autorizada no terminal da S.H.I.E.L.D., mas o protocolo primário exige prioridade máxima. \n\nO DOOM ESTÁ PRÓXIMO."',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 11, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('RESTAURAR CONTROLE (FECHAR)', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 10)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('CANAL DE COMUNICAÇÕES', style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold, color: Colors.cyan)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.cyan),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: LinearProgressIndicator(
            backgroundColor: Colors.transparent,
            color: Colors.cyan.withAlpha(100),
            minHeight: 2,
          ),
        ),
      ),
      body: Column(
        children: [
          // Header Tático de Encriptação
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.cyan.withAlpha(50))),
              color: Colors.cyan.withAlpha(15),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('> CRIPTOGRAFIA: AES-256 ATIVA', style: TextStyle(color: Colors.cyan, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                Icon(Icons.lock_sharp, color: Colors.cyan, size: 14),
              ],
            ),
          ),

          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: _api.atualizadorDeChat,
              builder: (context, _, __) {
                final historico = _api.chatHistory;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  reverse: true, // Começa do final (estilo terminal log)
                  itemCount: historico.length,
                  itemBuilder: (context, index) {
                    final msg = historico[index];
                    return _chatBubble(msg['msg'], msg['isShield'], msg['nome'], msg['foto']);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chatBubble(String msg, bool isShield, String nome, String? urlFoto) {
    // Se for o Jarvis, as cores mudam para o dourado da Stark Industries
    final bool isJarvis = nome == 'J.A.R.V.I.S.';
    final Color temaCor = isJarvis ? Colors.amberAccent : (isShield ? Colors.white54 : Colors.cyan);

    return Align(
      alignment: isShield ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        constraints: const BoxConstraints(maxWidth: 320),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: isShield ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isShield && urlFoto != null) ...[
              Container(
                width: 35, height: 35,
                decoration: BoxDecoration(
                    border: Border.all(color: temaCor.withAlpha(150)),
                    borderRadius: BorderRadius.circular(2),
                    image: DecorationImage(image: NetworkImage(urlFoto), fit: BoxFit.cover)
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: temaCor.withAlpha(10), // Fundo extremamente sutil
                    borderRadius: BorderRadius.circular(2), // Quinas táticas
                    border: Border.all(color: temaCor.withAlpha(80)) // Borda militar
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nome.toUpperCase(), style: TextStyle(color: temaCor, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    const SizedBox(height: 6),
                    Text(msg, style: const TextStyle(color: Colors.white70, fontSize: 12, fontFamily: 'monospace')),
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