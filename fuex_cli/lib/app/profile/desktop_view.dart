import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class ProfileDesktopView extends StatelessWidget {
  const ProfileDesktopView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile - Desktop')),
      body: Center(
        child: Text(
          'Profile Desktop View',
          style: TextStyle(fontSize: 18.sp),
        ),
      ),
    );
  }
}
