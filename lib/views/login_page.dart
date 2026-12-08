import 'package:flutter/material.dart';
import '../models/user.dart';
import 'home_page.dart' show MoviesLogo;

const loginRed = Color(0xFFE50914);

class LoginPage extends StatefulWidget {

  final Function(User) onLogin;

  const LoginPage({
    super.key,
    required this.onLogin,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final formKey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool hidden = true;

  // AUTHENTIFICATION

  void login() {

    if (!formKey.currentState!.validate()) return;

    if (usernameController.text.trim() == 'admin' &&
        passwordController.text == '123456') {

      final user = User(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),

        name: 'admin',
        email: '',
        createdAt: DateTime.now(),
      );

      widget.onLogin(user);

      Navigator.pop(context);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Identifiants incorrects'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final desktop =
        MediaQuery.of(context).size.width > 800;

    return Scaffold(

      appBar: AppBar(
        title: const MoviesLogo(),

        leadingWidth: desktop ? 140 : 56,

        actions: [
          Padding(
            padding: EdgeInsets.only(
              right: desktop ? 90 : 12,
            ),

            child: ElevatedButton(
              onPressed: login,
              child: const Text('Login'),
            ),
          ),
        ],

        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),

          child: Divider(
            height: 1,
            color: Color(0xFF242424),
          ),
        ),
      ),

      body: Container(
        width: double.infinity,

        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 0.75,

            colors: [
              Color(0xFF280D0D),
              Color(0xFF0A0A0A),
            ],
          ),
        ),

        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Container(
              width: 458,

              padding: EdgeInsets.symmetric(
                horizontal: desktop ? 40 : 24,
                vertical: 42,
              ),

              decoration: BoxDecoration(
                color: const Color(0xFF141414),

                borderRadius:
                BorderRadius.circular(15),

                border: Border.all(
                  color: const Color(0xFF303030),
                ),

                boxShadow: const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 25,
                  ),
                ],
              ),

              child: Form(
                key: formKey,

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    // LOGO

                    Container(
                      width: 96,
                      height: 96,

                      padding: const EdgeInsets.all(3),

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        border: Border.all(
                          color: loginRed,
                          width: 2,
                        ),

                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x55E50914),
                            blurRadius: 24,
                          ),
                        ],
                      ),

                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.jpeg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'YOUR CINEMA EXPERIENCE',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: loginRed,
                        fontSize: 12,
                        letterSpacing: 3,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),

                        children: [
                          TextSpan(text: 'Welcome '),

                          TextSpan(
                            text: 'Back!',
                            style: TextStyle(
                              color: loginRed,
                            ),
                          ),
                        ],
                      ),

                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Sign in to discover your favorite movies.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 34),

                    // USERNAME

                    TextFormField(
                      controller: usernameController,

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Enter your username';
                        }

                        return null;
                      },

                      decoration: InputDecoration(
                        hintText: 'Username',

                        fillColor:
                        const Color(0xFF111111),

                        prefixIcon: const Icon(
                          Icons.person,
                          color: Color(0xFF8461BA),
                        ),

                        suffixIcon: IconButton(
                          onPressed: () {
                            usernameController.clear();
                          },

                          icon: const Icon(
                            Icons.close,
                            size: 18,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 19),

                    // PASSWORD

                    TextFormField(
                      controller: passwordController,
                      obscureText: hidden,

                      onFieldSubmitted: (_) => login(),

                      validator: (value) {
                        if (value == null ||
                            value.isEmpty) {
                          return 'Enter your password';
                        }

                        return null;
                      },

                      decoration: InputDecoration(
                        hintText: 'Password',

                        fillColor:
                        const Color(0xFF111111),

                        prefixIcon: const Icon(
                          Icons.lock,
                          color: Colors.orangeAccent,
                        ),

                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,

                          children: [

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  hidden = !hidden;
                                });
                              },

                              icon: Icon(
                                hidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,

                                size: 19,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                passwordController.clear();
                              },

                              icon: const Icon(
                                Icons.close,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // BOUTON LOGIN

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton(
                        onPressed: login,

                        child: const Text(
                          'LOGIN   →',

                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 29),

                    const Text.rich(
                      TextSpan(
                        style: TextStyle(
                          color: Colors.white38,
                          letterSpacing: 2,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),

                        children: [
                          TextSpan(text: '────  MOVIES'),

                          TextSpan(
                            text: 'APP',

                            style: TextStyle(
                              color: loginRed,
                            ),
                          ),

                          TextSpan(text: '  ────'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}