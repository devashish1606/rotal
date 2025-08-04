
import '../entity/ticket.dart';
import '../repositories/ticket_repositories.dart';

class GetTicketDetails {
  final TicketRepository repository;

  GetTicketDetails(this.repository);

  Future<List<Ticket>> call() async {
    return await repository.getTicketDetails();
  }
}