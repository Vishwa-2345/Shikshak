import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';

class ModuleRepository {
  static List<Module> getModules() => List.from(MockData.modules);

  static List<Module> getModulesForGrade(String grade) {
    return MockData.modules.where((m) => m.grade == grade).toList();
  }
}
