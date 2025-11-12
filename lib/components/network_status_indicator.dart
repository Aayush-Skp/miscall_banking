import 'package:flutter/material.dart';
import 'package:phone_state_example/core/network_service.dart';

class NetworkStatusIndicator extends StatefulWidget {
  const NetworkStatusIndicator({Key? key}) : super(key: key);

  @override
  State<NetworkStatusIndicator> createState() => _NetworkStatusIndicatorState();
}

class _NetworkStatusIndicatorState extends State<NetworkStatusIndicator> {
  final NetworkService _networkService = NetworkService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _networkService.connectionStream,
      builder: (context, snapshot) {
        final isOnline = snapshot.data ?? true;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isOnline ? Colors.white : Colors.grey,
            shape: BoxShape.circle,
            boxShadow: [
              if (isOnline)
                BoxShadow(
                  color: Colors.blue.withOpacity(0.4),
                  spreadRadius: 2,
                  blurRadius: 6,
                ),
            ],
          ),
          child: Icon(
            isOnline ? Icons.wifi : Icons.wifi_off,
            color: isOnline ? Colors.blueAccent : Colors.black45,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _networkService.dispose();
    super.dispose();
  }
}
