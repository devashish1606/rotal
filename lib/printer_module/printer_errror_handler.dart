class PrintErrorHandler {
  static String getFriendlyMessage(dynamic error) {
    if (error.toString().contains('bluetooth')) {
      return 'Printer connection failed. Please check printer is powered on and nearby.';
    }
    if (error.toString().contains('paper')) {
      return 'Printer out of paper. Please reload paper and try again.';
    }
    return 'Printing failed. Please try again or contact staff.';
  }
}