// The name and password form of the sign-in and add-user pages.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'look.dart';

class AccountForm extends StatefulWidget {
  final String title, button;
  final Future<void> Function(String name, String password) onSend;

  /// Goes back; none on the sign-in page.
  final VoidCallback onBack;
  final Widget below;
  const AccountForm(
      {Key key, this.title, this.button, this.onSend, this.onBack, this.below})
      : super(key: key);

  @override
  AccountFormState createState() => AccountFormState();
}

class AccountFormState extends State<AccountForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(), password = TextEditingController();
  bool hidden = true, busy = false;

  @override
  void dispose() {
    name.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (busy || !form.currentState.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    await widget.onSend(name.text, password.text);
    if (mounted) setState(() => busy = false);
  }

  InputDecoration _box(String label, IconData icon, [Widget end]) =>
      InputDecoration(
        labelText: label,
        labelStyle: type(16, color: soft),
        prefixIcon: Icon(icon, color: soft),
        suffixIcon: end,
        filled: true,
        fillColor: ground,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: blue, width: 2)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: ink,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 14, 24, 28),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          height: 46,
                          child: widget.onBack == null
                              ? null
                              : RoundButton(Icons.arrow_back_rounded, 'رجوع',
                                  widget.onBack)),
                      SizedBox(height: 28),
                      Row(children: [
                        for (final f in fuels)
                          Container(
                            width: 58,
                            height: 58,
                            margin: EdgeInsets.only(left: 10),
                            padding: EdgeInsets.all(11),
                            decoration: BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                            child: Image.asset(f.asset),
                          ),
                      ]),
                      SizedBox(height: 20),
                      Text(widget.title,
                          style: type(34,
                              color: Colors.white, weight: FontWeight.w700)),
                    ]),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                    24, 30, 24, 24 + MediaQuery.of(context).padding.bottom),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32))),
                child: Form(
                  key: form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: name,
                          style: type(18),
                          decoration:
                              _box('اسم المستخدم', Icons.person_rounded),
                          textInputAction: TextInputAction.next,
                          validator: (v) =>
                              v.length < 3 ? 'اكتب 3 أحرف على الأقل' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: password,
                          style: type(18),
                          obscureText: hidden,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp('[أ-ي]'))
                          ],
                          decoration: _box(
                              'كلمة السر',
                              Icons.lock_rounded,
                              IconButton(
                                tooltip: hidden ? 'إظهار' : 'إخفاء',
                                icon: Icon(
                                    hidden
                                        ? Icons.visibility_rounded
                                        : Icons.visibility_off_rounded,
                                    color: soft),
                                onPressed: () =>
                                    setState(() => hidden = !hidden),
                              )),
                          onFieldSubmitted: (_) => send(),
                          validator: (v) =>
                              v.length < 8 ? 'اكتب 8 رموز على الأقل' : null,
                        ),
                        SizedBox(height: 22),
                        WideButton(widget.button, send),
                        if (widget.below != null) ...[
                          SizedBox(height: 26),
                          widget.below,
                        ],
                      ]),
                ),
              ),
            ),
          ]),
        ),
      );
}
