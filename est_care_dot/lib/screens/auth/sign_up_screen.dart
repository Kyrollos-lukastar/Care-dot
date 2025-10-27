import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'patient';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Sign Up')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(controller: _name, decoration: InputDecoration(labelText: 'Full name')),
            TextField(controller: _email, decoration: InputDecoration(labelText: 'Email')),
            TextField(controller: _password, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            SizedBox(height: 10),
            DropdownButton<String>(
              value: _role,
              items: [
                DropdownMenuItem(child: Text('Patient'), value: 'patient'),
                DropdownMenuItem(child: Text('Doctor'), value: 'doctor'),
              ],
              onChanged: (v) => setState(() => _role = v ?? 'patient'),
            ),
            ElevatedButton(onPressed: () async {
              await auth.signUp(_name.text.trim(), _email.text.trim(), _password.text.trim(), role: _role);
              Navigator.pop(context);
            }, child: Text('Create Account'))
          ],
        ),
      ),
    );
  }
}
