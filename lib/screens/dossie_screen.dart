import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../personagem.dart';
import '../widgets/radar_chart.dart';

class DossieScreen extends StatefulWidget {
  final Personagem heroi;

  const DossieScreen({super.key, required this.heroi});

  @override
  State<DossieScreen> createState() => _DossieScreenState();
}

class _DossieScreenState extends State<DossieScreen> {
  bool _estaMonitorado = false;

  @override
  void initState() {
    super.initState();
    if (widget.heroi.alinhamento == 'bad') {
      _verificarStatusMonitoramento();
    }
  }

  // Verifica na memória secreta se o alvo já está sob vigilância
  Future<void> _verificarStatusMonitoramento() async {
    final prefs = await SharedPreferences.getInstance();
    final listaSalva = prefs.getStringList('alvos_shield') ?? [];

    bool monitorado = false;
    for (var item in listaSalva) {
      final map = jsonDecode(item);
      if (map['name'] == widget.heroi.nome) {
        monitorado = true;
        break;
      }
    }
    setState(() => _estaMonitorado = monitorado);
  }

  // Alterna a inclusão/remoção do alvo na persistência local
  Future<void> _alternarMonitoramento() async {
    // --- Bloqueio do Easter Egg (Deadpool) ---
    if (widget.heroi.nome == '?????????') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('> ERRO CRÍTICO: FALHA AO ACESSAR PROTOCOLO DE DESLIGAMENTO. ALVO IRRETIRÁVEL.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return; // Aborta a função aqui, impedindo a remoção
    }
    // -----------------------------------------

    final prefs = await SharedPreferences.getInstance();
    final listaSalva = prefs.getStringList('alvos_shield') ?? [];

    if (_estaMonitorado) {
      listaSalva.removeWhere((item) => jsonDecode(item)['name'] == widget.heroi.nome);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('> MONITORAMENTO DESATIVADO PARA: ${widget.heroi.nome.toUpperCase()}'),
          backgroundColor: Colors.orange,
        ),
      );
    } else {
      // Monta o mapa respeitando fielmente a árvore esperada pelo Personagem.fromJson
      final heroiMap = {
        'name': widget.heroi.nome,
        'images': {'lg': widget.heroi.urlImagem},
        'powerstats': widget.heroi.powerstats,
        'biography': {
          'fullName': widget.heroi.nomeReal,
          'placeOfBirth': widget.heroi.localNascimento,
          'firstAppearance': widget.heroi.primeiraAparicao,
          'alignment': widget.heroi.alinhamento,
        },
        'work': {
          'occupation': widget.heroi.ocupacao,
        }
      };
      listaSalva.add(jsonEncode(heroiMap));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('> ALVO INCLUÍDO NA REDE DE RASTREAMENTO CRÍTICO.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }

    await prefs.setStringList('alvos_shield', listaSalva);
    setState(() => _estaMonitorado = !_estaMonitorado);
  }

  @override
  Widget build(BuildContext context) {
    // Define a cor de destaque baseado se é herói ou vilão
    final Color corDestaque = widget.heroi.alinhamento == 'bad' ? Colors.redAccent : Colors.cyan;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('DOSSIÊ CLASSIFICADO', style: TextStyle(letterSpacing: 2)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: corDestaque),
        actions: [
          // Ícone de monitoramento rápido na AppBar apenas para alvos hostis
          if (widget.heroi.alinhamento == 'bad')
            IconButton(
              icon: Icon(_estaMonitorado ? Icons.radar : Icons.radio_button_unchecked),
              color: Colors.redAccent,
              onPressed: _alternarMonitoramento,
              tooltip: _estaMonitorado ? 'Desativar Monitoramento' : 'Monitorar Alvo',
            ),
        ],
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
                  widget.heroi.urlImagem,
                  width: double.infinity,
                  height: 400,
                  fit: BoxFit.cover,
                ),
                Container(
                  width: double.infinity,
                  height: 400,
                  decoration: const BoxDecoration(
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
                        widget.heroi.nome.toUpperCase(),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: corDestaque,
                          shadows: [BoxShadow(color: corDestaque, blurRadius: 10)],
                        ),
                      ),
                      Text(
                        widget.heroi.alinhamento == 'bad' ? 'ALVO HOSTIL (VILÃO)' : 'AGENTE ALIADO (HERÓI)',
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
                  // Painel de Acionamento Tático para Monitoramento (Apenas Vilões)
                  if (widget.heroi.alinhamento == 'bad') ...[
                    _buildSectionTitle('SISTEMA DE MONITORAMENTO', corDestaque),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _estaMonitorado ? Colors.redAccent.withOpacity(0.15) : Colors.white10,
                        foregroundColor: Colors.redAccent,
                        side: BorderSide(color: Colors.redAccent.withOpacity(0.4)),
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      onPressed: _alternarMonitoramento,
                      icon: Icon(_estaMonitorado ? Icons.gavel : Icons.radar),
                      label: Text(
                        _estaMonitorado ? 'INTERROMPER RASTREAMENTO' : 'MONITORAR INFRAESTRUTURA DO ALVO',
                        style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],

                  _buildSectionTitle('ANÁLISE DE COMBATE HEXAGONAL', corDestaque),
                  const SizedBox(height: 30),

                  // NOVO: Gráfico de Radar Centralizado
                  Center(
                    child: RadarChartHUD(
                      stats: widget.heroi.powerstats,
                      color: corDestaque,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Mantemos os valores numéricos embaixo em uma Row tática, mas sem as barras
                  Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: widget.heroi.powerstats.entries.map((e) => Column(
                      children: [
                        Text(e.key.substring(0,3).toUpperCase(), style: const TextStyle(color: Colors.white38, fontSize: 9)),
                        Text(e.value.toString(), style: TextStyle(color: corDestaque, fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    )).toList(),
                  ),

                  const SizedBox(height: 30),

                  // SESSÃO DE LORE / HISTÓRICO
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
                        _buildLoreLine('IDENTIDADE REAL:', widget.heroi.nomeReal),
                        const SizedBox(height: 8),
                        _buildLoreLine('LOCAL DE ORIGEM:', widget.heroi.localNascimento),
                        const SizedBox(height: 8),
                        _buildLoreLine('PRIMEIRO REGISTRO:', widget.heroi.primeiraAparicao),
                        const SizedBox(height: 8),
                        _buildLoreLine('OCUPAÇÃO CONHECIDA:', widget.heroi.ocupacao),
                        const SizedBox(height: 15),
                        const Text(
                          'SÍNTESE:',
                          style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.heroi.nomeReal}, originário(a) de ${widget.heroi.localNascimento}, teve seu primeiro registro de atividade em "${widget.heroi.primeiraAparicao}". Atualmente, os registros da S.H.I.E.L.D. listam sua ocupação como: ${widget.heroi.ocupacao.toLowerCase()}. Nível de ameaça sob monitoramento constante.',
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
        Text(titulo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cor, letterSpacing: 1)),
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

  // Barras de progresso das estatísticas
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