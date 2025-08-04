// class Ticket {
//   final String bookingNumber;
//   final String guestName;
//   final String mobileNumber;
//   final String roomType;
//   final String arrivalDate;
//   final String departureDate;
//   final String rateType;
//   final String dailyRate;
//   final String numberOfNights;
//   final String accommodationCost;
//   final String totalCost;
//
//   Ticket({
//     required this.bookingNumber,
//     required this.guestName,
//     required this.mobileNumber,
//     required this.roomType,
//     required this.arrivalDate,
//     required this.departureDate,
//     required this.rateType,
//     required this.dailyRate,
//     required this.numberOfNights,
//     required this.accommodationCost,
//     required this.totalCost,
//   });
//
//   factory Ticket.fromJson(Map<String, dynamic> json) {
//     return Ticket(
//       bookingNumber: json['bookingNumber']?.toString() ?? '',
//       guestName: json['guestName']?.toString() ?? '',
//       mobileNumber: json['guest_phone_number']?.toString() ?? '',
//       roomType: json['roomType']?.toString() ?? '',
//       arrivalDate: json['arrivalDate']?.toString() ?? '',
//       departureDate: json['departureDate']?.toString() ?? '',
//       rateType: json['rateType']?.toString() ?? '',
//       dailyRate: json['dailyRate']?.toString() ?? '',
//       numberOfNights: json['numberOfNights']?.toString() ?? '',
//       accommodationCost: json['accommodationCost']?.toString() ?? '',
//       totalCost: json['totalCost']?.toString() ?? '',
//     );
//   }
// }