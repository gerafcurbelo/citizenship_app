// lib/features/auth/presentation/pages/complete_profile_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/auth/presentation/widgets/address_autocomplete_field.dart';
import 'package:citizenship_app/core/helpers/address_helper.dart';
import 'package:citizenship_app/core/helpers/validators.dart'; // 🆕 IMPORT NUEVO

class CompleteProfilePage extends StatefulWidget {
  final String userId;
  final String? email;
  final String? displayName;

  const CompleteProfilePage({
    super.key,
    required this.userId,
    this.email,
    this.displayName,
  });

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  String? _selectedAddress;
  bool _isLoading = false;

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    // 🆕 VALIDAR FORMULARIO PRIMERO
    if (!_formKey.currentState!.validate()) return;

    // 🆕 VALIDAR DIRECCIÓN SELECCIONADA
    if (_selectedAddress == null || _selectedAddress!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una dirección de la lista'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // 🆕 VALIDACIÓN ROBUSTA DE DIRECCIÓN
    final validation = AddressHelper.validateAddress(_selectedAddress!);
    if (!validation.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validation.errorMessage ?? 'Dirección inválida'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Extraer datos de la dirección (ya validados)
      final stateCode = validation.stateCode!;
      final zipCode = validation.zipCode!;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({
        'fullAddress': _selectedAddress,
        'stateCode': stateCode,
        'zipCode': zipCode,
      });

      if (!mounted) return;

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Perfil actualizado correctamente!'),
          backgroundColor: Colors.green,
        ),
      );

      // Refrescar el perfil del usuario
      context.read<AuthBloc>().add(RefreshUserProfile());

    } on FirebaseException catch (e) {
      if (!mounted) return;
      
      setState(() => _isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error de Firebase: ${e.message ?? e.code}'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      setState(() => _isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final googleApiKey = dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completa tu Perfil'),
        centerTitle: true,
        automaticallyImplyLeading: false, // No permitir volver atrás
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Icon
              const Icon(
                Icons.location_on,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                '¡Bienvenido${widget.displayName != null ? ", ${widget.displayName}" : ""}!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Para personalizar tu experiencia, necesitamos tu dirección',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Info Card
              Card(
                elevation: 0,
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blue),
                      const SizedBox(height: 8),
                      const Text(
                        '¿Por qué necesitamos tu dirección?',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tu dirección nos permite personalizar las preguntas del examen de ciudadanía con tus representantes locales (gobernador, senadores, etc.)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Address Field
              AddressAutocompleteField(
                controller: _addressController,
                googleApiKey: googleApiKey,
                onAddressSelected: (address) {
                  setState(() {
                    _selectedAddress = address;
                  });
                },
                // 🆕 VALIDACIÓN MEJORADA
                validator: (value) {
                  if (_selectedAddress == null || _selectedAddress!.isEmpty) {
                    return 'Por favor selecciona una dirección';
                  }
                  
                  // Validación adicional de formato
                  final validation = AddressHelper.validateAddress(_selectedAddress!);
                  if (!validation.isValid) {
                    return validation.errorMessage;
                  }
                  
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // Helper text con ejemplo
              Text(
                'Ejemplo: 1750 West 46th Street, Hialeah, FL 33012, USA',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              
              // 🆕 MOSTRAR DATOS EXTRAÍDOS (para debugging y feedback al usuario)
              if (_selectedAddress != null && _selectedAddress!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Builder(
                  builder: (context) {
                    final parsed = ParsedAddress.parse(_selectedAddress!);
                    return Card(
                      elevation: 0,
                      color: Colors.green.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Dirección detectada:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (parsed.city != null) ...[
                              _buildInfoRow('Ciudad', parsed.city!),
                              const SizedBox(height: 4),
                            ],
                            if (parsed.stateName != null) ...[
                              _buildInfoRow('Estado', parsed.stateName!),
                              const SizedBox(height: 4),
                            ],
                            if (parsed.zipCode != null) ...[
                              _buildInfoRow('ZIP Code', parsed.zipCode!),
                            ],
                            if (!parsed.isValid) ...[
                              const SizedBox(height: 8),
                              const Text(
                                '⚠️ Por favor verifica que la dirección sea completa',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
              
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Guardar y Continuar',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🆕 HELPER WIDGET PARA MOSTRAR INFO
  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[700],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}