import 'package:flutter/material.dart';
import 'package:healthyconsent/presentation/widgets/saferyes_appbar.dart';

class BaseScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool canGoBack;
  final NavigatorState? overrideNavigator;

  const BaseScaffold({
    super.key,
    required this.title,
    required this.body,
    this.canGoBack = true,
    this.overrideNavigator,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SaferYesAppBar(
        title: title,
        canGoBack: canGoBack,
        overrideNavigator: overrideNavigator,
      ),
      body: body,
    );
  }
}