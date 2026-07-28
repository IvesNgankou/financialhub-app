import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode
        .addListener(() => setState(() => _focused = _focusNode.hasFocus));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isMultiline = widget.maxLines > 1 && !widget.obscureText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 180),
          style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _focused ? scheme.primary : scheme.onSurfaceVariant),
          child: Text(widget.label),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          validator: widget.validator,
          obscureText: widget.obscureText,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          onChanged: widget.onChanged,
          inputFormatters: widget.inputFormatters,
          textInputAction: isMultiline
              ? TextInputAction.newline
              : (widget.onSubmitted != null
                  ? TextInputAction.done
                  : TextInputAction.next),
          onFieldSubmitted: isMultiline
              ? null
              : (widget.onSubmitted ??
                  (_) => FocusScope.of(context).nextFocus()),
          style: const TextStyle(fontSize: 14.5),
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.prefixIcon != null
                ? AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Icon(widget.prefixIcon,
                        key: ValueKey(_focused),
                        color: _focused ? scheme.primary : scheme.outline,
                        size: 20),
                  )
                : null,
            suffixIcon: widget.suffixIcon,
          ),
        ),
      ],
    );
  }
}
