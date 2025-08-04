
import '../entity/ticket.dart';
import '../repositories/ticket_repositories.dart';


class PrintTicket {
  final TicketRepository repository;

  PrintTicket(this.repository);

  Future<void> call(Ticket ticket, bool isDummy) async {
    await repository.printTicket(ticket, isDummy);
  }
}