import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';

class LaunchUtils{
  static Future<void> openWhatsApp({String? text, String? phone}) async {
    phone = phone ?? dotenv.env['whatsapp'];
    String url = 'whatsapp://send?phone=$phone';
    if (text != null) url += '&text=${Uri.encodeComponent(text)}';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      // Fallback to web
      String webUrl = 'https://wa.me/$phone';
      if (text != null) webUrl += '?text=${Uri.encodeComponent(text)}';
      await launchUrl(Uri.parse(webUrl));
    }
  }
}