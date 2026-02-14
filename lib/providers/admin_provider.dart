import 'package:flutter_riverpod/legacy.dart';
import '../features/admin/controller/admin_controller.dart';
import '../features/admin/state/admin_state.dart';

final adminControllerProvider =
    StateNotifierProvider<AdminController, AdminState>(
  (ref) => AdminController(),
);
