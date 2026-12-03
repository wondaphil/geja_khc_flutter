import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const brandCyan = Color(0xFF00ADEF);

  Future<void> _launchEmail(BuildContext context) async {
		final Uri emailUri = Uri(
			scheme: 'mailto',
			path: 'wondaphil@gmail.com',
			query: Uri.encodeFull('subject=Geja KHC App Feedback'),
		);

		try {
			await launchUrl(
				emailUri,
				mode: LaunchMode.externalApplication,
			);
		} catch (_) {
			ScaffoldMessenger.of(context).showSnackBar(
				const SnackBar(
					content: Text('የኢሜይል መተግበሪያ መክፈት አልተቻለም'),
				),
			);
		}
	}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ስለ መተግበሪያው')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            const Image(
              image: AssetImage('assets/images/logo.png'),
              height: 96,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              'የአባላት መረጃ አስተዳደር',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Geja Kale Hiwot Church',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: brandCyan),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Members Management System',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const Divider(height: 40),
            const Text(
              'Developed by',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),

            InkWell(
              onTap: () => _launchEmail(context),
              child: const Text(
                'wondaphil@gmail.com',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.teal,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),

            const SizedBox(height: 24),
            Card(
							margin: const EdgeInsets.symmetric(horizontal: 8),
							child: ListTile(
								leading: const Icon(Icons.info_outline),
								title: const Text('Version'),
								subtitle: Column(
									crossAxisAlignment: CrossAxisAlignment.start,
									children: [
										FutureBuilder<PackageInfo>(
											future: PackageInfo.fromPlatform(),
											builder: (context, snapshot) {
												return Text(
													snapshot.hasData
															? 'Version ${snapshot.data!.version}'
															: '',
												);
											},
										),
										const Text('© 2026 Geja KHC'),
									],
								),
							),
						),
          ],
        ),
      ),
    );
  }
}