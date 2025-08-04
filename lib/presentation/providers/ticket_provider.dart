import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/constants/app_strings.dart';
import '../../core/utils/permission_hander.dart';
import '../../data/model/ticket_model.dart';
import '../../domain/usecases/get_ticket_details.dart';
import '../../domain/usecases/print_ticket.dart';

class TicketProvider with ChangeNotifier {
  final GetTicketDetails getTicketDetails;
  final PrintTicket printTicket;

  TicketProvider({
    required this.getTicketDetails,
    required this.printTicket,
  });

  List<TicketModel> _tickets = [];
  bool _isPrinting = false;
  bool _isSearchingPrinter = false;
  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<TicketModel> get tickets => _tickets;
  bool get isPrinting => _isPrinting;
  bool get isSearchingPrinter => _isSearchingPrinter;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<TicketModel> get filteredTickets {
    if (_searchQuery.isEmpty) return _tickets;
    return _tickets.where((ticket) =>
    ticket.guestName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        ticket.reservationNo.contains(_searchQuery)).toList();
  }

  set searchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  Future<void> searchBooking(String phoneNumber) async {
    try {
      _isSearching = true;
      _errorMessage = null;
      notifyListeners();

      const String apiKey = 'f50727a894420a42a8d0a4ebd4b358ae89db3daded05275c20b7530f6ea8e92f';
      final url = Uri.parse('https://rotel.mediator.com.ge/api/check-booking.php?guest_phone_number=$phoneNumber');

      log('Request URL: $url');
      log('API Key: $apiKey');

      // Create a custom client with longer timeout
      final client = http.Client();
      final response = await client.get(
        url,
        headers: {
          'api-key': apiKey,
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      log('Response status: ${response.statusCode}');
      log('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'] == true) {
          final data = jsonResponse['data'] as List;
          _tickets = data.map((item) => TicketModel.fromJson(item)).toList();
        } else {
          _errorMessage = jsonResponse['message'] ?? 'No bookings found for this phone number';
          _tickets = [];
        }
      } else {
        _errorMessage = 'Server error: ${response.statusCode}';
        _tickets = [];
      }
    } on http.ClientException catch (e) {
      log('ClientException: ${e.message}');
      _errorMessage = 'Connection failed. Please check your internet.';
      _tickets = [];
    } on SocketException catch (e) {
      log('SocketException: ${e.message}');
      _errorMessage = 'Network unavailable. Please check connection.';
      _tickets = [];
    } on TimeoutException catch (_) {
      log('Request timeout');
      _errorMessage = 'Request timeout. Please try again.';
      _tickets = [];
    } on FormatException catch (e) {
      log('FormatException: $e');
      _errorMessage = 'Data format error. Please contact support.';
      _tickets = [];
    } catch (e) {
      log('Unexpected error: $e');
      _errorMessage = 'An unexpected error occurred.';
      _tickets = [];
    } finally {
      _isSearching = false;
      notifyListeners();
       // Close the client
    }
  }
// In TicketProvider class
  Future<bool> printTicketAction(BuildContext context, bool isDummy, TicketModel ticket) async {
    try {
      _isPrinting = true;
      notifyListeners();

      if (!isDummy) {
        final hasPermission = await PermissionHandler.requestBluetoothPermissions(context);
        if (!hasPermission) return false;
      }

      // Your actual printing logic
      // Return true if successful
      return true;
    } catch (e) {
      return false;
    } finally {
      _isPrinting = false;
      notifyListeners();
    }
  }
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}