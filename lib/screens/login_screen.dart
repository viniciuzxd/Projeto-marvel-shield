import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _credencialController = TextEditingController();

  void _autenticarAgente() {
    if (_credencialController.text == '2704') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('> ACESSO CONCEDIDO. SINCRONIZANDO COM A BASE...'),
          backgroundColor: Colors.cyan,
          duration: Duration(seconds: 1),
        ),
      );
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('> ERRO CRÍTICO: CREDENCIAL INVÁLIDA.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Efeito de Scanline sutil no fundo (opcional, apenas visual)
          Opacity(
            opacity: 0.05,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage('https://www.transparenttextures.com/patterns/carbon-fibre.png'),
                  repeat: ImageRepeat.repeat,
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                children: [
                  // Logo Minimalista
                  const Icon(Icons.security_sharp, size: 80, color: Colors.cyan),
                  const SizedBox(height: 20),
                  const Text('S.H.I.E.L.D.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 10, color: Colors.white)),
                  const Text('SISTEMA DE ACESSO TÁTICO', style: TextStyle(fontSize: 10, color: Colors.cyan, letterSpacing: 2)),
                  const SizedBox(height: 60),

                  // Campo de Entrada Estilo Terminal
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: _credencialController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      style: const TextStyle(color: Colors.cyan, letterSpacing: 5, fontSize: 18),
                      decoration: InputDecoration(
                        labelText: 'CHAVE DE ACESSO',
                        labelStyle: const TextStyle(color: Colors.white24, letterSpacing: 2, fontSize: 10),
                        floatingLabelAlignment: FloatingLabelAlignment.center,
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: const BorderSide(color: Colors.white10)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(2), borderSide: const BorderSide(color: Colors.cyan)),
                        fillColor: Colors.white.withAlpha(5),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Botão de Engajamento
                  SizedBox(
                    width: 280,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.cyan),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
                        foregroundColor: Colors.cyan,
                      ),
                      onPressed: _autenticarAgente,
                      child: const Text('INICIAR UPLINK', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 3)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}