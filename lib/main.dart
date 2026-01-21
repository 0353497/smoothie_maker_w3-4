import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smoothie_maker/pages/homepage.dart';
import 'package:smoothie_maker/providers/order_provider.dart';

void main() {
  runApp(const MainApp());
  Get.put<OrderProvider>(OrderProvider());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const GetMaterialApp(home: Homepage());
  }
}
