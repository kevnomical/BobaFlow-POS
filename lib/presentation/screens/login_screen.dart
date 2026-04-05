import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/boba_colors.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String _pin = '';
  bool _isError = false;
  bool _isChecking = false;

  Future<void> _handleDigit(String digit) async {
    if (_isChecking || _pin.length >= 4) return;
    final next = _pin + digit;
    setState(() {
      _pin = next;
      _isError = false;
    });

    if (next.length == 4) {
      setState(() => _isChecking = true);
      final ok = await ref.read(currentStaffProvider.notifier).loginWithPin(next);
      if (!ok && mounted) {
        setState(() {
          _pin = '';
          _isError = true;
          _isChecking = false;
        });
      }
    }
  }

  void _handleBackspace() {
    if (_isChecking) return;
    setState(() {
      if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      _isError = false;
    });
  }

  void _handleClear() {
    if (_isChecking) return;
    setState(() {
      _pin = '';
      _isError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BobaColors.teaBlack,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Rose Tea Lounge',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: BobaColors.brownSugar,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isError
                      ? 'Invalid PIN — try again'
                      : 'Enter staff PIN',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _isError
                            ? BobaColors.strawberryAlert
                            : BobaColors.onSurfaceMuted,
                      ),
                ),
                const SizedBox(height: 36),
                _PinDots(length: _pin.length, isError: _isError),
                const SizedBox(height: 40),
                _PinPad(
                  onDigit: _handleDigit,
                  onBackspace: _handleBackspace,
                  onClear: _handleClear,
                  disabled: _isChecking,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  final int length;
  final bool isError;

  const _PinDots({required this.length, required this.isError});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final filled = i < length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isError
                ? BobaColors.strawberryAlert
                : filled
                    ? BobaColors.brownSugar
                    : Colors.transparent,
            border: Border.all(
              color: isError
                  ? BobaColors.strawberryAlert
                  : BobaColors.outlineMuted,
              width: 2,
            ),
          ),
        );
      }),
    );
  }
}

class _PinPad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final bool disabled;

  const _PinPad({
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
    required this.disabled,
  });

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'C', '0', '⌫'];
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: keys.map((k) {
        final isAction = k == 'C' || k == '⌫';
        return _PinButton(
          label: k,
          onTap: disabled
              ? null
              : () {
                  if (k == 'C') {
                    onClear();
                  } else if (k == '⌫') {
                    onBackspace();
                  } else {
                    onDigit(k);
                  }
                },
          isAction: isAction,
        );
      }).toList(),
    );
  }
}

class _PinButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isAction;

  const _PinButton({
    required this.label,
    required this.onTap,
    this.isAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BobaColors.teaSurfaceVariant,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        splashColor: BobaColors.brownSugar.withAlpha(60),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 22,
              color: isAction ? BobaColors.onSurfaceMuted : BobaColors.milkFoam,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
