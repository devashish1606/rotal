import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rotal/data/model/ticket_model.dart';
import '../providers/ticket_provider.dart';

class PrintPreviewScreen extends StatelessWidget {
  final TicketModel ticket;

  const PrintPreviewScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1200;
    final isDesktop = size.width >= 1200;
    final ticketProvider = Provider.of<TicketProvider>(context, listen: true);
    final isLoading = ticketProvider.isPrinting;

    Future<void> _handlePrint() async {
      // Option 1: If you can modify TicketProvider (recommended)
      final success = await ticketProvider.printTicketAction(context, false, ticket);
      if (!success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Printing failed. Please try again.')),
        );
      }

      // OR

      // Option 2: If you cannot modify TicketProvider
      // try {
      //   await ticketProvider.printTicketAction(context, false, ticket);
      // } catch (e) {
      //   if (context.mounted) {
      //     ScaffoldMessenger.of(context).showSnackBar(
      //       const SnackBar(content: Text('Printing failed. Please try again.')),
      //     );
      //   }
      // }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Print Preview'),
        actions: [
          if (isDesktop)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                icon: isLoading
                    ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.print, size: 20),
                label: isLoading ? const Text('Printing...') : const Text('Print Receipt'),
                onPressed: isLoading ? null : _handlePrint,
              ),
            )
          else
            IconButton(
              icon: isLoading
                  ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.print),
              onPressed: isLoading ? null : _handlePrint,
            ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: _getMaxWidth(size.width),
          ),
          padding: _getPadding(size.width),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: _getInnerPadding(size.width),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // POS-style receipt header
                    _buildReceiptHeader(context, size.width),
                    const Divider(thickness: 1, height: 24),

                    // Booking information
                    _buildReceiptLine('Booking No:', ticket.reservationNo, size.width),
                    _buildReceiptLine('Guest:', ticket.guestName, size.width),
                    _buildReceiptLine('Room:', ticket.roomName, size.width),
                    _buildReceiptLine('Arrival:', ticket.arrDate, size.width),
                    _buildReceiptLine('Departure:', ticket.deptDate, size.width),

                    const Divider(thickness: 1, height: 24),

                    // Transactions
                    ...ticket.transactions.map((transaction) =>
                        _buildReceiptLine(
                          transaction['transaction_name'] ?? 'Item',
                          '${transaction['total_amount']} ${transaction['transaction_currency']}',
                          size.width,
                          isBold: true,
                        )
                    ).toList(),

                    const Divider(thickness: 1, height: 24),

                    // Totals
                    _buildReceiptLine('Total Bill:', '${ticket.totalBill} ${ticket.currency}', size.width, isBold: true),
                    _buildReceiptLine('Paid:', '${ticket.totalPaid} ${ticket.currency}', size.width),
                    _buildReceiptLine('Balance:', '${ticket.totalRemaining} ${ticket.currency}', size.width, isBold: true),

                    SizedBox(height: isMobile ? 20 : 30),

                    // Footer
                    _buildReceiptFooter(context, size.width),

                    SizedBox(height: isMobile ? 20 : 40),

                    // Print button for mobile/tablet
                    if (!isDesktop)
                      SizedBox(
                        width: isTablet ? size.width * 0.4 : size.width * 0.7,
                        child: ElevatedButton.icon(
                          icon: isLoading
                              ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Icon(Icons.print),
                          label: isLoading
                              ? Text(
                            'Printing...',
                            style: TextStyle(
                              fontSize: isTablet ? 16 : 14,
                            ),
                          )
                              : Text(
                            'Print Receipt',
                            style: TextStyle(
                              fontSize: isTablet ? 16 : 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: isTablet ? 16 : 12,
                            ),
                          ),
                          onPressed: isLoading ? null : _handlePrint,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _getMaxWidth(double screenWidth) {
    if (screenWidth < 600) return 320;
    if (screenWidth < 1200) return 500;
    return 600;
  }

  EdgeInsets _getPadding(double screenWidth) {
    if (screenWidth < 600) return const EdgeInsets.all(20);
    if (screenWidth < 1200) return const EdgeInsets.symmetric(vertical: 30, horizontal: 40);
    return const EdgeInsets.symmetric(vertical: 40, horizontal: 80);
  }

  EdgeInsets _getInnerPadding(double screenWidth) {
    if (screenWidth < 600) return const EdgeInsets.all(16);
    if (screenWidth < 1200) return const EdgeInsets.all(24);
    return const EdgeInsets.all(32);
  }

  Widget _buildReceiptHeader(BuildContext context, double screenWidth) {
    final isLarge = screenWidth >= 600;
    return Column(
      children: [
        Text(
          'HOTEL RECEIPT',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: isLarge ? 22 : 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Rotel Hotel',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontSize: isLarge ? 18 : 16,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${DateTime.now().toLocal()}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: isLarge ? 14 : 12,
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptLine(String label, String value, double screenWidth, {bool isBold = false}) {
    final isLarge = screenWidth >= 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isLarge ? 8 : 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isLarge ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isLarge ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptFooter(BuildContext context, double screenWidth) {
    final isLarge = screenWidth >= 600;
    return Column(
      children: [
        Text(
          'Thank you for staying with us!',
          style: TextStyle(
            fontSize: isLarge ? 16 : 14,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Customer Service: +995 123 456 789',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: isLarge ? 14 : 12,
          ),
        ),
      ],
    );
  }
}