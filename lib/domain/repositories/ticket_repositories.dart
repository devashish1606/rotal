import '../entity/ticket.dart';

abstract class TicketRepository {
  Future<List<Ticket>> getTicketDetails();
  Future<void> printTicket(Ticket ticket, bool isDummy);
}