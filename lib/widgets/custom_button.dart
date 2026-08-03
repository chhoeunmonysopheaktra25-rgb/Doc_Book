import 'package:flutter/material.dart';

enum CustomButtonType { primary, secondary, outline }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final CustomButtonType type;
  final double? width;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.type = CustomButtonType.primary,
    this.width = double.infinity,
    this.height = 52.0,
    this.borderRadius = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isInteractive = onPressed != null && !isLoading;

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isInteractive ? onPressed : null,
        style: _getButtonStyle(theme),
        child: isLoading
            ? _buildLoader(theme)
            : _buildContent(theme),
      ),
    );
  }

  // Determine button styles based on button type
  ButtonStyle _getButtonStyle(ThemeData theme) {
    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (type) {
      case CustomButtonType.primary:
        backgroundColor = theme.primaryColor;
        foregroundColor = Colors.white;
        break;

      case CustomButtonType.secondary:
        backgroundColor = theme.primaryColor.withOpacity(0.12);
        foregroundColor = theme.primaryColor;
        break;

      case CustomButtonType.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = theme.primaryColor;
        borderSide = BorderSide(color: theme.primaryColor, width: 1.5);
        break;
    }

    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      disabledBackgroundColor: Colors.grey.shade300,
      disabledForegroundColor: Colors.grey.shade600,
      elevation: (type == CustomButtonType.primary) ? 2 : 0,
      shadowColor: theme.primaryColor.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: type == CustomButtonType.outline ? borderSide : BorderSide.none,
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    if (icon == null) {
      return Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLoader(ThemeData theme) {
    final loaderColor = (type == CustomButtonType.primary)
        ? Colors.white
        : theme.primaryColor;

    return SizedBox(
      height: 22,
      width: 22,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(loaderColor),
      ),
    );
  }
}