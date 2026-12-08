import 'package:flutter/material.dart';
import '../models/user.dart';
import 'login_page.dart';
import 'movies_page.dart';

const red = Color(0xFFE50914);
const black = Color(0xFF0A0A0A);

// LOGO MOVIES APP

class MoviesLogo extends StatelessWidget {
  const MoviesLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.white,
        ),

        children: [
          TextSpan(text: 'MOVIES'),

          TextSpan(
            text: 'APP',
            style: TextStyle(color: red),
          ),
        ],
      ),
    );
  }
}

// FOOTER

class MoviesFooter extends StatelessWidget {
  const MoviesFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop =
        MediaQuery.of(context).size.width > 800;

    const copyright = Text(
      '© 2026 Movies App. All rights reserved.',
      style: TextStyle(
        color: Colors.white38,
        fontSize: 12,
      ),
    );

    const message = Text(
      'Made with 💗 for movie lovers',
      style: TextStyle(
        color: Colors.white38,
        fontSize: 12,
      ),
    );

    return Container(
      width: double.infinity,

      padding: EdgeInsets.symmetric(
        horizontal: desktop ? 90 : 20,
        vertical: 28,
      ),

      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFF222222),
          ),
        ),
      ),

      child: desktop
          ? const Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children: [
          copyright,
          message,
        ],
      )
          : const Column(
        children: [
          copyright,
          SizedBox(height: 12),
          message,
        ],
      ),
    );
  }
}

// HOMEPAGE

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  User? user;

  Future<void> openLogin() async {

    User? result;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(
          onLogin: (value) {
            result = value;
          },
        ),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      user = result;
    });
  }

  void logout() {
    setState(() {
      user = null;
    });
  }

  // PAGE D'ACCUEIL

  Widget welcomePage() {

    return LayoutBuilder(
      builder: (context, constraints) {

        final desktop =
            constraints.maxWidth > 800;

        return SingleChildScrollView(
          child: Column(
            children: [

              Container(
                width: double.infinity,

                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 110)
                      .clamp(460.0, 760.0)
                      .toDouble(),
                ),

                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 52,
                ),

                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.66,

                    colors: [
                      Color(0xFF351313),
                      black,
                    ],
                  ),
                ),

                child: Center(
                  child: Column(
                    mainAxisAlignment:
                    MainAxisAlignment.center,

                    children: [

                      const Text(
                        'YOUR CINEMA EXPERIENCE',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: red,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                        ),
                      ),

                      const SizedBox(height: 42),

                      const Text(
                        '🎬',
                        style: TextStyle(fontSize: 64),
                      ),

                      const SizedBox(height: 30),

                      Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: desktop ? 68 : 38,
                            fontWeight: FontWeight.w900,
                            height: 1.14,
                          ),

                          children: const [
                            TextSpan(
                              text: 'Bienvenue dans\n',
                            ),

                            TextSpan(
                              text: 'Movies App',
                              style: TextStyle(
                                color: red,
                              ),
                            ),
                          ],
                        ),

                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 28),

                      const Text(
                        'Découvrez vos films préférés dans '
                            'une expérience cinématographique unique.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 35),

                      ElevatedButton(
                        onPressed: openLogin,

                        child: const Text(
                          'Commencer maintenant →',

                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const MoviesFooter(),
            ],
          ),
        );
      },
    );
  }

  // MENU DRAWER

  Widget buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF111111),

      child: ListView(
        padding: EdgeInsets.zero,

        children: [

          const DrawerHeader(
            child: Center(
              child: MoviesLogo(),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home_outlined),

            title: Text(
              user == null ? 'Accueil' : 'Catalogue',
            ),

            onTap: () {
              Navigator.pop(context);
            },
          ),

          if (user == null)
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),

              onTap: () {
                Navigator.pop(context);
                openLogin();
              },
            )
          else
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: red,
              ),

              title: const Text('Déconnexion'),

              onTap: () {
                Navigator.pop(context);
                logout();
              },
            ),
        ],
      ),
    );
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

            child: user == null
                ? ElevatedButton(
              onPressed: openLogin,
              child: const Text('Login'),
            )
                : Center(
              child: Text(
                'Welcome, ${user!.name}',

                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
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

      drawer: buildDrawer(),

      body: user == null
          ? welcomePage()
          : const MoviesPage(),
    );
  }
}