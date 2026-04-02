import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class ProfileTvView extends StatelessWidget {
  const ProfileTvView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<ProfileController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile - Tv')),
      body: Center(
        child: Text(
          'Profile Tv View',
          style: TextStyle(fontSize: 18.sp),
        ),
      ),
    );
  }
}
