import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../db/app_database.dart';
import '../../models/user_model.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  String? question;
  UserModel? found;
  bool stepTwo = false;

  Future<void> _fetchQuestion() async {
    final db = AppDatabase();
    final u = await db.getUserByEmail(_emailCtrl.text.trim());
    if (u == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuário não encontrado')));
      return;
    }
    setState(() {
      found = u;
      question = u.securityQuestion;
      stepTwo = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar senha')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: stepTwo ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pergunta: ${question ?? ""}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height:8),
            TextField(controller: _answerCtrl, decoration: const InputDecoration(labelText: 'Resposta')),
            const SizedBox(height:8),
            TextField(controller: _newPassCtrl, decoration: const InputDecoration(labelText: 'Nova senha'), obscureText: true),
            const SizedBox(height:12),
            ElevatedButton(
              onPressed: auth.loading ? null : () async {
                final ans = _answerCtrl.text.trim();
                final newPass = _newPassCtrl.text;
                final res = await auth.recoverBySecurityAnswer(found!.email, ans, newPass);
                if (res != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Senha atualizada com sucesso')));
                  Navigator.pop(context);
                }
              },
              child: auth.loading ? const CircularProgressIndicator.adaptive() : const Text('Resetar senha'),
            ),
          ],
        ) : Column(
          children: [
            TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _fetchQuestion, child: const Text('Próximo')),
          ],
        ),
      ),
    );
  }
}
