import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final hasPerm = await NotificationService.instance.hasPermission();
    setState(() {
      _hasPermission = hasPerm;
    });
  }

  Future<void> _requestPermission() async {
    final granted = await NotificationService.instance.requestPermission();
    setState(() {
      _hasPermission = granted;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // User pressed back on Notifications screen -> Navigate to Home first
        GoRouter.of(context).go('/');
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.notifications_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('No new notifications', style: TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 32),
              if (!_hasPermission) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Enable notifications to receive alerts for Kameti installments and important updates.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _requestPermission,
                  child: const Text('Enable Notifications'),
                )
              ] else ...[
                const Text('Notifications are enabled ✅', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
