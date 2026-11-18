import 'package:flutter/material.dart';
import '../services/biometric_auth_service.dart';

/// First screen of the app: asks for the fingerprint before showing the journal.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final BiometricAuthService _authService = BiometricAuthService();
  bool _isChecking = false;
  String _message = 'Your journal is locked.';

  @override
  void initState() {
    super.initState();
    _unlock();
  }

  /// Opens the journal, replacing this screen so Back does not return here.
  void _openJournal() {
    Navigator.pushReplacementNamed(context, '/home');
  }

  /// Checks the hardware, asks for the fingerprint and opens the journal.
  Future<void> _unlock() async {
    setState(() {
      _isChecking = true;
      _message = 'Waiting for your fingerprint...';
    });
    try {
      final bool supported = await _authService.canAuthenticate();
      if (!mounted) return;
      if (!supported) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This device has no biometrics or screen lock. The journal is not protected.')),
        );
        _openJournal();
        return;
      }

      final bool authorized = await _authService.authenticateUser();
      if (!mounted) return;
      if (authorized) {
        _openJournal();
      } else {
        setState(() {
          _isChecking = false;
          _message = 'Authentication cancelled. Tap Unlock to try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _message = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Spot Journal')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fingerprint, size: 96, color: Colors.deepOrange),
              const SizedBox(height: 24),
              Text(_message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              _isChecking
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: _unlock,
                      icon: const Icon(Icons.lock_open),
                      label: const Text('Unlock'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
