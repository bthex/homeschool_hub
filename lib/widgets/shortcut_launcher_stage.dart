import 'package:flutter/material.dart';

import '../models/func_file.dart';
import '../models/shortcut_info.dart';

class ShortcutLauncherStage extends StatelessWidget {
  final Shortcut shortcut;
  final VoidCallback onBack;

  const ShortcutLauncherStage({
    super.key,
    required this.shortcut,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Dashboard',
          onPressed: onBack,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(shortcut.title),
            if (shortcut.note.isNotEmpty)
              Text(shortcut.note, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              // Hook up url_launcher here to open shortcut.url externally
              openWebUrl(shortcut.url);
            },
            icon: const Icon(Icons.open_in_new),
            label: const Text('External'),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.web_asset, size: 48),
              const SizedBox(height: 12),
              Text(
                'Embedded Viewer Stage: ${shortcut.url}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Mount flutter_inappwebview / webview_flutter here for iOS, Android, and Web, with an External fallback if a site blocks framing.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onBack,
                child: const Text('← Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
