import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:e_penting/app/utils/consts/app_colors.dart';

class BaseFormField extends StatelessWidget {
  const new({
    super.key,
    this.hint,
    this.controller,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.expands = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.helperText,
    this.helperTextColor,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.isDate = false,
    this.hintColor,
    this.initialValue,
    this.inputFormatters,
  });

  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool expands;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final String? helperText;
  final Color? helperTextColor;
  final void Function(String?)? onChanged;
  final String? initialValue;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final bool isDate;
  final Color? hintColor;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: key,
      controller: controller,
      focusNode: focusNode,
      maxLines: maxLines,
      maxLength: maxLength,
      cursorColor: AppColors.blueColor,
      style: TextStyle(
        fontSize: 14,
        color: readOnly ? Colors.grey.shade600 : null,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 14,
          color: hintColor ?? Colors.grey.shade600,
          fontWeight: .w500,
        ),
        helperText: helperText,
        helperMaxLines: 2,
        errorMaxLines: 3,
        helperStyle: TextStyle(fontSize: 12, color: helperTextColor),
        errorStyle: TextStyle(fontSize: 12, color: Colors.red.shade600),
        counterText: '',
        isDense: true,
        contentPadding: const .all(10),
        prefixIcon: prefixIcon == null
            ? null
            : Padding(
                padding: const .only(left: 10, right: 2),
                child: prefixIcon,
              ),
        prefixIconConstraints: const BoxConstraints(
          minHeight: 38,
          minWidth: 30,
        ),
        suffixIcon: suffixIcon == null
            ? null
            : Padding(
                padding: const .only(left: 2, right: 10),
                child: suffixIcon,
              ),
        suffixIconConstraints: const BoxConstraints(
          minHeight: 38,
          minWidth: 30,
        ),
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.greyFormField),
          borderRadius: .all(.circular(8)),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.greyFormField),
          borderRadius: .all(.circular(8)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.blueColor),
          borderRadius: .all(.circular(8)),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red.shade600),
          borderRadius: const .all(.circular(8)),
        ),
        filled: false,
      ),
      expands: expands,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      onChanged: onChanged,
      onTap: onTap,
      readOnly: readOnly ? readOnly : isDate,
      initialValue: initialValue,
      inputFormatters: inputFormatters,
    );
  }
}

class BaseFormGroupField extends StatefulWidget {
  const new({
    super.key,
    required this.label,
    this.mandatory = false,
    this.hint,
    this.controller,
    this.focusNode,
    this.prefixIcon,
    this.suffixIcon,
    this.expands = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.minLength,
    this.validator,
    this.helperText,
    this.helperTextColor,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.isDate = false,
    this.initialValue,
    this.inputFormatters,
  });

  final String label;
  final bool mandatory;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool expands;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? maxLength;
  final int? minLength;
  final String? Function(String?)? validator;
  final String? helperText;
  final Color? helperTextColor;
  final void Function(String?)? onChanged;
  final String? initialValue;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final bool isDate;
  final void Function()? onTap;

  @override
  State<BaseFormGroupField> createState() => _BaseFormGroupFieldState();
}

class _BaseFormGroupFieldState extends State<BaseFormGroupField> {
  bool _touched = false;
  String? _error;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChanged);
    widget.controller?.addListener(_onControllerChanged);
    _syncError();
  }

  @override
  void didUpdateWidget(covariant BaseFormGroupField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }

    // "Balita Baru" toggles the validator between null and active. Re-sync so
    // the border does not keep an error from the previous mode.
    if ((oldWidget.validator == null) != (widget.validator == null)) {
      _syncError();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    widget.controller?.removeListener(_onControllerChanged);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  void _syncError() {
    final text = widget.controller?.text ?? widget.initialValue ?? '';
    final nextError = text.isEmpty ? null : widget.validator?.call(text);
    final nextTouched = text.isEmpty ? false : _touched;

    if (mounted && (nextError != _error || nextTouched != _touched)) {
      setState(() {
        _error = nextError;
        _touched = nextTouched;
      });
    }
  }

  void _onControllerChanged() => _syncError();

  void _handleChanged(String? value) {
    if (widget.controller == null) {
      setState(() {
        _touched = true;
        _error = widget.validator?.call(value);
      });
    }
    widget.onChanged?.call(value);
  }

  bool get _showFeedback =>
      !widget.readOnly &&
      (_touched || (widget.controller?.text.isNotEmpty ?? false));

  String? _helperTextFor(String text) {
    if (text.isEmpty) return 'Minimal ${widget.minLength} digit';
    if (text.length < widget.minLength!) {
      return 'Kurang ${widget.minLength! - text.length} digit lagi';
    }
    if (widget.maxLength != null && text.length > widget.maxLength!) {
      return 'Maksimal ${widget.maxLength} digit';
    }
    return 'Sudah memenuhi ${widget.maxLength ?? widget.minLength} digit';
  }

  String? get _helperText {
    if (widget.minLength == null) return widget.helperText;
    return _helperTextFor(widget.controller?.text ?? '');
  }

  // While the user is correcting a field, show the countdown as the error text
  // so a stale error from a failed submit does not linger.
  String? _liveErrorMessage(String? value, String? message) {
    if (message == null || widget.minLength == null) return message;

    final touched = _touched || (value?.isNotEmpty ?? false);
    if (!touched) return message;

    final text = value ?? '';
    if (text.length < widget.minLength!) return _helperTextFor(text);
    return message;
  }

  Color? get _helperColor {
    if (widget.minLength == null) return widget.helperTextColor;
    return _error == null ? AppColors.normalColor : AppColors.orangeColor;
  }

  Widget? get _suffixIcon {
    if (widget.suffixIcon != null) return widget.suffixIcon;
    if (!_showFeedback) return null;

    return _error == null
        ? const Icon(Icons.check_circle, color: AppColors.normalColor, size: 18)
        : const Icon(Icons.info_outline, color: AppColors.orangeColor, size: 18);
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: const .all(.circular(8)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final readOnly = widget.readOnly;
    final baseColor = readOnly ? Colors.grey.shade400 : AppColors.greyFormField;
    final valid = _showFeedback && _error == null;
    final invalid = _showFeedback && _error != null;
    final enabledColor = valid
        ? AppColors.normalColor
        : invalid
        ? AppColors.orangeColor
        : baseColor;
    final focusedColor = invalid
        ? AppColors.orangeColor
        : readOnly
        ? baseColor
        : AppColors.blueColor;

    return Column(
      mainAxisAlignment: .center,
      children: [
        Align(
          alignment: .centerLeft,
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text: widget.label,
                  style: const TextStyle(fontSize: 12, fontWeight: .w500),
                ),
                if (widget.mandatory)
                  TextSpan(
                    text: '*',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: .w500,
                      color: Colors.red.shade700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          key: widget.key ?? ValueKey(widget.label),
          controller: widget.controller,
          focusNode: _focusNode,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          cursorColor: AppColors.blueColor,
          style: TextStyle(
            fontSize: 14,
            color: readOnly ? Colors.grey.shade600 : null,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              fontSize: 14,
              color: readOnly ? Colors.grey.shade500 : Colors.grey.shade600,
              fontWeight: .w500,
            ),
            helperText: _helperText,
            helperMaxLines: 2,
            errorMaxLines: 3,
            counterText: '',
            helperStyle: TextStyle(fontSize: 12, color: _helperColor),
            errorStyle: const TextStyle(
              fontSize: 12,
              color: AppColors.orangeColor,
            ),
            prefixIcon: widget.prefixIcon == null
                ? null
                : Padding(
                    padding: const .only(left: 10, right: 2),
                    child: widget.prefixIcon,
                  ),
            prefixIconConstraints: const BoxConstraints(
              minHeight: 38,
              minWidth: 30,
            ),
            suffixIcon: _suffixIcon == null
                ? null
                : Padding(
                    padding: const .only(left: 2, right: 10),
                    child: _suffixIcon,
                  ),
            suffixIconConstraints: const BoxConstraints(
              minHeight: 38,
              minWidth: 30,
            ),
            isDense: true,
            contentPadding: const .all(10),
            border: _border(baseColor),
            enabledBorder: _border(enabledColor),
            focusedBorder: _border(focusedColor),
            errorBorder: _border(enabledColor),
            focusedErrorBorder: _border(focusedColor),
            filled: true,
            fillColor: readOnly ? Colors.grey.shade200 : Colors.white,
          ),
          expands: widget.expands,
          obscureText: widget.obscureText,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: (value) {
            final message = widget.validator?.call(value);
            if (message != _error) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _error = message);
              });
            }
            return _liveErrorMessage(value, message);
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _handleChanged,
          onTap: widget.onTap,
          readOnly: readOnly || widget.isDate,
          initialValue: widget.initialValue,
          inputFormatters: widget.inputFormatters,
        ),
      ],
    );
  }
}
