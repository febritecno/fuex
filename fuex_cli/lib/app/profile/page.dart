import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'mobile_view.dart';
import 'tablet_view.dart';
import 'desktop_view.dart';
import 'tv_view.dart';

class Page extends StatelessWidget {
  const Page({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayout(
      mobile: const ProfileMobileView(),
      tablet: const ProfileTabletView(),
      desktop: const ProfileDesktopView(),
      tv: const ProfileTvView(),
    );
  }
}
