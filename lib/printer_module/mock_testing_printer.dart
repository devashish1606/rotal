// import 'dart:io';
//
// import 'package:rotal/printer_module/printer_service.dart';
//
// import '../data/model/ticket_model.dart';
//
// class MockPrinterService implements PrinterService {
//   @override
//   Future<bool> connect() async => true;
//
//   @override
//   Future<bool> printTicket(TicketModel ticket) async {
//     // Save print output to file for verification
//     final file = File('print_${DateTime.now().millisecondsSinceEpoch}.txt');
//     await file.writeAsString('PRINT OUTPUT:\n${ticket.toString()}');
//     return true;
//   }
//
//   @override
//   Future<void> disconnect() async {}
// }