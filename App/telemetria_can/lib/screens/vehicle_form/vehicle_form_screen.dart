import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/vehicle_model.dart';
import '../../data/repositories/telemetry_repository.dart';
import '../../providers/vehicle_provider.dart';

/// Formulário de cadastro/edição do veículo.
///
/// Se [vehicle] for null, é um cadastro novo. Se vier preenchido, é uma
/// edição — os campos já chegam preenchidos com os dados atuais. Nos dois
/// casos o veículo é salvo na conta de quem está logado.
class VehicleFormScreen extends StatefulWidget {
  final VehicleModel? vehicle;

  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _plateController;
  late final TextEditingController _deviceIdController;

  bool _saving = false;

  bool get _isEditing => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _brandController = TextEditingController(text: v?.brand ?? '');
    _modelController = TextEditingController(text: v?.model ?? '');
    _yearController = TextEditingController(text: v?.year.toString() ?? '');
    _plateController = TextEditingController(text: v?.plate ?? '');
    _deviceIdController = TextEditingController(text: v?.canDeviceId ?? '');
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _plateController.dispose();
    _deviceIdController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final vehicleProvider = context.read<VehicleProvider>();
    final newVehicle = VehicleModel(
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      plate: _plateController.text.trim().toUpperCase(),
      canDeviceId: _deviceIdController.text.trim(),
    );

    try {
      await vehicleProvider.saveVehicle(newVehicle);
    } catch (error) {
      debugPrint('Erro ao salvar o veículo: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o veículo. Verifique a internet e tente de novo.')),
      );
      return;
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar veículo' : 'Cadastrar veículo'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(
                labelText: 'Marca',
                hintText: 'ex: Volkswagen',
                prefixIcon: Icon(Icons.branding_watermark_outlined),
              ),
              validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Informe a marca' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: 'Modelo',
                hintText: 'ex: Gol',
                prefixIcon: Icon(Icons.time_to_leave_outlined),
              ),
              validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Informe o modelo' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _yearController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ano',
                hintText: 'ex: 2018',
                prefixIcon: Icon(Icons.event_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Informe o ano';
                final year = int.tryParse(value.trim());
                if (year == null) return 'Ano inválido';
                if (year < 1950 || year > DateTime.now().year + 1) {
                  return 'Ano fora do intervalo esperado';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _plateController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Placa',
                hintText: 'ex: ABC1D23',
                prefixIcon: Icon(Icons.pin_outlined),
              ),
              validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Informe a placa' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deviceIdController,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'ID do dispositivo CAN (ESP32)',
                hintText: 'ex: ESP32_A1B2C3D4E5F6',
                prefixIcon: Icon(Icons.developer_board_outlined),
              ),
              validator: (value) {
                final id = value?.trim() ?? '';
                if (id.isEmpty) return 'Informe o ID do dispositivo';
                if (!TelemetryRepository.isValidDeviceId(id)) {
                  return 'Use só letras, números, _ e -';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'É o ID que o ESP32 usa no Firebase: "ESP32_" seguido do '
                  'endereço MAC da placa. O app lê os dados gravados em '
                  'telemetria/<ID>.',
              style: TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : Text(_isEditing ? 'Salvar alterações' : 'Cadastrar veículo'),
            ),
          ],
        ),
      ),
    );
  }
}
