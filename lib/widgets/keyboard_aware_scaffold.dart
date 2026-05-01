import 'package:flutter/material.dart';

/// Wrapper widget to handle keyboard overflow issues
/// 
/// Usage:
/// ```dart
/// return KeyboardAwareScaffold(
///   body: YourContent(),
/// );
/// ```
class KeyboardAwareScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final Widget? drawer;
  final Widget? endDrawer;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  const KeyboardAwareScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.drawer,
    this.endDrawer,
    this.floatingActionButtonLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      drawer: drawer,
      endDrawer: endDrawer,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  (appBar?.preferredSize.height ?? 0),
            ),
            child: body,
          ),
        ),
      ),
    );
  }
}

/// Extension to make any widget keyboard-aware
extension KeyboardAware on Widget {
  /// Wraps the widget in a SingleChildScrollView to avoid keyboard overflow
  Widget keyboardAware(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height,
        ),
        child: IntrinsicHeight(
          child: this,
        ),
      ),
    );
  }
}

/// Mixin to add keyboard handling to StatefulWidgets
mixin KeyboardHandler<T extends StatefulWidget> on State<T> {
  /// Dismisses keyboard when tapping outside
  void dismissKeyboard() {
    FocusScope.of(context).unfocus();
  }

  /// Wraps the widget tree with GestureDetector to dismiss keyboard on tap
  Widget dismissKeyboardOnTap({required Widget child}) {
    return GestureDetector(
      onTap: dismissKeyboard,
      child: child,
    );
  }
}
