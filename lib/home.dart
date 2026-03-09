import 'package:flutter/material.dart';

import 'components/custom_action_button.dart';
import 'components/custom_text_field.dart';
import 'services/secure_storage_service.dart';
import 'utils/validation.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _storageService = SecureStorageService();

  String _status = 'No action yet';
  String _savedEmail = '-';
  String _savedPassword = '-';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await _storageService.saveCredentials(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    setState(() {
      _status = 'Credentials saved to secure storage';
      _emailController.text = '';
      _passwordController.text='';
    });
  }

  Future<void> _read() async {
    final values = await _storageService.readCredentials();
    final email = values['email'];
    final password = values['password'];

    if (email == null && password == null) {
      setState(() {
        _status = 'No credentials found';
        _savedEmail = '-';
        _savedPassword = '-';
      });
      return;
    }

    setState(() {
      _status = 'Credentials loaded from secure storage';
      _savedEmail = email ?? '-';
      _savedPassword = password ?? '-';
    });
  }

  Future<void> _delete() async {
    await _storageService.deleteCredentials();

    setState(() {
      _emailController.clear();
      _passwordController.clear();
      _status = 'Credentials deleted from secure storage';
      _savedEmail = '-';
      _savedPassword = '-';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Secure Storage Example')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _emailController,
                label: 'Email',
                hintText: 'example@email.com',
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _passwordController,
                label: 'Password',
                obscureText: true,
                validator: validatePassword,
              ),
              const SizedBox(height: 16),
              CustomActionButton(
                text: 'Save',
                onPressed: _save,
                backgroundColor: Colors.blue,
              ),
              const SizedBox(height: 8),
              CustomActionButton(
                text: 'Read',
                onPressed: _read,
                backgroundColor: Colors.blueGrey,
              ),
              const SizedBox(height: 8),
              CustomActionButton(
                text: 'Delete',
                onPressed: _delete,
                backgroundColor: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(_status, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                'Saved Email: $_savedEmail\nSaved Password: $_savedPassword',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
