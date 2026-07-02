import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../theme/app_theme.dart';
import 'chat_screen.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _emailCtrl = TextEditingController();
  final _chatService = ChatService();
  final _auth = AuthService();
  bool _loading = false;
  String? _error;

  Future<void> _findAndStart() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final myUid = _auth.currentUser!.uid;
      if (email.toLowerCase() == _auth.currentUser!.email?.toLowerCase()) {
        setState(() => _error = "That's your own email — enter a friend's email.");
        return;
      }
      final other = await _chatService.findUserByEmail(email);
      if (other == null) {
        setState(() => _error = 'No ChatConnect user found with that email.');
        return;
      }
      final chatId = await _chatService.startChat(myUid, other);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => ChatScreen(chatId: chatId, otherUserName: other.name, myUid: myUid),
      ));
    } catch (e) {
      setState(() => _error = 'Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('New chat', style: Theme.of(context).textTheme.titleLarge)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Enter your friend's email to start chatting",
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  hintText: "Friend's email", prefixIcon: Icon(Icons.mail_outline)),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _loading ? null : _findAndStart,
              child: _loading
                  ? const SizedBox(
                      height: 18, width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Start chat'),
            ),
          ],
        ),
      ),
    );
  }
}
