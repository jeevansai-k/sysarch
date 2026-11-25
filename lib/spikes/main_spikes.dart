// Phase 0 spike launcher (debug/profile only; not imported by lib/main.dart).
//
//   flutter run -t lib/spikes/main_spikes.dart -d linux
//   flutter run -t lib/spikes/main_spikes.dart -d <physical-android-device-id>
//
// Do not run against a local Android emulator (see docs/adr/005).

import 'package:material_ui/material_ui.dart';

import 'blur_spike.dart';
import 'motion_spike.dart';

void main() => runApp(const SpikesApp());

class SpikesApp extends StatelessWidget {
  const SpikesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sysarch spikes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: const _SpikeList(),
    );
  }
}

class _SpikeList extends StatelessWidget {
  const _SpikeList();

  @override
  Widget build(BuildContext context) {
    final entries = <String, WidgetBuilder>{
      'D · Review card swipe': (_) => const _Frame(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: SwipeCardDemo()),
        ),
      ),
      'D · Sheet with detents': (_) => const _Frame(child: DetentSheetDemo()),
      'D · Image drag-to-dismiss': (_) =>
          const _Frame(child: ImageDismissDemo()),
      'A · Glass bars (blur on)': (_) => const BlurSpikePage(blur: true),
      'A · Solid bars (blur off)': (_) => const BlurSpikePage(blur: false),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Sysarch spikes')),
      body: ListView(
        children: [
          for (final e in entries.entries)
            ListTile(
              title: Text(e.key),
              onTap: () => Navigator.of(context).push(
                PageRouteBuilder<void>(
                  pageBuilder: (context, _, _) => e.value(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(),
      body: child,
    );
  }
}
