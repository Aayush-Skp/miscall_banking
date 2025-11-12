import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phone_state/phone_state.dart';
import 'package:phone_state_example/app_config_screen.dart';
import 'package:phone_state_example/components/bouncing_line.dart';
import 'package:phone_state_example/components/title_phone_card.dart';
import 'package:phone_state_example/core/shared_config.dart';
import 'package:phone_state_example/util.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WakelockPlus.enable();
  runApp(
    const MaterialApp(
      home: Example(),
    ),
  );
}

class Example extends StatefulWidget {
  const Example({Key? key}) : super(key: key);

  @override
  State<Example> createState() => _ExampleState();
}

class _ExampleState extends State<Example> {
  PhoneState status = PhoneState.nothing();
  bool granted = false;
  String title = '';
  String phoneNumber = '';

  Future<bool> requestPermission() async {
    var status = await Permission.phone.request();

    return switch (status) {
      PermissionStatus.denied ||
      PermissionStatus.restricted ||
      PermissionStatus.limited ||
      PermissionStatus.permanentlyDenied =>
        false,
      PermissionStatus.provisional || PermissionStatus.granted => true,
    };
  }

  @override
  void initState() {
    super.initState();
    print('Intializing');
    setConfig();
    WakelockPlus.enable();
    requestAndroidPermission();
    if (Platform.isIOS) setStream();
  }

  void setConfig() async {
    final savedTitle = await SharedConfig.getTitle();
    final savedPhone = await SharedConfig.getPhone();

    setState(() {
      title = savedTitle;
      phoneNumber = savedPhone;
    });
  }

  void requestAndroidPermission() async {
    bool temp = await requestPermission();
    setState(() {
      granted = temp;
      if (granted) {
        setStream();
      }
    });
  }

  void setStream() {
    PhoneState.stream.listen((event) {
      if (event.status == PhoneStateStatus.CALL_INCOMING) {
        if (event.number != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Incoming Call from ${event.number}'),
            ),
          );
          Encrytion().encrytp(callerId: event.number!, phone: phoneNumber);
        }
      }
      setState(() {
        status = event;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // automaticallyImplyLeading: false,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/ismart_logo_only.png',
              height: kToolbarHeight * 0.6,
              fit: BoxFit.contain,
            ),
            const Text('iSmart - Missed Call Banking'),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Row(
            children: [
              TitlePhoneCard(title: title, phoneNumber: phoneNumber),
            ],
          ),
          const BouncingLine(),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (Platform.isAndroid)
                    MaterialButton(
                      onPressed: !granted
                          ? () async {
                              bool temp = await requestPermission();
                              setState(() {
                                granted = temp;
                                if (granted) {
                                  setStream();
                                }
                              });
                            }
                          : null,
                      child: const Text('Request permission of Phone'),
                    ),
                  const Text(
                    'Status of call',
                    style: TextStyle(fontSize: 24),
                  ),
                  if (status.status == PhoneStateStatus.CALL_INCOMING ||
                      status.status == PhoneStateStatus.CALL_STARTED)
                    Text(
                      'Number: ${status.number}',
                      style: const TextStyle(fontSize: 24),
                    ),
                  Icon(
                    getIcons(),
                    color: getColor(),
                    size: 80,
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.all(16.0),
              padding:
                  const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
              decoration: BoxDecoration(
                color: Colors.orange.shade50.withAlpha(5),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: Colors.orange.shade100, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withAlpha(20),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange.shade200,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Note: The phone screen will remain awake as long as you stay on this page.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.orange.shade200,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 80,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 2,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AppConfigScreen()),
          );
        },
        icon: const Icon(Icons.settings),
        label: const Text('Config'),
      ),

      // Optional: controls exact position
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  IconData getIcons() {
    return switch (status.status) {
      PhoneStateStatus.NOTHING => Icons.clear,
      PhoneStateStatus.CALL_INCOMING => Icons.add_call,
      PhoneStateStatus.CALL_STARTED => Icons.call,
      PhoneStateStatus.CALL_ENDED => Icons.call_end,
      PhoneStateStatus.CALL_OUTGOING => Icons.send,
    };
  }

  Color getColor() {
    return switch (status.status) {
      PhoneStateStatus.NOTHING || PhoneStateStatus.CALL_ENDED => Colors.red,
      PhoneStateStatus.CALL_INCOMING => Colors.green,
      PhoneStateStatus.CALL_STARTED => Colors.orange,
      PhoneStateStatus.CALL_OUTGOING => Colors.purple,
    };
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }
}
