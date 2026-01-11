import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class TravelShareService {
  static void sharePackage(dynamic p) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID', 
      symbol: 'Rp ', 
      decimalDigits: 0
    );

    String message = '''
 *Penawaran Wisata Menarik!* 

*Destinasi:* ${p.title}
*Lokasi:* ${p.location}
*Harga:* ${currencyFormatter.format(p.price)}
*Durasi:* ${p.days} Hari
*Sisa Kuota:* ${p.quota} Pack

*Deskripsi:*
${p.description}

Tertarik? Yuk, booking sekarang sebelum kehabisan!
    ''';

    Share.share(message, subject: 'Info Paket Wisata: ${p.title}');
  }
}