import 'package:flutter/material.dart';
import '../services/pin_storage_service.dart';
import 'pin_entry_screen.dart';

class PinCreationScreen extends StatefulWidget {
  const PinCreationScreen({super.key});

  @override
  State<PinCreationScreen> createState() => _PinCreationScreenState();
}

class _PinCreationScreenState extends State<PinCreationScreen> {
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  void _submitPin() async {
    final pin = _pinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (pin.length < 4 || pin.length > 6) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN must be 4–6 digits')));
      return;
    }
    if (pin != confirmPin) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PINs do not match')));
      return;
    }

    await PinStorageService.savePin(pin);
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const PinEntryScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      // Remove appBar to use full screen or keep if preferred
      appBar: AppBar(title: const Text("Create PIN")),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            'assets/images/background1.png', // Make sure this asset exists
            fit: BoxFit.cover,
          ),

          // The form content with padding on top
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  TextField(
                    controller: _pinController,
                    decoration: const InputDecoration(
                      labelText: "Enter PIN",
                      filled: true,
                      fillColor: Colors.white70, // Semi-transparent white bg
                    ),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _confirmPinController,
                    decoration: const InputDecoration(
                      labelText: "Confirm PIN",
                      filled: true,
                      fillColor: Colors.white70,
                    ),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submitPin,
                    child: Text(
                      "Set PIN",
                      style: t.labelLarge,
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
