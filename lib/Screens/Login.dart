import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:station_statistics/Screens/Home.dart';
import 'package:station_statistics/Screens/User.dart';
import 'package:station_statistics/Services/user_preferences.dart';

import '../Services/LocalDB.dart';
import '../demo/demo_data.dart';
import '../ui/account_form.dart';
import '../ui/look.dart';

class Login extends StatelessWidget {
  Login({Key key}) : super(key: key);
  final form = GlobalKey<AccountFormState>();

  @override
  Widget build(BuildContext context) => AccountForm(
        key: form,
        title: 'أهلا بك في المحطة',
        button: 'دخول',
        onSend: (name, password) async {
          final user = await LocalDB()
              .appDatabaseCache
              .userDAO
              .getUser(name.trim(), password);
          if (user == null)
            return say(context, 'اسم المستخدم أو كلمة السر غير صحيحة',
                ok: false);
          UserPreferences().setUser(
              UserModel(id: user.id, userName: user.userName, type: user.type));
          Get.off(() => Home());
        },
        below: !kDemoMode
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('حسابات التجربة', style: type(15, color: soft)),
                  SizedBox(height: 10),
                  Row(children: [
                    for (final a in demoAccounts.entries) ...[
                      if (a.key != demoAccounts.keys.first) SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                              primary: ink,
                              side: BorderSide(color: Color(0xFFD5DCE8)),
                              padding: EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18))),
                          onPressed: () {
                            form.currentState.name.text = a.key;
                            form.currentState.password.text = demoPassword;
                            form.currentState.send();
                          },
                          child: Text(a.value,
                              style: TextStyle(
                                  fontFamily: 'Plex',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ]
                  ]),
                ],
              ),
      );
}
