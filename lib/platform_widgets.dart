import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

// Safe platform detection that works on all platforms
bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
bool get _isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

// Platform-specific widget wrapper
Widget platformScaffold({
  required Widget body,
  String? title,
  List<Widget>? actions,
  Widget? floatingActionButton,
}) {
  if (_isIOS) {
    return CupertinoPageScaffold(
      navigationBar: title != null
          ? CupertinoNavigationBar(
              middle: Text(title),
              trailing: actions?.isNotEmpty == true
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: actions!,
                    )
                  : null,
            )
          : null,
      child: SafeArea(
        child: Stack(
          children: [
            body,
            if (floatingActionButton != null)
              Positioned(
                bottom: 16,
                right: 16,
                child: floatingActionButton,
              ),
          ],
        ),
      ),
    );
  } else {
    return Scaffold(
      appBar: title != null
          ? AppBar(
              title: Text(title),
              actions: actions,
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}

// Platform-specific button
Widget platformButton({
  required String text,
  required VoidCallback onPressed,
  bool isPrimary = true,
}) {
  if (_isIOS) {
    return CupertinoButton(
      onPressed: onPressed,
      color: isPrimary ? CupertinoColors.systemBlue : null,
      child: Text(
        text,
        style: TextStyle(
          color: isPrimary ? CupertinoColors.white : CupertinoColors.systemBlue,
        ),
      ),
    );
  } else {
    return isPrimary
        ? ElevatedButton(
            onPressed: onPressed,
            child: Text(text),
          )
        : TextButton(
            onPressed: onPressed,
            child: Text(text),
          );
  }
}

// Platform-specific card
Widget platformCard({
  required Widget child,
  EdgeInsets? margin,
  EdgeInsets? padding,
}) {
  if (_isIOS) {
    return Container(
      margin: margin ?? const EdgeInsets.all(8),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  } else {
    return Card(
      margin: margin ?? const EdgeInsets.all(8),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

// Platform-specific list tile
Widget platformListTile({
  Widget? leading,
  required Widget title,
  Widget? subtitle,
  Widget? trailing,
  VoidCallback? onTap,
}) {
  if (_isIOS) {
    return CupertinoListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    );
  } else {
    return ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    );
  }
}

// Platform-specific switch
Widget platformSwitch({
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  if (_isIOS) {
    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
    );
  } else {
    return Switch(
      value: value,
      onChanged: onChanged,
    );
  }
}

// Platform-specific text field
Widget platformTextField({
  TextEditingController? controller,
  String? labelText,
  String? hintText,
  ValueChanged<String>? onChanged,
  TextInputType? keyboardType,
}) {
  if (_isIOS) {
    return CupertinoTextField(
      controller: controller,
      placeholder: hintText ?? labelText,
      onChanged: onChanged,
      keyboardType: keyboardType,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: CupertinoColors.systemGrey4,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  } else {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        border: const OutlineInputBorder(),
      ),
      onChanged: onChanged,
      keyboardType: keyboardType,
    );
  }
}

// Platform-specific dialog
Future<T?> showPlatformDialog<T>({
  required BuildContext context,
  required String title,
  required String content,
  String? confirmText,
  String? cancelText,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) {
  if (_isIOS) {
    return showCupertinoDialog<T>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          if (cancelText != null)
            CupertinoDialogAction(
              child: Text(cancelText),
              onPressed: () {
                Navigator.pop(context);
                onCancel?.call();
              },
            ),
          if (confirmText != null)
            CupertinoDialogAction(
              child: Text(confirmText),
              onPressed: () {
                Navigator.pop(context);
                onConfirm?.call();
              },
            ),
        ],
      ),
    );
  } else {
    return showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          if (cancelText != null)
            TextButton(
              child: Text(cancelText),
              onPressed: () {
                Navigator.pop(context);
                onCancel?.call();
              },
            ),
          if (confirmText != null)
            TextButton(
              child: Text(confirmText),
              onPressed: () {
                Navigator.pop(context);
                onConfirm?.call();
              },
            ),
        ],
      ),
    );
  }
}
