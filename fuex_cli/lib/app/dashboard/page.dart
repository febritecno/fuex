import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class Page extends StatelessWidget {
  const Page({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<${className}Controller>();

    return Scaffold(
      appBar: AppBar(title: const Text('$className')),
      body: const Center(
        child: Text('$className Works!'),
      ),
    );
  }
}
