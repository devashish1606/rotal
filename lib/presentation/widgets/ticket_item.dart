import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rotal/data/model/ticket_model.dart';
import '../../domain/entity/ticket.dart';
import '../providers/ticket_provider.dart';
import '../screens/print_preview_screen.dart';

class TicketItem extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback onPrint;
  final VoidCallback onDummyPrint;

  const TicketItem({
    super.key,
    required this.ticket,
    required this.onPrint,
    required this.onDummyPrint,
  });

  @override
  Widget build(BuildContext context) {
    final ticketProvider = Provider.of<TicketProvider>(context, listen: true);
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.symmetric(
        horizontal: isLargeScreen ? 24 : 8,
        vertical: isLargeScreen ? 16 : 8,
      ),
      child: Padding(
        padding: EdgeInsets.all(isLargeScreen ? 24.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reservation Details',
              style: TextStyle(
                fontSize: isLargeScreen ? 28 : 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isLargeScreen ? 24 : 16),
            Container(
              width: double.infinity,
              height: isLargeScreen ? 240 : 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: ticket.imagePath.isNotEmpty
                      ? AssetImage(ticket.imagePath)
                      : const AssetImage('assets/images/rotel_home_img.jpeg'),
                ),
              ),
            ),
            SizedBox(height: isLargeScreen ? 16 : 8),
            _buildInfoRow(
              context,
              label: 'BOOKING NO.',
              value: ticket.reservationNo,
              isLargeScreen: isLargeScreen,
            ),
            SizedBox(height: isLargeScreen ? 12 : 4),
            _buildInfoRow(
              context,
              label: 'NAME',
              value: ticket.guestName,
              isLargeScreen: isLargeScreen,
            ),
            SizedBox(height: isLargeScreen ? 24 : 16),
            _buildRoomInfoRow(context, ticket, isLargeScreen),
            SizedBox(height: isLargeScreen ? 16 : 8),
            _buildDateRateRow(
              context,
              label1: 'ARRIVAL',
              value1: ticket.arrDate,
              label2: 'RATE TYPE',
              value2: ticket.statusId == '1' ? 'STANDARD' : 'SPECIAL',
              isLargeScreen: isLargeScreen,
            ),
            SizedBox(height: isLargeScreen ? 16 : 8),
            _buildDateRateRow(
              context,
              label1: 'DEPARTURE',
              value1: ticket.deptDate,
              label2: 'DAILY RATE',
              value2: '${_calculateDailyRate(ticket.totalBill, ticket.arrDate, ticket.deptDate)} ${ticket.currency}',
              isLargeScreen: isLargeScreen,
            ),
            SizedBox(height: isLargeScreen ? 16 : 8),
            _buildInfoRow(
              context,
              label: 'NO. OF NIGHTS',
              value: _calculateNights(ticket.arrDate, ticket.deptDate),
              isLargeScreen: isLargeScreen,
            ),
            SizedBox(height: isLargeScreen ? 24 : 16),
            Text(
              'Final Bill',
              style: TextStyle(
                fontSize: isLargeScreen ? 20 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: isLargeScreen ? 16 : 8),
            _buildBillContainer(context, ticket, isLargeScreen),
            SizedBox(height: isLargeScreen ? 16 : 4),
            _buildTotalRow(context, ticket, isLargeScreen),
            SizedBox(height: isLargeScreen ? 24 : 16),
            _buildActionButtons(context, ticketProvider, isLargeScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, {
        required String label,
        required String value,
        required bool isLargeScreen,
      }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isLargeScreen ? 16 : 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isLargeScreen ? 16 : 14,
              color: Colors.grey,
              fontWeight: label == 'NAME' ? FontWeight.w400 : FontWeight.normal,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: isLargeScreen ? 18 : 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomInfoRow(
      BuildContext context, Ticket ticket, bool isLargeScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isLargeScreen ? 16 : 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              ticket.roomName,
              style: TextStyle(
                fontSize: isLargeScreen ? 20 : 16,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFA5D589),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(isLargeScreen ? 10.0 : 8.0),
              child: Text(
                'INSPECTED',
                style: TextStyle(
                  fontSize: isLargeScreen ? 14 : 12,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRateRow(
      BuildContext context, {
        required String label1,
        required String value1,
        required String label2,
        required String value2,
        required bool isLargeScreen,
      }) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoRow(
            context,
            label: label1,
            value: value1,
            isLargeScreen: isLargeScreen,
          ),
        ),
        Expanded(
          child: _buildInfoRow(
            context,
            label: label2,
            value: value2,
            isLargeScreen: isLargeScreen,
          ),
        ),
      ],
    );
  }

  Widget _buildBillContainer(BuildContext context, Ticket ticket, bool isLargeScreen) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isLargeScreen ? 24 : 16,
        vertical: isLargeScreen ? 16 : 12,
      ),
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.deepPurple.shade200,
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ...ticket.transactions.map((transaction) => Padding(
            padding: EdgeInsets.only(bottom: isLargeScreen ? 12 : 8),
            child: Row(
              children: [
                Text(
                  transaction['transaction_name'] ?? 'ACCOMMODATION',
                  style: TextStyle(
                    fontSize: isLargeScreen ? 16 : 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Spacer(),
                Text(
                  '${transaction['total_amount']} ${transaction['transaction_currency']}',
                  style: TextStyle(
                    fontSize: isLargeScreen ? 18 : 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildTotalRow(BuildContext context, Ticket ticket, bool isLargeScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isLargeScreen ? 16 : 8),
      child: Row(
        children: [
          Text(
            'TOTAL',
            style: TextStyle(
              fontSize: isLargeScreen ? 16 : 14,
              color: Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
          const Spacer(),
          Text(
            '${ticket.totalBill} ${ticket.currency}',
            style: TextStyle(
              fontSize: isLargeScreen ? 18 : 15,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, TicketProvider provider, bool isLargeScreen) {
    return Column(
      children: [
        _buildButton(
          context,
          label: 'Pay Now',
          backgroundColor: const Color(0xFFA5D589),
          textColor: Colors.white,
          icon: Icons.arrow_circle_right_outlined,
          // onPressed: onPrint,
          onPressed: (){
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PrintPreviewScreen(ticket: ticket),
                ),
              );

          },
          isLargeScreen: isLargeScreen,
        ),
        if (provider.isPrinting)
          Padding(
            padding: EdgeInsets.symmetric(vertical: isLargeScreen ? 12 : 8),
            child: const LinearProgressIndicator(),
          ),
        SizedBox(height: isLargeScreen ? 20 : 16),
        _buildButton(
          context,
          label: 'Print',
          backgroundColor: Colors.white,
          textColor: const Color(0xFFA5D589),
          icon: Icons.print,
          onPressed: (){
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PrintPreviewScreen(ticket: ticket),
              ),
            );

          },
          isLargeScreen: isLargeScreen,
          isOutlined: true,
        ),
      ],
    );
  }

  Widget _buildButton(
      BuildContext context, {
        required String label,
        required Color backgroundColor,
        required Color textColor,
        required IconData icon,
        required VoidCallback onPressed,
        required bool isLargeScreen,
        bool isOutlined = false,
      }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: isLargeScreen ? 56 : 48,
        decoration: BoxDecoration(
          color: isOutlined ? Colors.white : backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: isOutlined
              ? Border.all(color: const Color(0xFFA5D589), width: 2)
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isLargeScreen ? 16 : 10,
            isLargeScreen ? 12 : 8,
            isLargeScreen ? 16 : 12,
            isLargeScreen ? 12 : 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: isLargeScreen ? 16 : 13,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              CircleAvatar(
                radius: isLargeScreen ? 12 : 10,
                backgroundColor: isOutlined
                    ? const Color(0xFFA5D589).withOpacity(0.3)
                    : Colors.white.withOpacity(0.3),
                child: Icon(
                  icon,
                  size: isLargeScreen ? 16 : 12,
                  color: isOutlined ? const Color(0xFFA5D589) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _calculateNights(String arrival, String departure) {
    try {
      final arr = DateTime.parse(arrival);
      final dep = DateTime.parse(departure);
      return dep.difference(arr).inDays.toString();
    } catch (e) {
      return '0';
    }
  }

  String _calculateDailyRate(String totalBill, String arrival, String departure) {
    try {
      final nights = int.tryParse(_calculateNights(arrival, departure)) ?? 1;
      final total = double.tryParse(totalBill) ?? 0;
      return (total / nights).toStringAsFixed(2);
    } catch (e) {
      return '0';
    }
  }
}