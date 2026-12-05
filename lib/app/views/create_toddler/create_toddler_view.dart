import 'package:e_penting/app/views/create_toddler/widgets/create_toddler_body.dart';
import 'package:material_ui/material_ui.dart';

class CreateToddlerView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Balita')),
      body: const CreateToddlerBody(),
    );
  }
}
