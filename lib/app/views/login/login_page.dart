import 'package:e_penting/app/cores/configs/get_it/service_locator.dart';
import 'package:e_penting/app/cubits/login/login_cubit.dart';
import 'package:e_penting/app/views/login/login_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<LoginCubit>(),
      child: const LoginView(),
    );
  }
}
