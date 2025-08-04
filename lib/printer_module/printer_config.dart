import 'package:esc_pos_utils/esc_pos_utils.dart';

class KioskPrinterConfig {
  final String printerName;
  final String macAddress;
  final PaperSize paperSize;

  const KioskPrinterConfig({
    required this.printerName,
    required this.macAddress,
    this.paperSize = PaperSize.mm80,
  });
}