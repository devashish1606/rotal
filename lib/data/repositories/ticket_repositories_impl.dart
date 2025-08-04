import '../../data/model/ticket_model.dart';
import '../../domain/entity/ticket.dart';
import '../../domain/repositories/ticket_repositories.dart';
import '../sources/local_ticket_source.dart';

class TicketRepositoryImpl implements TicketRepository {
  final LocalTicketSource localTicketSource;

  TicketRepositoryImpl(this.localTicketSource);

  @override
  Future<List<Ticket>> getTicketDetails() async {
    // Implement your local ticket fetching logic if needed
    return [];
  }

  @override
  Future<void> printTicket(Ticket ticket, bool isDummy) async {
    await localTicketSource.printTicket(ticket, isDummy);
  }
}