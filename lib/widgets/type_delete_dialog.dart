import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Second (typing) confirmation for destructive "delete all data" actions.
/// The final button stays disabled until the user types DELETE exactly.
class TypeDeleteDialog extends StatefulWidget {
  const TypeDeleteDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => const TypeDeleteDialog(),
        ) ??
        false;
  }

  @override
  State<TypeDeleteDialog> createState() => _TypeDeleteDialogState();
}

class _TypeDeleteDialogState extends State<TypeDeleteDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  bool get _matches => _controller.text == 'DELETE';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Ketik DELETE untuk melanjutkan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ini adalah langkah terakhir. Ketik "DELETE" pada kolom di bawah '
            'ini untuk mengaktifkan tombol hapus permanen.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Ketik DELETE',
              hintText: 'DELETE',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _matches ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Hapus permanen'),
        ),
      ],
    );
  }
}
