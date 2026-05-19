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
    _radarController = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('CENTRAL DE COMANDO', style: TextStyle(fontSize: 12, letterSpacing: 4, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        centerTitle: true,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: LinearProgressIndicator(backgroundColor: Colors.transparent, color: Colors.cyan.withAlpha(50), minHeight: 1),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new_sharp, color: Colors.redAccent, size: 20),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          )
        ],
      ),
      body: FutureBuilder(
        future: _api.carregarDadosGlobais(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.cyan, strokeWidth: 1),
                  SizedBox(height: 20),
                  Text('> VARRENDO FREQUÊNCIAS...', style: TextStyle(color: Colors.cyan, fontSize: 9, letterSpacing: 2))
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
    final viloes = _api.viloesMapa;
    final List<Personagem> alvosRadar = viloes.length >= 3 ? viloes.sublist(0, 3) : [];

    return Column(
      children: [
        // Painel de Identificação do Agente
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withAlpha(10)))),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(border: Border.all(color: Colors.cyan), borderRadius: BorderRadius.circular(2)),
                child: const Icon(Icons.person_sharp, color: Colors.cyan, size: 20),
              ),
              const SizedBox(width: 15),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AGENTE: ZORASTA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                  Text('STATUS: ONLINE / CRIPTOGRAFADO', style: TextStyle(fontSize: 9, color: Colors.cyan)),
                ],
              ),
            ],
          ),
        ),

        // Radar Tático (Visual Refinado)
        Expanded(
          flex: 2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Círculos do Radar
              for (var i = 1; i <= 3; i++)
                Container(
                  width: 70.0 * i * 1.1,
                  height: 70.0 * i * 1.1,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.cyan.withAlpha(20))),
                ),
              // Linhas de Eixo
              Container(width: 250, height: 1, color: Colors.cyan.withAlpha(20)),
              Container(width: 1, height: 250, color: Colors.cyan.withAlpha(20)),

              // Varredura
              RotationTransition(
                turns: _radarController,
                child: Container(
                  width: 240, height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [Colors.transparent, Colors.cyan.withAlpha(100), Colors.transparent],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),

              // Alvos Detectados
              if (alvosRadar.isNotEmpty) ...[
                Positioned(top: 60, left: 80, child: _buildThreatTarget(alvosRadar[0])),
                Positioned(bottom: 80, right: 60, child: _buildThreatTarget(alvosRadar[1])),
                Positioned(top: 120, right: 40, child: _buildThreatTarget(alvosRadar[2])),
              ],
            ],
          ),
        ),

        const Text('> MONITORAMENTO ORBITAL ATIVO', style: TextStyle(fontSize: 8, color: Colors.white24, letterSpacing: 2)),
        const SizedBox(height: 20),

        // Grid de Navegação (Sharp Design)
        Expanded(
          flex: 2,
          child: GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.all(20),
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 1.4,
            children: [
              _buildModuleCard('ARQUIVOS', Icons.inventory_2_sharp, () => Navigator.pushNamed(context, '/diretorio'), 0),
              _buildModuleCard('VIGILÂNCIA', Icons.radar_sharp, () => Navigator.pushNamed(context, '/monitoramento'), 0),
              _buildModuleCard('MAPA HUD', Icons.public_sharp, () => Navigator.pushNamed(context, '/mapa'), 0),
              ValueListenableBuilder<int>(
                valueListenable: _api.novasMensagens,
                builder: (context, notificacoes, child) {
                  return _buildModuleCard('MENSAGENS', Icons.message_sharp, () {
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

  Widget _buildThreatTarget(Personagem vilao) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DossieScreen(heroi: vilao))),
      child: Column(
        children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
          const SizedBox(height: 4),
          Text(vilao.nome.split(' ').first.toUpperCase(), style: const TextStyle(color: Colors.redAccent, fontSize: 8, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildModuleCard(String title, IconData icon, VoidCallback onTap, int badgeCount) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: Colors.white54),
                const SizedBox(height: 10),
                Text(title, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white54)),
              ],
            ),
            if (badgeCount > 0)
              Positioned(
                top: 5, right: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  color: Colors.redAccent,
                  child: Text('! $badgeCount', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}