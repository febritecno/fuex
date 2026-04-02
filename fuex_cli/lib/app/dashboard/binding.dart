import 'package:fuex/fuex.dart';
import 'controller.dart';

class ${className}Binding implements FuexBinding {
  @override
  void dependencies() {
    Fuex.put(${className}Controller());
  }
}
