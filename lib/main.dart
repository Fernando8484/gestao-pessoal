import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/auth_provider.dart';
import 'routes.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider de autenticação
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // Provider de transações, carregando todas ao iniciar
        ChangeNotifierProvider(create: (_) => TransactionProvider()..loadAll()),
      ],
      child: MaterialApp(
        title: 'Finanças Pessoais',
        debugShowCheckedModeBanner: false,

        // Tema customizado
        theme: appTheme,

        // Rota inicial
        initialRoute: '/login',

        // Rotas do app
        routes: appRoutes,
      ),
    );
  }
}
