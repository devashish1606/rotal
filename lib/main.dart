import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rotal/core/theme/app_theme.dart';
import 'package:rotal/data/repositories/ticket_repositories_impl.dart';
import 'package:rotal/data/sources/local_ticket_source.dart';
import 'package:rotal/domain/usecases/get_ticket_details.dart';
import 'package:rotal/domain/usecases/print_ticket.dart';
import 'package:rotal/presentation/providers/auth_provider.dart';
import 'package:rotal/presentation/providers/home_provder.dart';
import 'package:rotal/presentation/providers/ticket_provider.dart';
import 'package:rotal/presentation/screens/credential_screen.dart';
import 'package:rotal/presentation/screens/home_page.dart';
import 'package:rotal/presentation/screens/search_page.dart';
import 'package:rotal/presentation/screens/ticket_details_screen.dart';

// void main() {
//   runApp(const TicketPrinterApp());
// }

// class TicketPrinterApp extends StatelessWidget {
//   const TicketPrinterApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Initialize dependencies
//     final ticketRepository = TicketRepositoryImpl(LocalTicketSource());
//     final getTicketDetails = GetTicketDetails(ticketRepository);
//     final printTicket = PrintTicket(ticketRepository);
//
//     return MultiProvider(
//       providers: [
//         // Add AuthProvider first since other providers may depend on it
//         ChangeNotifierProvider(create: (_) => AuthProvider()),
//         ChangeNotifierProvider(
//           create: (_) => TicketProvider(
//             getTicketDetails: getTicketDetails,
//             printTicket: printTicket,
//           ),
//         ),
//         ChangeNotifierProvider(
//           create: (_) => HotelProvider(),
//         ),
//       ],
//       child: MaterialApp(
//         title: 'Hotel Ticket Printer',
//         debugShowCheckedModeBanner: false,
//         theme: AppTheme.lightTheme,
//         // Initial route based on auth status
//         home: Consumer<AuthProvider>(
//           builder: (context, authProvider, _) {
//             // Show loading screen while checking auth status
//             if (authProvider.isLoading) {
//               return const Scaffold(
//                 body: Center(child: CircularProgressIndicator()),
//               );
//             }
//             // Redirect to appropriate screen
//             return authProvider.hasCredentials
//                 ? const WelcomeScreen()
//                 : const CredentialsScreen();
//           },
//         ),
//         routes: {
//           '/credentials': (context) => const CredentialsScreen(),
//           '/home': (context) => const WelcomeScreen(),
//           '/search': (context) => const SearchScreen(),
//           '/ticket': (context) {
//             // Get the search query from route arguments
//             final args = ModalRoute.of(context)!.settings.arguments as String?;
//             return TicketDetailsScreen(searchQuery: args ?? '');
//           },
//           '/welcome': (context) => const WelcomeScreen(),
//         },
//         onGenerateRoute: (settings) {
//           // Handle deep linking or custom routes if needed
//           return null; // Let the framework handle the rest
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:usb_serial/usb_serial.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:typed_data';

import 'dart:async';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiosk Printer App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: KioskHomePage(),
    );
  }
}

class KioskHomePage extends StatefulWidget {
  @override
  _KioskHomePageState createState() => _KioskHomePageState();
}

class _KioskHomePageState extends State<KioskHomePage> {
  UsbPort? _usbPort;
  List<UsbDevice> _devices = [];
  bool _isConnected = false;
  bool _isPrinting = false;
  String _statusMessage = "Ready to print";
  StreamSubscription<String>? _subscription;

  // Hardcoded ticket data
  final Map<String, dynamic> ticketData = {
    'businessName': 'KIOSK SERVICES',
    'address': '123 Main Street, City, State 12345',
    'phone': '+1 (555) 123-4567',
    'ticketNumber': 'TKT-2024-001',
    'date': DateTime.now(),
    'items': [
      {'name': 'Service Fee', 'price': 10.00},
      {'name': 'Processing Fee', 'price': 2.50},
      {'name': 'Tax', 'price': 1.00},
    ],
    'total': 13.50,
    'paymentMethod': 'Cash',
    'customerInfo': 'Thank you for using our kiosk!'
  };

  @override
  void initState() {
    super.initState();
    _initializeUSB();
  }

  Future<void> _initializeUSB() async {
    // Request permissions
    await _requestPermissions();

    // Get available USB devices
    await _getUSBDevices();
  }

  Future<void> _requestPermissions() async {
    await Permission.storage.request();
  }

  Future<void> _getUSBDevices() async {
    try {
      List<UsbDevice> devices = await UsbSerial.listDevices();
      setState(() {
        _devices = devices;
        _statusMessage = "Found ${devices.length} USB device(s)";
      });

      if (devices.isNotEmpty) {
        await _connectToDevice(devices.first);
      } else {
        setState(() {
          _statusMessage = "No USB devices found";
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Error getting USB devices: $e";
      });
    }
  }

  Future<void> _connectToDevice(UsbDevice device) async {
    try {
      setState(() {
        _statusMessage = "Connecting to device...";
      });

      _usbPort = await device.create();

      if (_usbPort != null) {
        bool opened = await _usbPort!.open();
        if (opened) {
          await _usbPort!.setDTR(true);
          await _usbPort!.setRTS(true);
          await _usbPort!.setPortParameters(
            9600, // baudRate
            UsbPort.DATABITS_8,
            UsbPort.STOPBITS_1,
            UsbPort.PARITY_NONE,
          );

          setState(() {
            _isConnected = true;
            _statusMessage = "Connected to printer successfully";
          });
        } else {
          setState(() {
            _statusMessage = "Failed to open USB port";
          });
        }
      } else {
        setState(() {
          _statusMessage = "Failed to create USB port";
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Connection failed: $e";
      });
    }
  }

  // ESC/POS command generator
  List<int> _generateESCPOSCommands() {
    List<int> bytes = [];

    // Initialize printer
    bytes.addAll([0x1B, 0x40]); // ESC @

    // Set character set to UTF-8
    bytes.addAll([0x1B, 0x74, 0x01]);

    // Center align
    bytes.addAll([0x1B, 0x61, 0x01]);

    // Bold and double size
    bytes.addAll([0x1B, 0x21, 0x30]);
    bytes.addAll(ticketData['businessName'].toString().codeUnits);
    bytes.addAll([0x0A, 0x0A]); // New lines

    // Normal size
    bytes.addAll([0x1B, 0x21, 0x00]);
    bytes.addAll(ticketData['address'].toString().codeUnits);
    bytes.addAll([0x0A]);
    bytes.addAll(ticketData['phone'].toString().codeUnits);
    bytes.addAll([0x0A, 0x0A]);

    // Separator line
    bytes.addAll('----------------------------------------'.codeUnits);
    bytes.addAll([0x0A]);

    // Left align
    bytes.addAll([0x1B, 0x61, 0x00]);

    // Ticket info
    bytes.addAll([0x1B, 0x21, 0x08]); // Bold
    bytes.addAll('Ticket: ${ticketData['ticketNumber']}'.codeUnits);
    bytes.addAll([0x0A]);
    bytes.addAll([0x1B, 0x21, 0x00]); // Normal
    // bytes.addAll('Date: ${DateFormat('yyyy-MM-dd HH:mm').format(ticketData['date'])}'.codeUnits);
    bytes.addAll('Date: 12-07-2025'.codeUnits);
    bytes.addAll([0x0A, 0x0A]);

    // Items
    for (var item in ticketData['items']) {
      String itemLine = '${item['name']}';
      String priceLine = '\$${item['price'].toStringAsFixed(2)}';

      // Pad item name to align price to right
      int padding = 40 - itemLine.length - priceLine.length;
      if (padding > 0) {
        itemLine += ' ' * padding;
      }
      itemLine += priceLine;

      bytes.addAll(itemLine.codeUnits);
      bytes.addAll([0x0A]);
    }

    bytes.addAll([0x0A]);
    bytes.addAll('----------------------------------------'.codeUnits);
    bytes.addAll([0x0A]);

    // Total
    bytes.addAll([0x1B, 0x21, 0x08]); // Bold
    String totalLine = 'TOTAL: \$${ticketData['total'].toStringAsFixed(2)}';
    bytes.addAll(totalLine.codeUnits);
    bytes.addAll([0x0A, 0x0A]);
    bytes.addAll([0x1B, 0x21, 0x00]); // Normal

    // Payment info
    bytes.addAll('Payment: ${ticketData['paymentMethod']}'.codeUnits);
    bytes.addAll([0x0A, 0x0A]);

    // Center align for footer
    bytes.addAll([0x1B, 0x61, 0x01]);
    bytes.addAll(ticketData['customerInfo'].toString().codeUnits);
    bytes.addAll([0x0A, 0x0A]);

    bytes.addAll([0x1B, 0x21, 0x08]); // Bold
    bytes.addAll('Thank you for your business!'.codeUnits);
    bytes.addAll([0x0A, 0x0A, 0x0A]);

    // Cut paper
    bytes.addAll([0x1D, 0x56, 0x42, 0x00]); // Full cut

    return bytes;
  }

  Future<void> _printTicket() async {
    if (!_isConnected || _usbPort == null) {
      setState(() {
        _statusMessage = "Printer not connected";
      });
      return;
    }

    setState(() {
      _isPrinting = true;
      _statusMessage = "Printing ticket...";
    });

    try {
      // Generate ESC/POS commands
      List<int> commands = _generateESCPOSCommands();

      // Send to printer
      await _usbPort!.write(Uint8List.fromList(commands));

      // Wait a bit for printing to complete
      await Future.delayed(Duration(seconds: 2));

      setState(() {
        _isPrinting = false;
        _statusMessage = "Ticket printed successfully!";
      });

    } catch (e) {
      setState(() {
        _isPrinting = false;
        _statusMessage = "Print failed: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kiosk Printer'),
        backgroundColor: Colors.blue[800],
      ),
      body: Container(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      _isConnected ? Icons.print : Icons.print_disabled,
                      size: 48,
                      color: _isConnected ? Colors.green : Colors.red,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Printer Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      _statusMessage,
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Device Info
            if (_devices.isNotEmpty)
              Card(
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connected Device:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Product: ${_devices.first.productName ?? 'Unknown'}'),
                      Text('Manufacturer: ${_devices.first.manufacturerName ?? 'Unknown'}'),
                      Text('VID: ${_devices.first.vid}, PID: ${_devices.first.pid}'),
                    ],
                  ),
                ),
              ),

            SizedBox(height: 20),

            // Ticket Preview Card
            Expanded(
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ticket Preview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Divider(),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Column(
                                    children: [
                                      Text(
                                        ticketData['businessName'],
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(ticketData['address']),
                                      Text(ticketData['phone']),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  'Ticket: ${ticketData['ticketNumber']}',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text('Date: 12-07-2025'),
                                SizedBox(height: 20),
                                ...ticketData['items'].map<Widget>((item) =>
                                    Padding(
                                      padding: EdgeInsets.symmetric(vertical: 2),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(item['name']),
                                          Text('\$${item['price'].toStringAsFixed(2)}'),
                                        ],
                                      ),
                                    ),
                                ).toList(),
                                Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'TOTAL',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      '\$${ticketData['total'].toStringAsFixed(2)}',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20),
                                Text('Payment: ${ticketData['paymentMethod']}'),
                                SizedBox(height: 10),
                                Center(
                                  child: Column(
                                    children: [
                                      Text(
                                        ticketData['customerInfo'],
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Thank you for your business!',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _getUSBDevices,
                    child: Text('Refresh Devices'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isConnected && !_isPrinting ? _printTicket : null,
                    child: _isPrinting
                        ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Printing...'),
                      ],
                    )
                        : Text('Print Ticket'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _usbPort?.close();
    super.dispose();
  }
}
