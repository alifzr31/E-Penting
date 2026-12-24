import 'package:e_penting/app/cores/configs/get_it/service_locator.dart';
import 'package:e_penting/app/cubits/measurement/measurement_cubit.dart';
import 'package:e_penting/app/cubits/survey/survey_cubit.dart';
import 'package:e_penting/app/views/edit_measurement/edit_measurement_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditMeasurementPage extends StatelessWidget {
  const new({required this.measurementId, super.key});

  final int measurementId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<MeasurementCubit>()),
        BlocProvider(create: (context) => sl<SurveyCubit>()),
      ],
      child: EditMeasurementView(measurementId: measurementId),
    );
  }
}
