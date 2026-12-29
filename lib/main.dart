import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyBkuq_l0r6nBHH-azLdBOadYYfbdBsc-3Y',
      appId: '1:257666001605:android:693d089af2fc4ec5c75eac',
      messagingSenderId: '257666001605',
      projectId: 'goalaxy-481e0',
      storageBucket: 'goalaxy-481e0.firebasestorage.app',
    ),
  );

  runApp(const GOALAXY());
}

final db = FirebaseFirestore.instance;
final auth = FirebaseAuth.instance;

const bg = Color(0xFF080B10);
const panel = Color(0xFF151D26);
const green = Color(0xFF00E676);

class GOALAXY extends StatelessWidget {
  const GOALAXY({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GOALAXY',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
        ),
      ),
      home: const StartupPage(),
    );
  }
}

// STARTUP ANIMATION

class StartupPage extends StatefulWidget {
  const StartupPage({super.key});

  @override
  State<StartupPage> createState() => _StartupPageState();
}

class _StartupPageState extends State<StartupPage>
    with SingleTickerProviderStateMixin {
  late AnimationController animation;

  @override
  void initState() {
    super.initState();

    animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AuthGate(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.scale(
                  scale: 1 + animation.value * 0.12,
                  child: Container(
                    width: 155,
                    height: 155,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: green,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: green.withOpacity(0.4),
                          blurRadius: 35,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.smart_toy,
                      color: green,
                      size: 95,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'GOALAXY',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: green,
                    letterSpacing: 5,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'THINK GLOBAL. BUILD THE FUTURE.',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 2,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 40),
                const SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(
                    color: green,
                    backgroundColor: panel,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// AUTH GATE

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const LoadingPage();
        }

        return s.data == null
            ? const AuthPage()
            : const MainPage();
      },
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: green),
      ),
    );
  }
}

void msg(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text)),
  );
}

// LOGIN AND REGISTER

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool register = false;
  bool loading = false;

  Future<void> submit() async {
    if (email.text.trim().isEmpty ||
        password.text.length < 6) {
      msg(context, 'Enter a valid email and password.');
      return;
    }

    setState(() => loading = true);

    try {
      UserCredential result;

      if (register) {
        result = await auth.createUserWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      } else {
        result = await auth.signInWithEmailAndPassword(
          email: email.text.trim(),
          password: password.text,
        );
      }

      final user = result.user!;

      await db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'name': user.email!.split('@').first,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

    } catch (e) {
      if (mounted) msg(context, 'Error: $e');
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(
                Icons.smart_toy,
                size: 90,
                color: green,
              ),
              const SizedBox(height: 15),
              const Text(
                'GOALAXY',
                style: TextStyle(
                  fontSize: 38,
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Global Social Technology'),
              const SizedBox(height: 40),

              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  on