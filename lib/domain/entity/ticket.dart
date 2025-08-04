class Ticket {
  final String bookingId;
  final String reservationNo;
  final String guestName;
  final String email;
  final String roomName;
  final String imagePath;
  final String description;
  final String currency;
  final String totalBill;
  final String totalPaid;
  final String totalRemaining;
  final String arrDate;
  final String deptDate;
  final String totalAdult;
  final String totalChildren;
  final String statusId;
  final List<Map<String, dynamic>> transactions;

  const Ticket({
    required this.bookingId,
    required this.reservationNo,
    required this.guestName,
    required this.email,
    required this.roomName,
    required this.imagePath,
    required this.description,
    required this.currency,
    required this.totalBill,
    required this.totalPaid,
    required this.totalRemaining,
    required this.arrDate,
    required this.deptDate,
    required this.totalAdult,
    required this.totalChildren,
    required this.statusId,
    required this.transactions,
  });
}