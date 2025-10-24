import "package:flutter/material.dart";

class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.displayValue,
    required this.onNumber,
    required this.onPreset,
    required this.onBust,
    required this.onUndo,
    required this.onSubmit,
    required this.onClear,
  });

  final String displayValue;
  final void Function(int number) onNumber;
  final void Function(int preset) onPreset;
  final VoidCallback onBust;
  final VoidCallback onUndo;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          displayValue.isEmpty ? '0' : displayValue,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final preset in [26, 45, 60, 100, 140, 180])
              _KeyButton(label: preset.toString(), onTap: () => onPreset(preset)),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            for (final number in [7, 8, 9, 4, 5, 6, 1, 2, 3])
              _KeyButton(label: number.toString(), onTap: () => onNumber(number)),
            _KeyButton(label: 'C', onTap: onClear, color: Colors.grey.shade300, textColor: Colors.black87),
            _KeyButton(label: '0', onTap: () => onNumber(0)),
            _KeyButton(
              label: 'OK',
              onTap: onSubmit,
              color: Theme.of(context).colorScheme.primary,
              textColor: Theme.of(context).colorScheme.onPrimary,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: onBust,
              icon: const Icon(Icons.block),
              label: const Text('BUST'),
            ),
            OutlinedButton.icon(
              onPressed: onUndo,
              icon: const Icon(Icons.undo),
              label: const Text('UNDO'),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.onTap,
    this.color,
    this.textColor,
  });

  final String label;
  final VoidCallback onTap;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? Theme.of(context).colorScheme.surfaceVariant;
    final labelColor = textColor ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Material(
      color: buttonColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: labelColor),
            ),
          ),
        ),
      ),
    );
  }
}