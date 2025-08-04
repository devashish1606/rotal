import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/home_provder.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;
    final imageHeight = isLargeScreen ? 300.0 : 200.0;
    final titleFontSize = isLargeScreen ? 36.0 : 28.0;
    final containerPadding = isLargeScreen ? 32.0 : 20.0;
    final buttonPadding = isLargeScreen ? 16.0 : 12.0;
    final buttonFontSize = isLargeScreen ? 16.0 : 14.0;

    return Scaffold(
      body: Consumer<HotelProvider>(
        builder: (context, provider, _) {
          return Stack(
            children: [
              // Main Content
              SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(containerPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: isLargeScreen ? 80 : 60),
                      // Title
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          children: <TextSpan>[
                            const TextSpan(text: 'Welcome to your '),
                            TextSpan(
                              text: 'Hotel..',
                              style: TextStyle(color: Colors.blueAccent),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isLargeScreen ? 30 : 20),

                      // Image Container
                      Container(
                        width: double.infinity,
                        height: imageHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          image: const DecorationImage(
                            image: AssetImage('assets/images/rotel_home_img.jpeg'),
                            fit: BoxFit.cover,
                          ),
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              spreadRadius: 2,
                            )
                          ],
                        ),
                      ),
                      SizedBox(height: isLargeScreen ? 50 : 40),

                      // Language Dropdown
                      _buildLanguageDropdown(context, isLargeScreen),
                      SizedBox(height: isLargeScreen ? 30 : 20),

                      // Reservation Container
                      _buildReservationContainer(
                        context,
                        provider,
                        isLargeScreen,
                        buttonPadding,
                        buttonFontSize,
                      ),
                      SizedBox(height: isLargeScreen ? 30 : 20),

                      // No Reservation Container
                      _buildNoReservationContainer(
                        context,
                        provider,
                        isLargeScreen,
                        buttonPadding,
                        buttonFontSize,
                      ),
                      SizedBox(height: isLargeScreen ? 30 : 20),
                    ],
                  ),
                ),
              ),

              // Loading Overlay
              if (provider.isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              // Error Message
              if (provider.errorMessage != null)
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[400],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            provider.errorMessage!,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () {
                            Provider.of<HotelProvider>(context, listen: false)
                                .clearErrorMessage();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLanguageDropdown(BuildContext context, bool isLargeScreen) {
    final provider = Provider.of<HotelProvider>(context, listen: false);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent[100]!),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isLargeScreen ? 24.0 : 16.0,
          vertical: isLargeScreen ? 8.0 : 0,
        ),
        child: DropdownButton<String>(
          value: provider.selectedLanguage,
          isExpanded: true,
          underline: const SizedBox(),
          icon: Padding(
            padding: EdgeInsets.only(left: isLargeScreen ? 16.0 : 8.0),
            child: Icon(
              Icons.language,
              size: isLargeScreen ? 28 : 24,
              color: Colors.blueAccent,
            ),
          ),
          items: <String>['English', 'Spanish', 'French', 'German', 'Chinese']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isLargeScreen ? 18 : 16,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              provider.setLanguage(newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildReservationContainer(
      BuildContext context,
      HotelProvider provider,
      bool isLargeScreen,
      double buttonPadding,
      double buttonFontSize,
      ) {
    return GestureDetector(
      onTap: () => _handleReservationTap(context, provider, hasReservation: true),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueAccent[100]!),
        ),
        padding: EdgeInsets.all(buttonPadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(
              Icons.check_circle_outline_sharp,
              size: isLargeScreen ? 28 : 24,
              color: Colors.blueAccent[100]!,
            ),
            SizedBox(width: isLargeScreen ? 24 : 16),
            Text(
              'I HAVE A RESERVATION',
              style: TextStyle(
                fontSize: buttonFontSize,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoReservationContainer(
      BuildContext context,
      HotelProvider provider,
      bool isLargeScreen,
      double buttonPadding,
      double buttonFontSize,
      ) {
    return GestureDetector(
      onTap: () => _handleReservationTap(context, provider, hasReservation: false),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueAccent[100]!),
        ),
        padding: EdgeInsets.all(buttonPadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(
              Icons.highlight_remove,
              size: isLargeScreen ? 28 : 24,
              color: Colors.blueAccent[100]!,
            ),
            SizedBox(width: isLargeScreen ? 24 : 16),
            Text(
              'I DO NOT HAVE A RESERVATION',
              style: TextStyle(
                fontSize: buttonFontSize,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleReservationTap(
      BuildContext context,
      HotelProvider provider, {
        required bool hasReservation,
      }) async {
    try {
      provider.hasReservation = hasReservation;
      // final isAuthenticated = await provider.authenticate();
      // if (isAuthenticated) {
      //   provider.navigateToSearchScreen(context);
      // }
      provider.navigateToSearchScreen(context);
    } catch (e) {
      log('Error during authentication: $e');
      // Error will be automatically shown through provider's errorMessage
    }
  }
}