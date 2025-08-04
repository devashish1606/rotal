import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../data/model/ticket_res_model.dart';
import '../screens/search_page.dart';

class HotelProvider with ChangeNotifier {
  String _selectedLanguage = 'English';
  bool _hasReservation = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Public interface for error handling
  String? get errorMessage => _errorMessage;

  void setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }

  // Rest of your existing getters and methods
  bool get isLoading => _isLoading;
  bool get hasReservation => _hasReservation;
  String get selectedLanguage => _selectedLanguage;
  bool _isPrinting = false;
  bool _isSearchingPrinter = false;
  String _searchQuery = '';

  set hasReservation(bool value) {
    _hasReservation = value;
    notifyListeners();
  }

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  void toggleReservation() {
    _hasReservation = !_hasReservation;
    notifyListeners();
  }

  void navigateToSearchScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => SearchScreen()),
    );
  }

  Future<bool> authenticate() async {
    try {
      _isLoading = true;
      clearErrorMessage(); // Use the public method
      notifyListeners();

      const String phpSessionId = '5fdae5d4aeca58072f50ad7ca632f7b6';
      log('authenticate ======try');

      final response = await http.post(
        Uri.parse('https://mediator.com.ge/api/authenticate.php'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Cookie': 'PHPSESSID=$phpSessionId',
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
            clearErrorMessage();
            notifyListeners();
            log('authenticate if try if ======true');
            return true;
          } else {
            setErrorMessage('Authentication failed: Invalid response format');
            return false;
          }
        } catch (e) {
          setErrorMessage('Authentication failed: Unable to parse response');
          return false;
        }
      } else {
        setErrorMessage('Authentication failed: HTTP ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _isLoading = false;
      setErrorMessage('Authentication error: $e');
      return false;
    }
  }
}