import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'package:habitoliving_shared/services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppServices.instance.init();
  runApp(const HabitoApp());
}
