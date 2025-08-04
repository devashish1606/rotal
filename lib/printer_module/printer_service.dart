import 'package:rotal/data/model/ticket_model.dart';

abstract class PrinterService {
  Future<bool> connect();
  Future<bool> printTicket(TicketModel ticket);
  Future<void> disconnect();
}