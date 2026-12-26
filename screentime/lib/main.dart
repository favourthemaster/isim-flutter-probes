import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('isim.probe/screentime');

void main() {
  runApp(const ScreenTimeProbeApp());
}

class ScreenTimeProbeApp extends StatelessWidget {
  const ScreenTimeProbeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Screen Time Probe',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: const ScreenTimeProbePage(),
    );
  }
}

class ScreenTimeProbePage extends StatefulWidget {
  const ScreenTimeProbePage({super.key});

  @override
  State<ScreenTimeProbePage> createState() => _ScreenTimeProbePageState();
}

class _ScreenTimeProbePageState extends State<ScreenTimeProbePage> {
  String _auth = 'pending';
  String _shield = 'pending';
  String _activity = 'pending';
  String _message = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _applyStatus(Map<Object?, Object?> status) {
    setState(() {
      _auth = '${status['authorization']}';
      _shield = '${status['shieldCount']}';
      _activity = '${status['activity']}';
    });
  }

  Future<void> _refresh() async {
    final status = await _channel.invokeMapMethod<String, Object?>('status');
    if (status != null && mounted) _applyStatus(status);
  }

  Future<void> _requestAuthorization() async {
    setState(() => _message = 'requesting authorization...');
    try {
      final status = await _channel.invokeMapMethod<String, Object?>('requestAuthorization');
      if (!mounted) return;
      if (status != null) _applyStatus(status);
      setState(() => _message = 'authorization request finished');
    } on PlatformException catch (e) {
      setState(() => _message = 'authorization error: ${e.code} ${e.message}');
    }
  }

  Future<void> _applyShieldAndMonitoring() async {
    setState(() => _message = 'applying shield and monitoring...');
    try {
      final status = await _channel.invokeMapMethod<String, Object?>('apply');
      if (!mounted) return;
      if (status != null) _applyStatus(status);
      setState(() => _message = 'shield and monitoring applied');
    } on PlatformException catch (e) {
      setState(() => _message = 'apply error: ${e.code} ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screen Time Probe')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('auth: $_auth'),
            const SizedBox(height: 6),
            Text('shield: $_shield'),
            const SizedBox(height: 6),
            Text('activity: $_activity'),
            const SizedBox(height: 6),
            Text('message: $_message'),
            const SizedBox(height: 20),
            ElevatedButton(
              key: const Key('request-auth'),
              onPressed: _requestAuthorization,
              child: const Text('Request authorization'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              key: const Key('apply-shield'),
              onPressed: _applyShieldAndMonitoring,
              child: const Text('Apply shield + monitor'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              key: const Key('refresh-status'),
              onPressed: _refresh,
              child: const Text('Refresh status'),
            ),
          ],
        ),
      ),
    );
  }
}
