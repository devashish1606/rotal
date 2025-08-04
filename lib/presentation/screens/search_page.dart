import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ticket_provider.dart';
import 'ticket_details_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final isLargeScreen = MediaQuery.of(context).size.width > 600;
    final appBarTitleSize = isLargeScreen ? 28.0 : 22.0;
    final searchPadding = isLargeScreen ? 32.0 : 20.0;
    final iconSize = isLargeScreen ? 28.0 : 24.0;
    final hintFontSize = isLargeScreen ? 18.0 : 16.0;
    final borderRadius = isLargeScreen ? 30.0 : 25.0;

    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: appBarTitleSize,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            children: const <TextSpan>[
              TextSpan(text: 'Search by '),
              TextSpan(
                text: 'Phone Number & Booking Id ',
                style: TextStyle(color: Colors.blueAccent),
              ),
            ],
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            size: iconSize,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isLargeScreen ? 800 : double.infinity,
          ),
          padding: EdgeInsets.all(searchPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(
                    color: Colors.blueAccent.withOpacity(0.3),
                    width: isLargeScreen ? 2.0 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLargeScreen ? 24.0 : 16.0,
                    vertical: isLargeScreen ? 4.0 : 0,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search,
                        color: Colors.blueAccent,
                        size: iconSize,
                      ),
                      SizedBox(width: isLargeScreen ? 16.0 : 8.0),
                      Expanded(
                        child: TextField(
                          controller: controller,
                          decoration: InputDecoration(
                            hintText: 'Enter phone number...',
                            hintStyle: TextStyle(fontSize: hintFontSize),
                            border: InputBorder.none,
                          ),
                          style: TextStyle(fontSize: hintFontSize),
                          keyboardType: TextInputType.phone,
                          onSubmitted: (value) {
                            _navigateToDetailsScreen(context, value);
                          },
                        ),
                      ),
                      if (controller.text.isNotEmpty)
                        IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: Colors.grey,
                            size: iconSize,
                          ),
                          onPressed: () {
                            controller.clear();
                          },
                        ),
                      IconButton(
                        icon: Icon(
                          Icons.arrow_forward,
                          color: Colors.blueAccent,
                          size: iconSize,
                        ),
                        onPressed: () {
                          _navigateToDetailsScreen(context, controller.text);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (isLargeScreen) ...[
                const SizedBox(height: 32),
                Text(
                  'Enter guest phone number to search for reservations',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDetailsScreen(BuildContext context, String phoneNumber) {
    if (phoneNumber.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TicketDetailsScreen(searchQuery: phoneNumber),
        ),
      );
    }
  }
}