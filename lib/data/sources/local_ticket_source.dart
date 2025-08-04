import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import '../../domain/entity/ticket.dart';
import '../model/ticket_model.dart';

class PrinterConnectionException implements Exception {
  final String message;
  PrinterConnectionException(this.message);
}

class LocalTicketSource {
  Future<List<TicketModel>> getTicketDetails() async {
    return [
      TicketModel(
        bookingId: '849',
        reservationNo: '948',
        guestName: 'JOHN DOE',
        email: 'john@example.com',
        roomName: 'BUDGET TWIN ROOM',
        imagePath: 'assets/images/uploads/03.jpg',
        description: 'Budget room with twin beds',
        currency: 'GEL',
        totalBill: '230',
        totalPaid: '100',
        totalRemaining: '130',
        arrDate: '2025-07-05',
        deptDate: '2025-07-07',
        totalAdult: '2',
        totalChildren: '0',
        statusId: '1',
        transactions: [
          {
            'transaction_date': '2025-07-05',
            'transaction_name': 'Accommodation',
            'total_amount': '115',
            'transaction_type': 'cr',
            'transaction_currency': 'GEL'
          },
          {
            'transaction_date': '2025-07-06',
            'transaction_name': 'Accommodation',
            'total_amount': '115',
            'transaction_type': 'cr',
            'transaction_currency': 'GEL'
          }
        ],
      ),
    ];
  }

  Future<void> printTicket(Ticket ticket, bool isDummy) async {
    if (isDummy) {
      await Future.delayed(const Duration(seconds: 2));
      return;
    }

    const PaperSize paper = PaperSize.mm80;
    final profile = await CapabilityProfile.load();
    final printer = NetworkPrinter(paper, profile);

    final PosPrintResult res = await printer.connect('192.168.1.100', port: 9100);

    if (res == PosPrintResult.success) {
      await _printTicketContent(printer, ticket);
      printer.disconnect();
    } else {
      throw PrinterConnectionException('Failed to connect to printer');
    }
  }

  Future<void> _printTicketContent(NetworkPrinter printer, Ticket ticket) async {
    // Print header
    printer.text('HOTEL RECEIPT', styles: const PosStyles(align: PosAlign.center, bold: true, height: PosTextSize.size2));
    printer.hr();

    // Print booking info
    printer.text('Booking No: ${ticket.reservationNo}', styles: const PosStyles(bold: true));
    printer.text('Guest: ${ticket.guestName}');
    printer.text('Room: ${ticket.roomName}');
    printer.text('Arrival: ${ticket.arrDate}');
    printer.text('Departure: ${ticket.deptDate}');
    printer.text('Adults: ${ticket.totalAdult}  Children: ${ticket.totalChildren}');
    printer.hr();

    // Print transactions
    printer.text('TRANSACTIONS', styles: const PosStyles(align: PosAlign.center, bold: true));
    for (var transaction in ticket.transactions) {
      printer.row([
        PosColumn(
          text: transaction['transaction_name'] ?? '',
          width: 6,
        ),
        PosColumn(
          text: '${transaction['total_amount']} ${transaction['transaction_currency']}',
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }
    printer.hr();

    // Print totals
    printer.row([
      PosColumn(
        text: 'TOTAL BILL:',
        width: 6,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: '${ticket.totalBill} ${ticket.currency}',
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);
    printer.row([
      PosColumn(
        text: 'PAID:',
        width: 6,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: '${ticket.totalPaid} ${ticket.currency}',
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);
    printer.row([
      PosColumn(
        text: 'BALANCE:',
        width: 6,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: '${ticket.totalRemaining} ${ticket.currency}',
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);

    printer.feed(2);
    printer.text('Thank you for staying with us!', styles: const PosStyles(align: PosAlign.center));
    printer.cut();
  }
}