import 'package:flutter/material.dart';
import 'package:billingapp/core/constants/app_color.dart';
import 'package:go_router/go_router.dart'; // ← ADD THIS IMPORT

class AppBarBackButton extends StatelessWidget {
  final Widget child;
  final String? title;
  
  const AppBarBackButton({
    Key? key, 
    required this.child, 
    this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? _getTitleFromChild(child)),
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'), // ← CHANGED: Go TO DASHBOARD!
        ),
      ),
      body: child,
    );
  }
  
  String _getTitleFromChild(Widget widget) {
    final name = widget.toString().split('(')[0].split('.').last;
    return name.replaceAll('Screen', '').replaceAll('List', '');
  }
}