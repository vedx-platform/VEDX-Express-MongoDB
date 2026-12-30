import 'package:url_launcher/url_launcher.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';

class UrlLauncherUtils {
  UrlLauncherUtils._();

  /// Launches a URL in the default browser.
  static Future<void> launchBrowser(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.tryParse(url);
    if (uri == null) {
      AppSnackBar.showError("Invalid URL");
      return;
    }

    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!success) {
        AppSnackBar.showError("Could not launch $url");
      }
    } catch (e) {
      AppSnackBar.showError("Error launching website");
    }
  }

  /// Launches the phone dialer.
  static Future<void> launchPhone(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) return;

    final uri = Uri(scheme: 'tel', path: phoneNumber);
    try {
      final success = await launchUrl(uri);
      if (!success) {
        AppSnackBar.showError("Could not launch dialer");
      }
    } catch (e) {
      AppSnackBar.showError("Error launching phone app");
    }
  }

  /// Launches the email client.
  static Future<void> launchEmail(
    String? email, {
    String? subject,
    String? body,
  }) async {
    if (email == null || email.isEmpty) return;

    final query = _encodeQueryParameters({
      'subject': subject ?? '',
      'body': body ?? '',
    });

    final uri = Uri(scheme: 'mailto', path: email, query: query);

    try {
      final success = await launchUrl(uri);
      if (!success) {
        AppSnackBar.showError("Could not launch email client");
      }
    } catch (e) {
      AppSnackBar.showError("Error launching email app");
    }
  }

  /// Launches Google Maps (or default maps) with coordinates.
  static Future<void> launchMaps(double lat, double lng) async {
    final uri = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );
    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!success) {
        AppSnackBar.showError("Could not launch maps");
      }
    } catch (e) {
      AppSnackBar.showError("Error launching maps");
    }
  }

  /// Launches Google Maps (or default maps) with an address string.
  static Future<void> launchMapsAddress(String? address) async {
    if (address == null || address.isEmpty) return;
    final uri = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}",
    );
    try {
      final success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!success) {
        AppSnackBar.showError("Could not launch maps");
      }
    } catch (e) {
      AppSnackBar.showError("Error launching maps");
    }
  }

  static String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
