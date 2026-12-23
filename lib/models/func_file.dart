import 'package:url_launcher/url_launcher.dart';

Future<void> openWebUrl(String url, {bool newTab = true}) async {
  final Uri uri = Uri.parse(url);

  if (!await launchUrl(
    uri,
    webOnlyWindowName: newTab ? '_blank' : '_self', // open '_blank' new tab
  )) {
    throw Exception('Could not launch $uri');
  }
}
