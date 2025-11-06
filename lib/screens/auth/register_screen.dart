import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final _question = TextEditingController();
  final _answer = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.purple.shade300, Colors.indigo.shade400],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Form(
                    key: _form,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Ícone
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person_add_alt_1,
                            size: 48,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Criar Conta',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _name,
                          decoration: InputDecoration(
                            labelText: 'Nome completo',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Informe o nome' : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _email,
                          decoration: InputDecoration(
                            labelText: 'E-mail',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Informe o email' : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _pass,
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          obscureText: true,
                          validator: (v) => v == null || v.length < 6
                              ? 'Senha mínima de 6 caracteres'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _pass2,
                          decoration: InputDecoration(
                            labelText: 'Confirme a senha',
                            prefixIcon: const Icon(Icons.lock_person_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          obscureText: true,
                          validator: (v) =>
                          v != _pass.text ? 'Senhas não coincidem' : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _question,
                          decoration: InputDecoration(
                            labelText: 'Pergunta de segurança',
                            prefixIcon: const Icon(Icons.help_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Informe uma pergunta'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _answer,
                          decoration: InputDecoration(
                            labelText: 'Resposta da pergunta',
                            prefixIcon:
                            const Icon(Icons.question_answer_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Informe a resposta'
                              : null,
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: auth.loading
                                ? null
                                : () async {
                              if (!_form.currentState!.validate()) return;

                              final err = await auth.register(
                                name: _name.text.trim(),
                                email: _email.text.trim(),
                                password: _pass.text,
                                securityQuestion: _question.text.trim(),
                                securityAnswer: _answer.text.trim(),
                              );

                              if (!mounted) return;

                              if (err != null) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(content: Text(err)),
                                );
                              } else {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Cadastro realizado com sucesso!'),
                                  ),
                                );
                                Navigator.pop(context);
                              }
                            },
                            child: auth.loading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : const Text(
                              'Registrar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Já tem conta? Faça login'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}