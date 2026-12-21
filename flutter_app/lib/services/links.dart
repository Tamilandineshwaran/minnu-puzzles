import 'package:url_launcher/url_launcher.dart';

/// Minnu Puzzles' privacy policy. Google Play's Families policy wants it reachable
/// inside the app; it opens from the parents area, behind the grown-ups question.
const kPrivacyPolicyUrl = 'https://claude.ai/artifact/Med9zfRpxDgsVbY7HzQqGZ';

/// Opens a web page in the phone's browser. Replaced in tests.
Future<bool> Function(Uri) openLink = (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

Future<bool> openPrivacyPolicy() async {
  try {
    return await openLink(Uri.parse(kPrivacyPolicyUrl));
  } catch (_) {
    return false; // no browser on the phone: nothing to open
  }
}
