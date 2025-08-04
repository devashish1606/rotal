// import 'package:esc_pos_utils/esc_pos_utils.dart';
// import 'package:flutter/material.dart';
// import 'package:rotal/data/model/ticket_model.dart';
// import 'package:rotal/printer_module/pos_printer_serivce.dart';
// import 'package:rotal/printer_module/printer_service.dart';
//
// class PrintTicket {
//   final PrinterService printerService;
//
//   PrintTicket({PrinterService? printerService})
//       : printerService = printerService ?? PosPrinterService();
//
//   Future<void> call(TicketModel ticket, bool isDummy) async {
//     if (isDummy) {
//       await _simulatePrint(ticket);
//       return;
//     }
//
//     try {
//       // 1. Connect to printer
//       final connected = await printerService.connect();
//       if (!connected) throw Exception('Failed to connect to printer');
//
//       // 2. Print ticket
//       final printed = await printerService.printTicket(ticket);
//       if (!printed) throw Exception('Printing failed');
//
//       // 3. You can add logging here if needed
//       debugPrint('Ticket printed successfully: ${ticket.reservationNo}');
//     } catch (e) {
//       debugPrint('Printing failed: ${e.toString()}');
//       rethrow;
//     } finally {
//       await printerService.disconnect();
//     }
//   }
//
//   Future<void> _simulatePrint(TicketModel ticket) async {
//     // Generate preview for development/testing
//     final profile = await CapabilityProfile.load();
//     final generator = Generator(PaperSize.mm80, profile);
//
//     List<int> bytes = [];
//
//     // Header
//     bytes += generator.text('ROTEL HOTEL',
//         styles: PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size1));
//     bytes += generator.text('Receipt #${ticket.reservationNo}',
//         styles: PosStyles(align: PosAlign.center));
//     bytes += generator.hr();
//
//     // ... (rest of your ticket generation code)
//
//     bytes += generator.cut();
//
//     // Simulate delay
//     await Future.delayed(const Duration(seconds: 2));
//     debugPrint('Dummy print completed for ticket: ${ticket.reservationNo}');
//   }
// }