import 'package:flutter/material.dart';
import '../personagem.dart';

class DossieScreen extends StatelessWidget {
  final Personagem heroi;

  const DossieScreen({super.key, required this.heroi});

  @override
  Widget build(BuildContext context) {
    // Define a cor de destaque baseado se é herói ou vilão
    final Color corDestaque = heroi.alinhamento == 'bad' ? Colors.redAccent : Colors.cyan;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('DOSSIÊ CLASSIFICADO', style: TextStyle(letterSpacing: 2)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: corDestaque),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // FOTO DO PERSONAGEM
            Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Image.network(
                  heroi.urlImagem,
                  width: double.infinity,
                  height: 400,
                  fit: BoxFit.cover,
                ),
                Container(
                  width: double.infinity,
                  height: 400,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black, Colors.transparent],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        heroi.nome.toUpperCase(),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: corDestaque,
                          shadows: [BoxShadow(color: corDestaque, blurRadius: 10)],
                        ),
                      ),
                      Text(
                        heroi.alinhamento == 'bad' ? 'ALVO HOSTIL (VILÃO)' : 'AGENTE ALIADO (HERÓI)',
                        style: const TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('ANÁLISE DE COMBATE (POWERSTATS)', corDestaque),
                  const SizedBox(height: 10),
                  ...heroi.powerstats.entries.map((e) => _buildStatBar(e.key, e.value.toString(), corDestaque)),

                  const SizedBox(height: 30),

                  // NOVO: SESSÃO DE LORE / HISTÓRICO
                  _buildSectionTitle('ARQUIVO CONFIDENCIAL / LORE', corDestaque),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      border: Border.all(color: corDestaque.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLoreLine('IDENTIDADE REAL:', heroi.nomeReal),
                        const SizedBox(height: 8),
                        _buildLoreLine('LOCAL DE ORIGEM:', heroi.localNascimento),
                        const SizedBox(height: 8),
                        _buildLoreLine('PRIMEIRO REGISTRO:', heroi.primeiraAparicao),
                        const SizedBox(height: 8),
                        _buildLoreLine('OCUPAÇÃO CONHECIDA:', heroi.ocupacao),
                        const SizedBox(height: 15),
                        const Text(
                          'SÍNTESE:',
                          style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${heroi.nomeReal}, originário(a) de ${heroi.localNascimento}, teve seu primeiro registro de atividade em "${heroi.primeiraAparicao}". Atualmente, os registros da S.H.I.E.L.D. listam sua ocupação como: ${heroi.ocupacao.toLowerCase()}. Nível de ameaça sob monitoramento constante.',
                          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Títulos das sessões
  Widget _buildSectionTitle(String titulo, Color cor) {
    return Row(
      children: [
        Icon(Icons.memory, color: cor, size: 18),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cor, letterSpacing: 1),
        ),
      ],
    );
  }

  // Linhas da Lore
  Widget _buildLoreLine(String titulo, String valor) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 14, fontFamily: 'monospace'),
        children: [
          TextSpan(text: '$titulo ', style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
          TextSpan(text: valor, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  // Barras de progresso das estastísticas
  Widget _buildStatBar(String label, String value, Color cor) {
    int valorInt = int.tryParse(value) ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(height: 8, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4))),
                FractionallySizedBox(
                  widthFactor: valorInt / 100,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: cor,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(color: cor, blurRadius: 4)],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 30,
            child: Text(value, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}