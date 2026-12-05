import 'package:e_penting/app/views/create_immunization/widgets/create_immunization_body.dart';
import 'package:material_ui/material_ui.dart';

class CreateImmunizationView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Imunisasi')),
      body: const CreateImmunizationBody(),
    );
  }
}
