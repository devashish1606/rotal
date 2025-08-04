// import 'package:esc_pos_utils/esc_pos_utils.dart';
// import 'package:esc_pos_bluetooth/esc_pos_bluetooth.dart';
// import '../data/model/ticket_model.dart';
// import 'printer_service.dart';
//
// class PosPrinterService implements PrinterService {
//   final PrinterBluetoothManager _printerManager = PrinterBluetoothManager();
//   PrinterBluetooth? _connectedPrinter;
//
//   @override
//   Future<bool> connect() async {
//     try {
//       // Start scanning for Bluetooth printers
//       _printerManager.startScan(Duration(seconds: 4));
//
//       // Get the first batch of scan results
//       List<PrinterBluetooth> printers = await _printerManager.scanResults.first;
//
//       // Stop scanning
//       _printerManager.stopScan();
//
//       if (printers.isEmpty) {
//         print('No printers found');
//         return false;
//       }
//
//       // Select the first printer
//       _connectedPrinter = printers.first;
//       _printerManager.selectPrinter(_connectedPrinter!); // Select the printer
//       return true;
//     } catch (e) {
//       print('Error discovering printers: $e');
//       return false;
//     }
//   }
//
//   @override
//   Future<bool> printTicket(TicketModel ticket) async {
//     try {
//       if (_connectedPrinter == null) {
//         print('No printer selected');
//         return false;
//       }
//
//       // Generate POS ticket
//       final profile = await CapabilityProfile.load();
//       final generator = Generator(PaperSize.mm80, profile);
//
//       List<int> bytes = [];
//
//       // Header
//       bytes += generator.text(
//         'ROTEL HOTEL',
//         styles: PosStyles(
//           align: PosAlign.center,
//           bold: true,
//           height: PosTextSize.size1,
//         ),
//       );
//       bytes += generator.text(
//         'Receipt #${ticket.reservationNo}',
//         styles: PosStyles(align: PosAlign.center),
//       );
//       bytes += generator.hr();
//
//       // Guest Info
//       bytes += generator.row([
//         PosColumn(text: 'Guest:', width: 4),
//         PosColumn(text: ticket.guestName, width: 8),
//       ]);
//
//       bytes += generator.row([
//         PosColumn(text: 'Room:', width: 4),
//         PosColumn(text: ticket.roomName, width: 8),
//       ]);
//
//       // Dates
//       bytes += generator.row([
//         PosColumn(text: 'Arrival:', width: 4),
//         PosColumn(text: ticket.arrDate, width: 8),
//       ]);
//
//       bytes += generator.row([
//         PosColumn(text: 'Departure:', width: 4),
//         PosColumn(text: ticket.deptDate, width: 8),
//       ]);
//
//       bytes += generator.hr();
//
//       // Transactions
//       for (var transaction in ticket.transactions) {
//         bytes += generator.row([
//           PosColumn(
//             text: transaction['transaction_name'] ?? 'Item',
//             width: 8,
//             styles: PosStyles(bold: true),
//           ),
//           PosColumn(
//             text: '${transaction['total_amount']} ${transaction['transaction_currency']}',
//             width: 4,
//             styles: PosStyles(align: PosAlign.right),
//           ),
//         ]);
//       }
//
//       bytes += generator.hr();
//
//       // Totals
//       bytes += generator.row([
//         PosColumn(text: 'TOTAL:', width: 6, styles: PosStyles(bold: true)),
//         PosColumn(
//           text: '${ticket.totalBill} ${ticket.currency}',
//           width: 6,
//           styles: PosStyles(align: PosAlign.right, bold: true),
//         ),
//       ]);
//
//       // Footer
//       bytes += generator.feed(2);
//       bytes += generator.text(
//         'Thank you for staying with us!',
//         styles: PosStyles(align: PosAlign.center),
//       );
//       bytes += generator.text(
//         'Customer Service: +995 123 456 789',
//         styles: PosStyles(align: PosAlign.center),
//       );
//       bytes += generator.feed(2);
//       bytes += generator.cut();
//
//       // Print the ticket
//       await _printerManager.printTicket(bytes);
//       return true;
//     } catch (e) {
//       print('Error printing ticket: $e');
//       return false;
//     }
//   }
//
//   @override
//   Future<void> disconnect() async {
//     try {
//       _connectedPrinter = null; // Clear the selected printer
//     } catch (e) {
//       print('Error during disconnect: $e');
//     }
//   }
// }