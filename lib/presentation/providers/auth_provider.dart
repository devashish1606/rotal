import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String _domain = '';
  String _apiKey = '';
  bool _isLoading = false;
  String? _errorMessage;
  String _phpSessionId = '';
  bool _isAuthenticated = false;

  String get domain => _domain;
  String get apiKey => _apiKey;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get phpSessionId => _phpSessionId;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> loadCredentials() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _domain = prefs.getString('domain') ?? '';
    _apiKey = prefs.getString('apiKey') ?? '';
    _phpSessionId = prefs.getString('phpSessionId') ?? '';

    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveCredentials(String domain, String apiKey) async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('domain', domain);
    await prefs.setString('apiKey', apiKey);
    _domain = domain;
    _apiKey = apiKey;

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> authenticate() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      log('authenticate ======try');

      final response = await http.post(
        Uri.parse('https://mediator.com.ge/api/authenticate.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Cookie': 'PHPSESSID=5fdae5d4aeca58072f50ad7ca632f7b6',
        },
        body: {
          'domain': 'https://rotel.mediator.com.ge',
          'api_key': 'f50727a894420a42a8d0a4ebd4b358ae89db3daded05275c20b7530f6ea8e92f',
        },
      );

      _isLoading = false;

      if (response.statusCode == 200) {
        log('authenticate ======if');

        try {
          final jsonResponse = jsonDecode(response.body);
          log('authenticate if try ======$jsonResponse');

          if (jsonResponse is Map && jsonResponse['success'] == true) {
            _errorMessage = null;
            _isAuthenticated = true;

            // Save the PHP session ID if available in response
            if (jsonResponse.containsKey('session_id')) {
              _phpSessionId = jsonResponse['session_id'];
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('phpSessionId', _phpSessionId);
            }

            notifyListeners();
            log('authenticate if try if ======true');
            return true;
          } else {
            _errorMessage = 'Authentication failed: Invalid response format';
            _isAuthenticated = false;
            notifyListeners();
            return false;
          }
        } catch (e) {
          _errorMessage = 'Authentication failed: Unable to parse response';
          _isAuthenticated = false;
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = 'Authentication failed: HTTP ${response.statusCode}';
        _isAuthenticated = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Authentication error: $e';
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  bool get hasCredentials => _domain.isNotEmpty && _apiKey.isNotEmpty;

  void logout() {
    _isAuthenticated = false;
    _phpSessionId = '';
    notifyListeners();
  }
}