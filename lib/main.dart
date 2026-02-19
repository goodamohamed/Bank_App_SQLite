import 'package:bank_task/pages/customers.dart';
import 'package:bank_task/pages/home.dart';
import 'package:bank_task/pages/transfers.dart';
import 'package:bank_task/theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => Home(),
        Customers.routeName: (context) => Customers(),
        Transfers.routeName: (context) => Transfers(),
      },
    );
  }
}
