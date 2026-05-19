import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _credencialController = TextEditingController();

  void _autenticarAgente() {
    if (_credencialController.text.isNotEmpty) {
      // Feedback visual rápido no terminal inferior antes de mudar de tela
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('> CREDENCIAL ACEITA. INICIANDO LIGAÇÃO DE DADOS...'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 1),
        ),
      );

      // Muda de tela destruindo a anterior para não voltar ao login com o botão de voltar do celular
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('> ERRO DE AUTENTICAÇÃO: INSIRA O CÓDIGO DO AGENTE.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Emblema holográfico de segurança
              const Icon(
                Icons.security,
                size: 100,
                color: Color(0xFF00E5FF),
              ),
              const SizedBox(height: 30),

              // Título centralizado com espaçamento geométrico corrigido
              const Text(
                'S.H.I.E.L.D.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8.0,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'SISTEMA DE ACESSO RESTRITO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white54,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 60),

              // Campo de entrada de texto centralizado e estilizado
              TextField(
                controller: _credencialController,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF00E5FF), fontFamily: 'monospace'),
                decoration: InputDecoration(
                  labelText: 'CÓDIGO DO AGENTE',
                  labelStyle: const TextStyle(color: Colors.white54),
                  floatingLabelAlignment: FloatingLabelAlignment.center,
                  prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF00E5FF)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.white24),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Color(0xFF00E5FF), width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  filled: true,
                  fillColor: Colors.black54,
                ),
              ),
              const SizedBox(height: 30),

              // Painel de acionamento (Botão)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF).withOpacity(0.1),
                    foregroundColor: const Color(0xFF00E5FF),
                    side: const BorderSide(color: Color(0xFF00E5FF)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  onPressed: _autenticarAgente,
                  child: const Text(
                    'INICIAR SESSÃO',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}