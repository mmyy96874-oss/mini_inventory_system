import 'package:flutter/material.dart';

class PageWrapper extends StatelessWidget {

  const PageWrapper({
    super.key,
    required this.title,
    required this.child,
    this.floatingActionButton,
    this.actions,
    this.showBackButton = false,
    this.onBackPressed,
    this.bottomAppBar,
  });
  final String title;
  final Widget child;
  final Widget? floatingActionButton;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final PreferredSizeWidget? bottomAppBar;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          centerTitle: true,
          leading: showBackButton
              ? IconButton(
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                  onPressed: onBackPressed ?? () => Navigator.pop(context),
                )
              : null,
          actions: actions,
          bottom: bottomAppBar,
        ),
        body: child,
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
