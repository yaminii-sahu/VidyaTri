import 'dart:async';

import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import '../services/api_service.dart';
import '../services/app_data.dart';
import '../services/app_strings.dart';

class ConnectivityBanner extends StatefulWidget {
  final Widget child;

  const ConnectivityBanner({
    super.key,
    required this.child,
  });

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  StreamSubscription<InternetStatus>? _subscription;

  bool _isOnline = true;
  bool _showBackOnline = false;

  @override
  void initState() {
    super.initState();

    _checkInitialConnection();

    _subscription =
        InternetConnection().onStatusChange.listen((status) {
      final online = status == InternetStatus.connected;

      if (!online) {
        AppData.syncStatusNotifier.value = SyncStatus.offline;
        setState(() {
          _isOnline = false;
          _showBackOnline = false;
        });
      } else {
        // Re-probe active backend host whenever network reconnects
        ApiService.probeAndDiscoverBackend().then((_) {
          AppData.syncPendingOperations();
        });
        setState(() {
          _isOnline = true;
          _showBackOnline = true;
        });

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() {
              _showBackOnline = false;
            });
          }
        });
      }
    });
  }

  Future<void> _checkInitialConnection() async {
    final online = await InternetConnection().hasInternetAccess;

    if (mounted) {
      setState(() {
        _isOnline = online;
      });
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return Stack(
    children: [
      widget.child,

      if (!_isOnline || _showBackOnline)
        Positioned(
          left: 0,
          right: 0,
          bottom: 80,
          child: Container(
            height: 18,
            color: _isOnline
                ? Colors.green.shade300
                : Colors.red.shade300,
            alignment: Alignment.center,
              child: Text(
                _isOnline
                    ? AppStrings.t('back_online', AppData.student.medium)
                    : AppStrings.t('offline_banner', AppData.student.medium),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
          ),
        ),
    ],
  );
}
}