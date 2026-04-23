import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_gate_controller.dart';

class AuthGatePage extends GetView<AuthGateController> {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
