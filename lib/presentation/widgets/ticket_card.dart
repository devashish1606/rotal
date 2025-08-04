import 'package:flutter/material.dart';
import '../../domain/entity/ticket.dart';

class TicketCard extends StatelessWidget {
  final Ticket ticket;

  const TicketCard({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with room type and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ticket.roomName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(ticket.statusId),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(ticket.statusId),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Guest information
            Text(
              ticket.guestName,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (ticket.email.isNotEmpty) Text(ticket.email),
            const SizedBox(height: 8),

            // Booking details
            _buildDetailRow('Booking No', ticket.reservationNo),
            _buildDetailRow('Arrival', ticket.arrDate),
            _buildDetailRow('Departure', ticket.deptDate),
            _buildDetailRow('Guests', '${ticket.totalAdult} Adults, ${ticket.totalChildren} Children'),
            const SizedBox(height: 12),

            // Transactions
            Text(
              'Transactions',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            ...ticket.transactions.map((transaction) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(transaction['transaction_name'] ?? ''),
                  Text(
                    '${transaction['total_amount']} ${transaction['transaction_currency']}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )),
            const Divider(height: 24),

            // Totals
            _buildTotalRow('Total Bill', '${ticket.totalBill} ${ticket.currency}'),
            _buildTotalRow('Total Paid', '${ticket.totalPaid} ${ticket.currency}'),
            _buildTotalRow(
              'Balance Due',
              '${ticket.totalRemaining} ${ticket.currency}',
              isHighlighted: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.grey),
          ),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              color: isHighlighted ? Colors.blue.shade800 : Colors.black,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              color: isHighlighted ? Colors.blue.shade800 : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String statusId) {
    switch (statusId) {
      case '1': // Confirmed
        return Colors.green;
      case '2': // Checked-in
        return Colors.blue;
      case '3': // Checked-out
        return Colors.purple;
      case '4': // Cancelled
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String statusId) {
    switch (statusId) {
      case '1':
        return 'Confirmed';
      case '2':
        return 'Checked-in';
      case '3':
        return 'Checked-out';
      case '4':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }
}