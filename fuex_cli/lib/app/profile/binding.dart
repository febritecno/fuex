import 'package:fuex/fuex.dart';
import 'controller.dart';

class ProfileBinding implements FuexBinding {
  @override
  void dependencies() {
    Fuex.put(ProfileController());
  }
}
