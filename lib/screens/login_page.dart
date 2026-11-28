import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_page.dart';
import 'quiz_selection_page.dart';
import '../services/auth_service.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController =
      TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController();

  bool isLoading = false;
  bool hidePassword = true;

  static const Color purple = Color(0xFF9D00FF);
  static const Color dark = Color(0xFF100020);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await AuthService.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const QuizSelectionPage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Une erreur est survenue';

      if (e.code == 'user-not-found') {
        message = 'Aucun compte trouvé avec cet email';
      } else if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Email ou mot de passe incorrect';
      } else if (e.code == 'invalid-email') {
        message = 'Adresse email invalide';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur de connexion'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  InputDecoration inputDecoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: Colors.white60,
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFFE58BFF),
      ),
      filled: true,
      fillColor: dark.withOpacity(0.65),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: purple.withOpacity(0.45),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Color(0xFFE58BFF),
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.1,
            colors: [
              Color(0xFF430078),
              Color(0xFF19002F),
              dark,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -80,
                left: -70,
                child: HomePage.glowCircle(220),
              ),
              Positioned(
                bottom: -80,
                right: -70,
                child: HomePage.glowCircle(200),
              ),

              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),

                      const SizedBox(height: 35),

                      const Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFFFB900),
                        size: 85,
                        shadows: [
                          Shadow(
                            color: Colors.orange,
                            blurRadius: 30,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'CONNEXION',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                          shadows: [
                            Shadow(
                              color: purple,
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Connecte-toi pour créer tes parties !',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 45),

                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                        decoration: inputDecoration(
                          'Adresse email',
                          Icons.email_outlined,
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Entre ton adresse email';
                          }

                          if (!value.contains('@')) {
                            return 'Adresse email invalide';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 22),

                      TextFormField(
                        controller: _passwordController,
                        obscureText: hidePassword,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                        decoration: inputDecoration(
                          'Mot de passe',
                          Icons.lock_outline_rounded,
                        ).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                hidePassword = !hidePassword;
                              });
                            },
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.white60,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Entre ton mot de passe';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 35),

                      HomePage.actionButton(
                        context,
                        title: 'Se connecter',
                        icon: Icons.login_rounded,
                        filled: true,
                        onTap: isLoading ? () {} : login,
                      ),

                      if (isLoading) ...[
                        const SizedBox(height: 18),
                        const CircularProgressIndicator(
                          color: Color(0xFFE58BFF),
                        ),
                      ],

                      const SizedBox(height: 30),

                       TextButton(
                          onPressed: () {
                            Navigator.push(
                             context,
                              MaterialPageRoute(builder: 
                              (context)=> const
                              RegisterPage(),
                              ),
                            );
                        },
                        child: const Text.rich(
                          TextSpan(
                            text: 'Pas encore de compte ? ',
                            style: TextStyle(
                              color: Colors.white70,
                            ),
                            children: [
                              TextSpan(
                                text: 'Créer un compte',
                                style: TextStyle(
                                  color: Color(0xFFE58BFF),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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