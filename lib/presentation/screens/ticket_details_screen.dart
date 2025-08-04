import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ticket_provider.dart';
import '../widgets/ticket_item.dart';

class TicketDetailsScreen extends StatefulWidget {
  final String searchQuery;

  const TicketDetailsScreen({
    super.key,
    required this.searchQuery,
  });

  @override
  State<TicketDetailsScreen> createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends State<TicketDetailsScreen> {
  late final TextEditingController _searchController;
  late final TicketProvider provider;

  @override
  void initState() {
    super.initState();
    // Initialize the search controller with the passed search query
    _searchController = TextEditingController(text: widget.searchQuery);
    // Get the provider instance
    provider = Provider.of<TicketProvider>(context, listen: false);
    // Perform initial search after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.searchBooking(widget.searchQuery);
    });
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if the screen is large (tablet/desktop size)
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<TicketProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // SEARCH BAR IMPLEMENTATION
              // Padding(
              //   padding: EdgeInsets.all(isLargeScreen ? 24 : 16),
              //   child: Container(
              //     decoration: BoxDecoration(
              //       // Background color for the search bar
              //       color: Colors.grey.shade100,
              //       // Rounded corners
              //       borderRadius: BorderRadius.circular(25),
              //       // Border styling
              //       border: Border.all(
              //         color: Colors.blueAccent.withOpacity(0.3),
              //         width: 1.5,
              //       ),
              //       // Shadow effect
              //       boxShadow: [
              //         BoxShadow(
              //           color: Colors.grey.withOpacity(0.1),
              //           spreadRadius: 1,
              //           blurRadius: 5,
              //           offset: const Offset(0, 2),
              //         ),
              //       ],
              //     ),
              //     child: Padding(
              //       // Horizontal padding adjusts based on screen size
              //       padding: EdgeInsets.symmetric(
              //           horizontal: isLargeScreen ? 24 : 16),
              //       child: Row(
              //         children: [
              //           // Search icon
              //           const Icon(Icons.search, color: Colors.blueAccent),
              //           // Spacing between icon and text field
              //           SizedBox(width: isLargeScreen ? 16 : 8),
              //           // Expanded text field to take remaining space
              //           Expanded(
              //             child: TextField(
              //               controller: _searchController,
              //               decoration: InputDecoration(
              //                 hintText: 'Search by phone number...',
              //                 // Remove default underline border
              //                 border: InputBorder.none,
              //                 // Adjust hint text size for large screens
              //                 hintStyle: TextStyle(
              //                   fontSize: isLargeScreen ? 16 : null,
              //                 ),
              //               ),
              //               // Adjust text size for large screens
              //               style: TextStyle(
              //                 fontSize: isLargeScreen ? 16 : null,
              //               ),
              //               // Set keyboard type to phone number pad
              //               keyboardType: TextInputType.phone,
              //               // Trigger search when user submits
              //               onSubmitted: (value) {
              //                 provider.searchBooking(value);
              //               },
              //             ),
              //           ),
              //           // Clear text button (only shown when there's text)
              //           if (_searchController.text.isNotEmpty)
              //             IconButton(
              //               icon: Icon(
              //                 Icons.clear,
              //                 color: Colors.grey,
              //                 size: isLargeScreen ? 28 : 24,
              //               ),
              //               onPressed: () {
              //                 _searchController.clear();
              //                 provider.searchBooking('');
              //               },
              //             ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ),
              // Loading indicator during search
              if (provider.isSearching)
                const LinearProgressIndicator(),
              // Error message display
              if (provider.errorMessage != null)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLargeScreen ? 24 : 16,
                  ),
                  child: Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              // Main content area
              Expanded(
                child: _buildContent(provider, isLargeScreen),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(TicketProvider provider, bool isLargeScreen) {
    // Show loading indicator when data is loading
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show empty state when no tickets found
    if (provider.tickets.isEmpty) {
      return Center(
        child: Text(
          'No bookings found',
          style: TextStyle(
            fontSize: isLargeScreen ? 20 : 16,
          ),
        ),
      );
    }

    // Ticket list with pull-to-refresh functionality
    return RefreshIndicator(
      onRefresh: () => provider.searchBooking(_searchController.text),
      child: ListView.builder(
        // Adjust padding based on screen size
        padding: EdgeInsets.symmetric(
          horizontal: isLargeScreen ? 24 : 8,
          vertical: isLargeScreen ? 16 : 8,
        ),
        itemCount: provider.tickets.length,
        itemBuilder: (context, index) {
          final ticket = provider.tickets[index];
          return TicketItem(
            ticket: ticket,
            onPrint: () => provider.printTicketAction(context, false, ticket),
            onDummyPrint: () => provider.printTicketAction(context, true, ticket),
          );
        },
      ),
    );
  }
}