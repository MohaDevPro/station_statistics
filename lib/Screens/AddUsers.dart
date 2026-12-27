import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:station_statistics/Services/LocalDB.dart';

import '../Database/Entities/User.dart';
import '../ui/account_form.dart';
import '../ui/look.dart';

/// The manager adds a seller.
class AddUsers extends StatelessWidget {
  AddUsers({Key key}) : super(key: key);
  final form = GlobalKey<AccountFormState>();

  @override
  Widget build(BuildContext context) => AccountForm(
        key: form,
        title: 'إضافة بائع',
        button: 'إضافة',
        onBack: () => Get.back(),
        onSend: (name, password) async {
          final users = LocalDB().appDatabaseCache.userDAO;
          name = name.trim();
          if (await users.getUserByUsername(name) != null)
            return say(context, 'اسم المستخدم موجود من قبل', ok: false);
          final id = await users
              .insertUser(User(userName: name, type: 1, password: password));
          if (id <= 0)
            return say(context, 'لم يتم الحفظ، حاول مرة أخرى', ok: false);
          form.currentState.name.clear();
          form.currentState.password.clear();
          say(context, 'تمت إضافة $name');
        },
      );
}
