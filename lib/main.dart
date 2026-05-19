import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/diretorio_screen.dart';
import 'screens/monitoramento_screen.dart';
import 'screens/mapa_screen.dart';
import 'screens/mensagens_screen.dart';

void main() {
  runApp(const SistemaShield());
}

class SistemaShield extends StatelessWidget {
  const SistemaShield({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Terminal S.H.I.E.L.D.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        primaryColor: const Color(0xFF00E5FF),
        fontFamily: 'monospace',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          secondary: Colors.redAccent,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/diretorio': (context) => const DiretorioScreen(),
        '/monitoramento': (context) => const MonitoramentoScreen(),
        // CORREÇÃO: Removido o 'const' destas duas rotas abaixo
        '/mapa': (context) => MapaScreen(),
        '/mensagens': (context) => MensagensScreen(),
      },
    );
  }
}