// The 2026 look of Station Sales: dark blue, white cards, one colour per fuel.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

const ink = Color(0xFF10203A);
const blue = Color(0xFF1767E8);
const soft = Color(0xFF5F6D85);
const ground = Color(0xFFF2F5FA);
const good = Color(0xFF1E7F56);
const bad = Color(0xFFC93A3F);

class Fuel {
  final String name, asset;
  final double price;
  final Color tint;
  const Fuel(this.name, this.price, this.asset, this.tint);
}

const fuels = [
  Fuel('95', 2.33, 'assets/gas.png', Color(0xFFE5484D)),
  Fuel('91', 2.18, 'assets/gas2.png', Color(0xFFF5A400)),
  Fuel('D', 0.52, 'assets/gas3.png', Color(0xFF4A5B78)),
];

Fuel fuelOf(String name) =>
    fuels.firstWhere((f) => f.name == name, orElse: () => fuels.last);

double priceOf(Fuel f, double litres) =>
    double.parse((f.price * litres).toStringAsFixed(2));

final _money = intl.NumberFormat('#,##0.00', 'en');
String money(num n) => _money.format(n);
String litresText(double n) =>
    n.toStringAsFixed(n == n.roundToDouble() ? 0 : 2);

TextStyle type(double size,
        {Color color = ink,
        FontWeight weight = FontWeight.w400,
        double height}) =>
    TextStyle(fontSize: size, color: color, fontWeight: weight, height: height);

class RoundButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const RoundButton(this.icon, this.label, this.onTap, {Key key})
      : super(key: key);
  @override
  Widget build(BuildContext context) => Tooltip(
        message: label,
        child: Material(
          color: Colors.white,
          shape: CircleBorder(),
          child: InkWell(
            customBorder: CircleBorder(),
            onTap: onTap,
            child: SizedBox(
                width: 46, height: 46, child: Icon(icon, color: ink, size: 23)),
          ),
        ),
      );
}

class WideButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const WideButton(this.text, this.onTap, {Key key}) : super(key: key);
  @override
  Widget build(BuildContext context) => Material(
        color: blue,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Text(text,
                textAlign: TextAlign.center,
                style: type(19, color: Colors.white, weight: FontWeight.w700)),
          ),
        ),
      );
}

/// Fills the page; on a small phone it scrolls instead of being cut.
class FitPage extends StatelessWidget {
  final double least;
  final Widget child;
  const FitPage({Key key, this.least, this.child}) : super(key: key);
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
        final need = least * MediaQuery.textScaleFactorOf(context);
        return SingleChildScrollView(
          child: SizedBox(
              height: box.maxHeight < need ? need : box.maxHeight,
              child: child),
        );
      });
}

void say(BuildContext context, String text, {bool ok = true}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: 2),
      backgroundColor: ok ? good : bad,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Text(text,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontFamily: 'Plex', fontSize: 16, fontWeight: FontWeight.w600)),
    ));
}
