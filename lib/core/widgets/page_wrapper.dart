import 'package:flutter/material.dart';

class PageWrapper extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? floatingActionButton;

  const PageWrapper({
    super.key,
    required this.title,
    required this.child,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(
        child: child,
      ),
    );
  }
}