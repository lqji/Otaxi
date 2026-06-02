import 'package:flutter/cupertino.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';

const String _privacyPolicyMarkdown = '''
# Privacy Policy

Welcome to **Otaxi**. We are committed to protecting your personal information and your right to privacy.

## 1. Information We Collect
We collect personal information that you voluntarily provide to us when you register on the App, express an interest in obtaining information about us or our products and Services, when you participate in activities on the App, or otherwise when you contact us.

*   **Personal Information Provided by You:** We collect names; phone numbers; email addresses; and other similar information.
*   **Location Data:** We request access or permission to track location-based information from your mobile device, either continuously or while you are using our mobile application, to provide location-based services (like driver tracking and delivery mapping).

## 2. How We Use Your Information
We use personal information collected via our App for a variety of business purposes described below:
*   To facilitate account creation and logon process.
*   To manage user accounts.
*   To fulfill and manage your delivery tasks.

## 3. Will Your Information Be Shared?
We only share information with your consent, to comply with laws, to provide you with services, to protect your rights, or to fulfill business obligations.

## 4. Security
We aim to protect your personal information through a system of organizational and technical security measures. However, no electronic transmission over the internet or information storage technology can be guaranteed to be 100% secure.

## 5. Contact Us
If you have questions or comments about this notice, you may email us at support@otaxi.com.
''';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Privacy Policy'),
        previousPageTitle: 'Back',
      ),
      child: SafeArea(
        child: Markdown(
          data: _privacyPolicyMarkdown,
          styleSheet: MarkdownStyleSheet(
            h1: const TextStyle(color: CupertinoColors.black, fontSize: 28, fontWeight: FontWeight.bold),
            h2: const TextStyle(color: CupertinoColors.systemBlue, fontSize: 20, fontWeight: FontWeight.w600),
            p: const TextStyle(color: CupertinoColors.darkBackgroundGray, fontSize: 16, height: 1.5),
            listBullet: const TextStyle(color: CupertinoColors.systemBlue),
          ),
        ),
      ),
    );
  }
}
