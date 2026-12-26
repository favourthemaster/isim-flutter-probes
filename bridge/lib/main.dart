import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('isim.probe/bridge');

void main() {
  runApp(const BridgeProbeApp());
}

class BridgeProbeApp extends StatelessWidget {
  const BridgeProbeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Native Bridge Probe',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
      home: const BridgeProbePage(),
    );
  }
}

class BridgeProbePage extends StatefulWidget {
  const BridgeProbePage({super.key});

  @override
  State<BridgeProbePage> createState() => _BridgeProbePageState();
}

class _BridgeProbePageState extends State<BridgeProbePage> {
  String _ping = 'pending';
  String _echo = 'pending';
  String _event = 'pending';
  int _calls = 0;

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'nativeEvent') {
        setState(() => _event = '${call.arguments}');
        return 'ack';
      }
      return null;
    });
    _callNative();
  }

  Future<void> _callNative() async {
    final c = ++_calls;
    try {
      final pong = await _channel.invokeMethod<String>('ping', {'n': c});
      final echo = await _channel.invokeMethod<String>('echo', {'text': 'dart-$c'});
      if (!mounted) return;
      setState(() {
        _ping = pong ?? 'null';
        _echo = echo ?? 'null';
      });
      await _channel.invokeMethod<String>('triggerNativeEvent', {'n': c});
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _ping = 'error ${e.code}: ${e.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Native Bridge Probe')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dart <-> Swift MethodChannel'),
            const SizedBox(height: 16),
            Text('ping: $_ping', key: const Key('ping-result')),
            const SizedBox(height: 8),
            Text('echo: $_echo', key: const Key('echo-result')),
            const SizedBox(height: 8),
            Text('event: $_event', key: const Key('event-result')),
            const SizedBox(height: 24),
            ElevatedButton(
              key: const Key('call-native'),
              onPressed: _callNative,
              child: const Text('Call native'),
            ),
          ],
        ),
      ),
    );
  }
}
