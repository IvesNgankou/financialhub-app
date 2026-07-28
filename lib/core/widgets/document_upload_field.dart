import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class DocumentUploadField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final ValueChanged<XFile?>? onChanged;

  const DocumentUploadField({
    super.key,
    required this.label,
    required this.hint,
    this.icon = Icons.upload_file_rounded,
    this.onChanged,
  });

  @override
  State<DocumentUploadField> createState() => DocumentUploadFieldState();
}

class DocumentUploadFieldState extends State<DocumentUploadField> {
  XFile? _file;
  Uint8List? _bytes;
  bool _loading = false;

  bool get hasFile => _file != null;

  Future<void> _pick() async {
    setState(() => _loading = true);
    try {
      final picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _file = picked;
          _bytes = bytes;
        });
        widget.onChanged?.call(picked);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _remove() {
    setState(() {
      _file = null;
      _bytes = null;
    });
    widget.onChanged?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: _loading ? null : _pick,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 118,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withOpacity(0.3),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_bytes == null)
                  CustomPaint(
                      painter:
                          _DashedBorderPainter(color: scheme.outlineVariant)),
                if (_bytes != null)
                  Image.memory(_bytes!, fit: BoxFit.cover)
                else
                  Center(
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2))
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(widget.icon,
                                  color: scheme.outline, size: 24),
                              const SizedBox(height: 8),
                              Text('Cliquer pour importer',
                                  style: TextStyle(
                                      color: scheme.outline,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(widget.hint,
                                  style: TextStyle(
                                      color: scheme.outline, fontSize: 10.5),
                                  textAlign: TextAlign.center),
                            ],
                          ),
                  ),
                if (_bytes != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: InkWell(
                      onTap: _remove,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                            color: Colors.black54, shape: BoxShape.circle),
                        child: const Icon(Icons.close_rounded,
                            size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                if (_bytes != null)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      color: Colors.black45,
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: Colors.greenAccent, size: 13),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(_file?.name ?? 'Document',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10.5),
                                overflow: TextOverflow.ellipsis),
                          ),
                          const Text('Changer',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  const _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(14));
    final path = Path()..addRRect(rrect);
    final dashPath = Path();
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        const dashLen = 6.0;
        dashPath.addPath(
            metric.extractPath(distance, distance + dashLen), Offset.zero);
        distance += dashLen + 4.0;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
