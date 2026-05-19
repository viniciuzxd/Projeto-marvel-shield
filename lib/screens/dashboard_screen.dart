import 'package:flutter/material.dart';
import '../marvel_api.dart';
import '../personagem.dart';
import 'dossie_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  final MarvelApi _api = MarvelApi();

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CENTRAL DE COMANDO', style: TextStyle(fontSize: 16, letterSpacing: 2, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new, color: Colors.redAccent),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          )
        ],
      ),
      body: FutureBuilder(
        future: _api.carregarDadosGlobais(), // Inicia o sistema
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.cyan),
                  SizedBox(height: 20),
                  Text('> INICIANDO VARREDURA GLOBAL...', style: TextStyle(color: Colors.cyan, fontSize: 10, letterSpacing: 2))
                ],
              ),
            );
          }
          return _buildDashboardBody();
        },
      ),
    );
  }

  Widget _buildDashboardBody() {
    final viloes = _api.viloesMapa; // Pega 3 vilões para exibir no radar
    final List<Personagem> alvosRadar = viloes.length >= 3 ? viloes.sublist(0, 3) : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Identificação
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white10,
            border: Border(bottom: BorderSide(color: Colors.cyanAccent.withOpacity(0.3))),
          ),
          child: Row(
            children: [
              const CircleAvatar(backgroundColor: Color(0xFF00E5FF), child: Icon(Icons.person, color: Colors.black)),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('AGENTE: RESTRITO', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('NÍVEL DE ACESSO: 07', style: TextStyle(fontSize: 12, color: Color(0xFF00E5FF))),
                ],
              ),
            ],
          ),
        ),

        // RADAR HOLOGRÁFICO
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Center(
            child: SizedBox(
              width: 300, // Espaço maior para caber as linhas e nomes
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Círculo base do radar
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.cyan.withOpacity(0.3), width: 2),
                      color: Colors.cyan.withOpacity(0.05),
                    ),
                  ),
                  const Icon(Icons.my_location, size: 170, color: Colors.white10),

                  // Efeito de varredura giratória
                  RotationTransition(
                    turns: _radarController,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: SweepGradient(
                          center: FractionalOffset.center,
                          colors: [Colors.transparent, Colors.cyan.withOpacity(0.1), Colors.cyan.withOpacity(0.6)],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Pontos de Ameaça com Linhas (Clicáveis)
                  if (alvosRadar.isNotEmpty) ...[
                    Positioned(top: 30, left: 20, child: _buildThreatTarget(alvosRadar[0], true)),
                    Positioned(bottom: 50, right: 20, child: _buildThreatTarget(alvosRadar[1], false)),
                    Positioned(top: 80, right: 10, child: _buildThreatTarget(alvosRadar[2], false)),
                  ],

                  Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.cyan)),
                ],
              ),
            ),
          ),
        ),

        const Center(child: Text('> RASTREAMENTO GLOBAL ATIVO', style: TextStyle(fontSize: 10, color: Colors.cyan, letterSpacing: 2))),
        const SizedBox(height: 10),

        // Grid de Módulos (Navegação)
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 1.2,
            children: [
              _buildModuleCard('DIRETÓRIO HERÓIS', Icons.people_alt, Colors.blue, () => Navigator.pushNamed(context, '/diretorio'), 0),
              _buildModuleCard('MONITORAMENTO', Icons.gps_fixed, Colors.red, () => Navigator.pushNamed(context, '/monitoramento'), 0),
              _buildModuleCard('MAPA DE AMEAÇAS', Icons.map, Colors.orange, () => Navigator.pushNamed(context, '/mapa'), 0),

              // Card de Mensagens com Badge de Notificação
              ValueListenableBuilder<int>(
                valueListenable: _api.novasMensagens,
                builder: (context, notificacoes, child) {
                  return _buildModuleCard('MENSAGENS', Icons.terminal, Colors.green, () {
                    _api.limparNotificacoes();
                    Navigator.pushNamed(context, '/mensagens');
                  }, notificacoes);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Constrói o ponto do radar com a linha guiando para o nome do vilão
  Widget _buildThreatTarget(Personagem vilao, bool lineToRight) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DossieScreen(heroi: vilao))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!lineToRight) _buildRadarLabel(vilao.nome),
          if (!lineToRight) Container(width: 25, height: 1, color: Colors.redAccent),

          Container(
            width: 8, height: 8,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent, boxShadow: [BoxShadow(color: Colors.redAccent, blurRadius: 6)]),
          ),

          if (lineToRight) Container(width: 25, height: 1, color: Colors.redAccent),
          if (lineToRight) _buildRadarLabel(vilao.nome),
        ],
      ),
    );
  }

  Widget _buildRadarLabel(String nome) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(color: Colors.black54, border: Border.all(color: Colors.redAccent.withOpacity(0.5))),
      child: Text(nome.toUpperCase(), style: const TextStyle(color: Colors.redAccent, fontSize: 8, fontWeight: FontWeight.bold)),
    );
  }

  // Atualizado para suportar o Badge Vermelho
  Widget _buildModuleCard(String title, IconData icon, Color color, VoidCallback onTap, int badgeCount) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: double.infinity, height: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 35, color: color),
                const SizedBox(height: 10),
                Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
              ],
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              top: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                child: Text('$badgeCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}