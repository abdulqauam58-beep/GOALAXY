import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'video_upload_service.dart';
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

const bg = Color(0xFF101018);
const panel = Color(0xFF20202B);
const green = Colors.green;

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
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, s) {
        if (s.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return s.data == null ? const AuthPage() : const MainPage();
      },
    );
  }
}

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text)),
  );
}

// LOGIN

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
    if (email.text.trim().isEmpty || password.text.length < 6) {
      message(context, 'Enter a valid email and password.');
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

      final u = result.user!;
      await db.collection('users').doc(u.uid).set({
        'uid': u.uid,
        'email': u.email,
        'name': u.email!.split('@').first,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      if (mounted) message(context, 'Error: $e');
    }

    if (mounted) setState(() => loading = false);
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
              const Icon(Icons.sports_soccer, color: green, size: 90),
              const Text(
                'GOALAXY',
                style: TextStyle(
                  color: green,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Global Football Community'),
              const SizedBox(height: 35),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  child: Text(
                    loading
                        ? 'Please wait...'
                        : register
                            ? 'Create Account'
                            : 'Login',
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(
                  register
                      ? 'Already have an account? Login'
                      : 'Create a new account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MAIN NAVIGATION

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const SearchPage(),
      const UploadPage(),
      const AlertsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selected,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selected,
        type: BottomNavigationBarType.fixed,
        backgroundColor: panel,
        selectedItemColor: green,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => selected = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: 'Upload'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// HOME FEED

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GOALAXY ⚽',
          style: TextStyle(color: green, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatListPage()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('posts')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, s) {
          if (s.hasError) {
            return const Center(child: Text('Could not load posts.'));
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.data!.docs.isEmpty) {
            return const Center(
              child: Text('Welcome to GOALAXY!\nPublish your first post.'),
            );
          }

          return ListView(
            children: s.data!.docs.map((p) => PostCard(post: p)).toList(),
          );
        },
      ),
    );
  }
}

// POST CARD

class PostCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> post;
  const PostCard({super.key, required this.post});

  Future<void> like() async {
    final uid = auth.currentUser!.uid;
    final ref = post.reference;
    final data = post.data();
    final likes = List<String>.from(data['likes'] ?? []);

    await ref.update({
      'likes': likes.contains(uid)
          ? FieldValue.arrayRemove([uid])
          : FieldValue.arrayUnion([uid]),
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = post.data();
    final uid = auth.currentUser!.uid;
    final likes = List<String>.from(data['likes'] ?? []);
    final liked = likes.contains(uid);

    return Card(
      color: panel,
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: green,
                  child: Icon(Icons.person),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    data['authorName'] ?? 'Football Fan',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const Icon(Icons.public, color: green),
              ],
            ),
            const SizedBox(height: 15),
            Text(data['text'] ?? '', style: const TextStyle(fontSize: 17)),
            const Divider(),
            Row(
              children: [
                IconButton(
                  onPressed: like,
                  icon: Icon(
                    liked ? Icons.favorite : Icons.favorite_border,
                    color: liked ? Colors.red : Colors.white,
                  ),
                ),
                Text('${likes.length} Likes'),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CommentsPage(postId: post.id),
                    ),
                  ),
                  icon: const Icon(Icons.comment),
                  label: const Text('Comments'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// COMMENTS

class CommentsPage extends StatefulWidget {
  final String postId;
  const CommentsPage({super.key, required this.postId});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final controller = TextEditingController();

  Future<void> send() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    final u = auth.currentUser!;
    final profile = await db.collection('users').doc(u.uid).get();

    await db.collection('posts')
        .doc(widget.postId)
        .collection('comments')
        .add({
      'text': text,
      'uid': u.uid,
      'name': profile.data()?['name'] ?? 'Football Fan',
      'createdAt': FieldValue.serverTimestamp(),
    });

    controller.clear();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comments')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('posts')
                  .doc(widget.postId)
                  .collection('comments')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView(
                  children: s.data!.docs.map((d) {
                    final x = d.data();
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(x['name'] ?? 'User'),
                      subtitle: Text(x['text'] ?? ''),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: 'Write a comment...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: send,
                  icon: const Icon(Icons.send, color: green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// SEARCH

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search People')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search by name...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('users').limit(100).snapshots(),
              builder: (context, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final uid = auth.currentUser!.uid;
                final term = controller.text.toLowerCase();

                final users = s.data!.docs.where((d) {
                  if (d.id == uid) return false;
                  final data = d.data();
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  return name.contains(term);
                }).toList();

                return ListView(
                  children: users.map((u) => UserTile(user: u)).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// FOLLOW AND BLOCK

class UserTile extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> user;
  const UserTile({super.key, required this.user});

  Future<void> follow(bool following) async {
    final uid = auth.currentUser!.uid;
    final target = user.id;

    final ref = db.collection('users').doc(uid)
        .collection('following').doc(target);

    if (following) {
      await ref.delete();
    } else {
      await ref.set({'uid': target, 'createdAt': FieldValue.serverTimestamp()});
      await db.collection('alerts').add({
        'recipientId': target,
        'senderId': uid,
        'message': 'Someone followed you!',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> block() async {
    await db.collection('users')
        .doc(auth.currentUser!.uid)
        .collection('blocked')
        .doc(user.id)
        .set({'uid': user.id, 'createdAt': FieldValue.serverTimestamp()});
  }

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;
    final ref = db.collection('users').doc(uid)
        .collection('following').doc(user.id);

    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: green,
        child: Icon(Icons.person),
      ),
      title: Text(user.data()['name'] ?? 'Football Fan'),
      subtitle: Text(user.data()['email'] ?? ''),
      trailing: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: ref.snapshots(),
        builder: (context, s) {
          final following = s.data?.exists ?? false;
          return ElevatedButton(
            onPressed: () => follow(following),
            child: Text(following ? 'Following' : 'Follow'),
          );
        },
      ),
      onLongPress: () async {
        await block();
        if (context.mounted) message(context, 'User blocked.');
      },
    );
  }
}

// UPLOAD TEXT POST

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final controller = TextEditingController();
  bool loading = false;

  Future<void> publish() async {
    final text = controller.text.trim();
    if (text.isEmpty) {
      message(context, 'Write something first.');
      return;
    }

    setState(() => loading = true);

    try {
      final u = auth.currentUser!;
      final profile = await db.collection('users').doc(u.uid).get();

      await db.collection('posts').add({
        'text': text,
        'authorId': u.uid,
        'authorName': profile.data()?['name'] ?? 'Football Fan',
        'likes': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });

      controller.clear();
      if (mounted) message(context, 'Post published!');
    } catch (e) {
      if (mounted) message(context, 'Error: $e');
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create GOALAXY Post')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            TextField(
              controller: controller,
              maxLines: 7,
              decoration: const InputDecoration(
                hintText: 'Write something about football...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: loading ? null : publish,
                icon: const Icon(Icons.publish),
                label: Text(loading ? 'Publishing...' : 'Publish'),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Video upload and Live need additional media services.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// NOTIFICATIONS

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('alerts')
            .where('recipientId', isEqualTo: uid)
            .snapshots(),
        builder: (context, s) {
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.data!.docs.isEmpty) {
            return const Center(child: Text('No notifications yet.'));
          }
          return ListView(
            children: s.data!.docs.map((d) {
              return ListTile(
                leading: const Icon(Icons.notifications, color: green),
                title: Text(d.data()['message'] ?? 'New notification'),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// CHAT LIST

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').limit(100).snapshots(),
        builder: (context, s) {
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = s.data!.docs.where((d) => d.id != uid).toList();

          return ListView(
            children: users.map((u) {
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(u.data()['name'] ?? 'User'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      otherId: u.id,
                      otherName: u.data()['name'] ?? 'User',
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// PRIVATE CHAT

class ChatPage extends StatefulWidget {
  final String otherId;
  final String otherName;

  const ChatPage({
    super.key,
    required this.otherId,
    required this.otherName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();

  String get chatId {
    final ids = [auth.currentUser!.uid, widget.otherId]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<void> send() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    final uid = auth.currentUser!.uid;

    await db.collection('chats').doc(chatId)
        .collection('messages').add({
      'senderId': uid,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    controller.clear();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.otherName)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db.collection('chats').doc(chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView(
                  children: s.data!.docs.map((d) {
                    final data = d.data();
                    final mine = data['senderId'] == auth.currentUser!.uid;
                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Card(
                        color: mine ? Colors.green.shade800 : panel,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(data['text'] ?? ''),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: 'Message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: send,
                  icon: const Icon(Icons.send, color: green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// PROFILE

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatListPage()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').doc(user.uid).snapshots(),
        builder: (context, s) {
          final data = s.data?.data() ?? {};

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: green,
                  child: Icon(Icons.person, size: 55),
                ),
                const SizedBox(height: 20),
                Text(
                  data['name'] ?? 'Football Fan',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(user.email ?? ''),
                const SizedBox(height: 25),
                const Text('Welcome to GOALAXY!'),
                const SizedBox(height: 25),
                ElevatedButton.icon(
                  onPressed: () => auth.signOut(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}