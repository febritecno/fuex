import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class ProfileTabletView extends StatelessWidget {
  const ProfileTabletView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile - Tablet')),
      body: Center(
        child: Text(
          'Profile Tablet View',
          style: TextStyle(fontSize: 18.sp),
        ),
      ),
    );
  }
}
