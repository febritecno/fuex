import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class ProfileMobileView extends StatelessWidget {
  const ProfileMobileView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile - Mobile')),
      body: Center(
        child: Text(
          'Profile Mobile View',
          style: TextStyle(fontSize: 18.sp),
        ),
      ),
    );
  }
}
