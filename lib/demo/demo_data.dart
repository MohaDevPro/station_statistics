// Sample data, so the app can be tried at once. None of it is real.
// Build with --dart-define=DEMO=false for an empty app.
import 'dart:math';

import '../Database/Entities/Invoices.dart';
import '../Database/Entities/User.dart';
import '../Database/database/database.dart';
import '../ui/look.dart';

const kDemoMode = bool.fromEnvironment('DEMO', defaultValue: true);

const demoPassword = '12345678';

/// Name of the account and what it may do.
const demoAccounts = {'admin': 'المدير', 'salem': 'البائع'};

Future<void> addDemoData(AppDatabase db, {DateTime now}) async {
  if (await db.userDAO.getUserByUsername('salem') == null)
    await db.userDAO
        .insertUser(User(userName: 'salem', password: demoPassword, type: 1));
  if ((await db.invoiceDAO.getAllInvoices()).isNotEmpty) return;
  for (final sale in demoSales(now ?? DateTime.now()))
    await db.invoiceDAO.insertInvoice(sale);
}

/// The sales of the last 30 days, always the same amounts.
List<Invoice> demoSales(DateTime now) {
  final dice = Random(95), sales = <Invoice>[];
  for (var back = 29; back >= 0; back--) {
    final day = DateTime(now.year, now.month, now.day - back);
    var minute = 6 * 60 + dice.nextInt(40);
    while (minute < 22 * 60) {
      final at = day.add(Duration(minutes: minute));
      final pick = dice.nextInt(10);
      final fuel = pick < 5
          ? fuels[1]
          : pick < 8
              ? fuels[0]
              : fuels[2];
      final litres = fuel.name == 'D'
          ? 60.0 + dice.nextInt(8) * 10
          : 15.0 + dice.nextInt(41);
      if (at.isBefore(now))
        sales.add(Invoice(
          type: fuel.name,
          price: fuel.price,
          quantity: litres,
          totalPrice: priceOf(fuel, litres),
          timeStamp: at.microsecondsSinceEpoch,
          isSaved: false,
        ));
      minute += 45 + dice.nextInt(110);
    }
  }
  return sales;
}
