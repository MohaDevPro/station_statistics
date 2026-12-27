import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:station_statistics/Database/Entities/User.dart';
import 'package:station_statistics/Services/user_preferences.dart';

import 'Screens/Home.dart';
import 'Screens/Login.dart';
import 'Services/LocalDB.dart';
import 'demo/demo_data.dart';
import 'ui/look.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The same digits in the date picker as in the rest of the app.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);

  await LocalDB().init();
  await UserPreferences().init();
  final db = LocalDB().appDatabaseCache;
  if (await db.userDAO.getUserByType(0) == null)
    await db.userDAO
        .insertUser(User(type: 0, password: '12345678', userName: 'admin'));
  if (kDemoMode) await addDemoData(db);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Station Sales',
        locale: Locale('ar'),
        supportedLocales: [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          fontFamily: 'Plex',
          scaffoldBackgroundColor: ground,
          colorScheme: ColorScheme.light(primary: blue, onSurface: ink),
        ),
        home: UserPreferences().getUser().userName != null ? Home() : Login());
  }
}
