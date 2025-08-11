import 'package:flutter/material.dart';
import '../services/pin_storage_service.dart';
import 'home_screen.dart';
import 'pin_creation_screen.dart';

class PinEntryScreen extends StatefulWidget {
  const PinEntryScreen({super.key});

  @override
  State<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends State<PinEntryScreen> {
  final _pinController = TextEditingController();

  /// Validate the entered PIN
  void _validatePin() async {
    final inputPin = _pinController.text.trim();

    if (await PinStorageService.validatePin(inputPin)) {
      // ✅ Go straight to home if PIN matches
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid PIN")),
      );
      _pinController.clear();
    }
  }

  /// Forgot PIN - reset logic
  void _forgotPin() async {
    final confirmReset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forgot PIN?'),
        content: const Text(
          'Resetting your PIN will allow you to create a new one. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmReset == true) {
      await PinStorageService.clearPin();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PinCreationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ==== Background image ====
          Image.asset(
            'assets/images/background.png', // ensure asset is in pubspec
            fit: BoxFit.cover,
          ),

          // ==== Foreground content ====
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
                      labelText: "PIN",
                      filled: true,
                      fillColor: Colors.white70,
                    ),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _validatePin,
                    child: Text("Unlock", style: t.labelLarge),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _forgotPin,
                    child: const Text(
                      "Forgot PIN?",
                      style: TextStyle(color: Colors.red),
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
