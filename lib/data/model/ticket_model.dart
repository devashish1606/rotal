import '../../domain/entity/ticket.dart';

class TicketModel extends Ticket {
  const TicketModel({
    required String bookingId,
    required String reservationNo,
    required String guestName,
    required String email,
    required String roomName,
    required String imagePath,
    required String description,
    required String currency,
    required String totalBill,
    required String totalPaid,
    required String totalRemaining,
    required String arrDate,
    required String deptDate,
    required String totalAdult,
    required String totalChildren,
    required String statusId,
    required List<Map<String, dynamic>> transactions,
  }) : super(
    bookingId: bookingId,
    reservationNo: reservationNo,
    guestName: guestName,
    email: email,
    roomName: roomName,
    imagePath: imagePath,
    description: description,
    currency: currency,
    totalBill: totalBill,
    totalPaid: totalPaid,
    totalRemaining: totalRemaining,
    arrDate: arrDate,
    deptDate: deptDate,
    totalAdult: totalAdult,
    totalChildren: totalChildren,
    statusId: statusId,
    transactions: transactions,
  );

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      bookingId: json['booking_id']?.toString() ?? '',
      reservationNo: json['reservation_no']?.toString() ?? '',
      guestName: json['guest_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      roomName: json['room_name']?.toString() ?? '',
      imagePath: json['image_path']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      currency: json['currency']?.toString() ?? '',
      totalBill: json['total_bill']?.toString() ?? '0',
      totalPaid: json['total_paid']?.toString() ?? '0',
      totalRemaining: json['total_remaining']?.toString() ?? '0',
      arrDate: json['arr_date']?.toString() ?? '',
      deptDate: json['dept_date']?.toString() ?? '',
      totalAdult: json['total_adult']?.toString() ?? '0',
      totalChildren: json['total_children']?.toString() ?? '0',
      statusId: json['status_id']?.toString() ?? '',
      transactions: List<Map<String, dynamic>>.from(
          json['transactions']?.map((x) => Map<String, dynamic>.from(x)) ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'reservation_no': reservationNo,
      'guest_name': guestName,
      'email': email,
      'room_name': roomName,
      'image_path': imagePath,
      'description': description,
      'currency': currency,
      'total_bill': totalBill,
      'total_paid': totalPaid,
      'total_remaining': totalRemaining,
      'arr_date': arrDate,
      'dept_date': deptDate,
      'total_adult': totalAdult,
      'total_children': totalChildren,
      'status_id': statusId,
      'transactions': transactions,
    };
  }
}