import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Simulação bem simples de autenticação em memória
class AuthService {
  static bool isAuthenticated = false;

  static void login() => isAuthenticated = true;
  static void logout() => isAuthenticated = false;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rotas Privadas Flutter',
      // 3 rotas nomeadas:
      // '/'        -> pública (Login)
      // '/home'    -> privada
      // '/perfil'  -> privada e recebe Map como parâmetro
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/home': (context) => const PrivateRoute(child: HomePage()),
        '/perfil': (context) => const PrivateRoute(child: PerfilPage()),
      },
    );
  }
}

/// Wrapper para proteger rotas privadas.
/// Se não estiver autenticado, mostra a tela de "Acesso Negado".
class PrivateRoute extends StatelessWidget {
  final Widget child;
  const PrivateRoute({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (AuthService.isAuthenticated) return child;
    return const NotAuthorizedPage();
  }
}

/// ---------------------- TELAS ----------------------

/// LOGIN (rota pública '/')
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            AuthService.login();
            Navigator.pushReplacementNamed(context, '/home');
          },
          child: const Text('Fazer Login'),
        ),
      ),
    );
  }
}

/// HOME (rota privada '/home')
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Exemplo de dados de usuário para enviar como Map
    final Map<String, dynamic> dadosUsuario = {
      'nome': 'Guilherme Vieira',
      'nascimento': '24/04/2004',
      'telefone': '(64) 99933-9616',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () {
              AuthService.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/perfil',
              arguments: dadosUsuario, // Map enviado como parâmetro
            );
          },
          child: const Text('Ir para Perfil (com dados)'),
        ),
      ),
    );
  }
}

/// PERFIL (rota privada '/perfil' que recebe um Map como parâmetro)
class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Pega os argumentos com segurança (evita crash se vier null)
    final Map<String, dynamic> args =
        (ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?) ??
        {};

    final nome = args['nome'] ?? '—';
    final nasc = args['nascimento'] ?? '—';
    final tel = args['telefone'] ?? '—';

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nome: $nome', style: const TextStyle(fontSize: 18)),
            Text('Nascimento: $nasc', style: const TextStyle(fontSize: 18)),
            Text('Telefone: $tel', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 24),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Voltar'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    AuthService.logout();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (route) => false,
                    );
                  },
                  child: const Text('Sair'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Tela de bloqueio quando não autenticado
class NotAuthorizedPage extends StatelessWidget {
  const NotAuthorizedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acesso Negado')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Você precisa estar autenticado para acessar esta tela.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
              child: const Text('Ir para o Login'),
            ),
          ],
        ),
      ),
    );
  }
}
