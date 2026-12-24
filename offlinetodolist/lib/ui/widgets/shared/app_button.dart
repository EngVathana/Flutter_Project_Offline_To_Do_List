import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.isDestructive = false,
    this.isPrimary = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool isDestructive;
  final bool isPrimary;
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: enabled ? onPressed : null,
    style: OutlinedButton.styleFrom(
      foregroundColor: isDestructive
          ? Colors.red[900]!
          : isPrimary
          ? Colors.white
          : Colors.black,
      backgroundColor: isDestructive
          ? Colors.red[100]!
          : isPrimary
          ? Colors.blue[700]!
          : Colors.white,
      disabledBackgroundColor: Colors.blueGrey[100]!,
      disabledForegroundColor: Colors.blueGrey,
      side: BorderSide(
        color: isDestructive
            ? Colors.red[100]!
            : isPrimary
            ? Colors.blue[700]!
            : Colors.grey[300]!,
      ),
      textStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    child: Text(label),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Colors.grey[300]!),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey[200]!,
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}
