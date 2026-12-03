import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'guide.dart';
import 'guide_detail_screen.dart';
import 'painters.dart';
import 'vf_constants.dart';

void main() => runApp(const CompositionCoachApp());

class CompositionCoachApp extends StatelessWidget {
  const CompositionCoachApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Composition Coach',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF113A1E)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _overlayOn = false;
  double _gridOffset = 0.0;
  int _guideIndex = 0;

  Guide get _guide => kGuides[_guideIndex];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPrefs();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadPrefs();
      FlutterOverlayWindow.isActive().then((active) {
        if (mounted) setState(() => _overlayOn = active ?? false);
      });
    }
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _gridOffset = prefs.getDouble('gridOffset') ?? 0.0;
      final savedId = prefs.getString('guideId') ?? kGuides[0].id;
      _guideIndex = kGuides.indexWhere((g) => g.id == savedId).clamp(0, kGuides.length - 1);
    });
  }

  Future<void> _saveGuide(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('guideId', kGuides[index].id);
  }

  Future<void> _changeGuide(int newIndex) async {
    setState(() => _guideIndex = newIndex);
    await _saveGuide(newIndex);
    if (_overlayOn) await _sendToOverlay();
  }

  Future<void> _toggleOverlay() async {
    if (_overlayOn) {
      await FlutterOverlayWindow.closeOverlay();
      setState(() => _overlayOn = false);
      return;
    }
    final granted = await FlutterOverlayWindow.isPermissionGranted();
    if (!granted) {
      await FlutterOverlayWindow.requestPermission();
      return;
    }
    await FlutterOverlayWindow.showOverlay(
      enableDrag: false,
      flag: OverlayFlag.clickThrough,
      visibility: NotificationVisibility.visibilityPublic,
      positionGravity: PositionGravity.none,
      height: WindowSize.fullCover,
      width: WindowSize.fullCover,
    );
    await Future.delayed(const Duration(milliseconds: 300));
    await _sendToOverlay();
    if (!mounted) return;
    setState(() => _overlayOn = true);
  }

  Future<void> _sendToOverlay() async {
    await FlutterOverlayWindow.shareData({
      'guideId': _guide.id,
      'offset': _gridOffset,
    });
  }

  Future<void> _shiftGrid(double delta) async {
    final newOffset = _gridOffset + delta;
    setState(() => _gridOffset = newOffset);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('gridOffset', newOffset);
    if (_overlayOn) await _sendToOverlay();
  }

  Color get _tierColor {
    if (_guide.tier == 1) return Colors.green;
    if (_guide.tier == 2) return Colors.blue;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Composition Coach')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 24),

            // ── Guide selector ──────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.outlined(
                  onPressed: () => _changeGuide(
                      (_guideIndex - 1 + kGuides.length) % kGuides.length),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Chip(
                        label: Text('Tier ${_guide.tier}',
                            style: TextStyle(
                                color: _tierColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 11)),
                        backgroundColor: _tierColor.withValues(alpha: 0.12),
                        side: BorderSide(color: _tierColor.withValues(alpha: 0.4)),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _guide.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  onPressed: () =>
                      _changeGuide((_guideIndex + 1) % kGuides.length),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // ── Spot one-liner ──────────────────────────────────
            Text(
              _guide.spot,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),

            const SizedBox(height: 4),
            Text(
              '${_guideIndex + 1} / ${kGuides.length}',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.outline),
            ),

            const SizedBox(height: 28),

            // ── Overlay controls ────────────────────────────────
            FilledButton.icon(
              onPressed: _toggleOverlay,
              icon: Icon(_overlayOn ? Icons.grid_off : Icons.grid_on),
              label: Text(_overlayOn ? 'Turn grid OFF' : 'Turn grid ON'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => GuideDetailScreen(guide: _guide)),
              ),
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Learn more + examples'),
            ),

            const Spacer(),

            // ── Grid position calibration ───────────────────────
            Text('Grid position',
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: scheme.outline)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.outlined(
                    onPressed: () => _shiftGrid(-0.05),
                    icon: const Icon(Icons.keyboard_double_arrow_up),
                    tooltip: 'Up 5%'),
                const SizedBox(width: 4),
                IconButton.outlined(
                    onPressed: () => _shiftGrid(-0.01),
                    icon: const Icon(Icons.keyboard_arrow_up),
                    tooltip: 'Up 1%'),
                const SizedBox(width: 12),
                SizedBox(
                  width: 52,
                  child: Text(
                    '${(_gridOffset * 100).toStringAsFixed(0)}%',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.outlined(
                    onPressed: () => _shiftGrid(0.01),
                    icon: const Icon(Icons.keyboard_arrow_down),
                    tooltip: 'Down 1%'),
                const SizedBox(width: 4),
                IconButton.outlined(
                    onPressed: () => _shiftGrid(0.05),
                    icon: const Icon(Icons.keyboard_double_arrow_down),
                    tooltip: 'Down 5%'),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ─── Overlay entrypoint (separate Flutter engine) ───────────────────────────

@pragma('vm:entry-point')
void overlayMain() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Material(type: MaterialType.transparency, child: OverlayRoot()),
  ));
}

class OverlayRoot extends StatefulWidget {
  const OverlayRoot({super.key});
  @override
  State<OverlayRoot> createState() => _OverlayRootState();
}

class _OverlayRootState extends State<OverlayRoot> {
  String _guideId = 'rule_of_thirds';
  double _offset = 0.0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (!mounted) return;
      setState(() {
        _offset = prefs.getDouble('gridOffset') ?? 0.0;
        _guideId = prefs.getString('guideId') ?? 'rule_of_thirds';
      });
    });
    FlutterOverlayWindow.overlayListener.listen((data) {
      if (data is Map && mounted) {
        setState(() {
          final id = data['guideId'];
          if (id is String) _guideId = id;
          final off = data['offset'];
          if (off is num) _offset = off.toDouble();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: getPainter(_guideId, _offset),
      ),
    );
  }
}
