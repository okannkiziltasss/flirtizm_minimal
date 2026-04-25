import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class InternetGate extends StatefulWidget {
  final Widget child;

  const InternetGate({super.key, required this.child});

  @override
  State<InternetGate> createState() => _InternetGateState();
}

class _InternetGateState extends State<InternetGate> {
  bool _hasConnection = true;
  late StreamSubscription _sub;

  @override
  void initState() {
    super.initState();
    _checkNow();

    _sub = Connectivity()
        .onConnectivityChanged
        .listen((result) {
      final connected = result != ConnectivityResult.none;
      if (mounted) {
        setState(() => _hasConnection = connected);
      }
    });
  }

  Future<void> _checkNow() async {
    final result = await Connectivity().checkConnectivity();
    setState(() {
      _hasConnection = result != ConnectivityResult.none;
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasConnection) {
      return widget.child;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF05000A),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.wifi_off, color: Colors.white, size: 70),
            SizedBox(height: 20),
            Text(
              "İnternet bağlantısı gerekli",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 10),
            Text(
              "Lütfen internete bağlanın",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
