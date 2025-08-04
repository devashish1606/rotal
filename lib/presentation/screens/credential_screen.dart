import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'home_page.dart';

class CredentialsScreen extends StatefulWidget {
  const CredentialsScreen({super.key});

  @override
  State<CredentialsScreen> createState() => _CredentialsScreenState();
}

class _CredentialsScreenState extends State<CredentialsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _domainController = TextEditingController();
  final _apiKeyController = TextEditingController();

  @override
  void dispose() {
    _domainController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.saveCredentials(
      _domainController.text.trim(),
      _apiKeyController.text.trim(),
    );

    // Attempt authentication after saving credentials
    final success = await authProvider.authenticate();

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter Credentials'),
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isLargeScreen ? 600 : double.infinity,
          ),
          padding: EdgeInsets.all(isLargeScreen ? 32.0 : 16.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isLargeScreen && isPortrait)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 32),
                      child: FlutterLogo(size: 100),
                    ),
                  TextFormField(
                    controller: _domainController,
                    decoration: InputDecoration(
                      labelText: 'Domain',
                      hintText: 'https://rotel.mediator.com.ge',
                      border: const OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: isLargeScreen ? 20 : 16,
                        horizontal: isLargeScreen ? 20 : 16,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: isLargeScreen ? 18 : 16,
                    ),
                    keyboardType: TextInputType.url,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your domain';
                      }
                      if (!value.startsWith('http')) {
                        return 'Please enter a valid URL';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: isLargeScreen ? 24 : 16),
                  TextFormField(
                    controller: _apiKeyController,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      border: const OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: isLargeScreen ? 20 : 16,
                        horizontal: isLargeScreen ? 20 : 16,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: isLargeScreen ? 18 : 16,
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your API key';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: isLargeScreen ? 32 : 24),
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      if (authProvider.errorMessage != null) {
                        return Padding(
                          padding: EdgeInsets.only(
                              bottom: isLargeScreen ? 24 : 16),
                          child: Text(
                            authProvider.errorMessage!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: isLargeScreen ? 16 : 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: isLargeScreen ? 18 : 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: authProvider.isLoading ? null : _submit,
                        child: authProvider.isLoading
                            ? SizedBox(
                          height: isLargeScreen ? 24 : 20,
                          width: isLargeScreen ? 24 : 20,
                          child: const CircularProgressIndicator(),
                        )
                            : Text(
                          'Save & Authenticate',
                          style: TextStyle(
                            fontSize: isLargeScreen ? 18 : 16,
                          ),
                        ),
                      );
                    },
                  ),
                  if (isLargeScreen) ...[
                    const SizedBox(height: 32),
                    Text(
                      'Enter your domain and API key to access the system',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}