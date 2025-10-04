// lib/features/n400/presentation/pages/n400_profile_summary_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/features/n400/presentation/pages/n400_wizard_page.dart';

class N400ProfileSummaryPage extends StatelessWidget {
  const N400ProfileSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state as Authenticated;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil N-400'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const N400WizardPage(isRetake: true),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: sl<GetN400Profile>()(authState.user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          return snapshot.data!.fold(
            (failure) => Center(
              child: Text('Error: ${failure.message}'),
            ),
            (profile) => _buildProfileView(context, profile),
          );
        },
      ),
    );
  }

  Widget _buildProfileView(BuildContext context, N400ProfileEntity profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Información Personal
          _buildSection(
            context,
            'Información Personal',
            Icons.person,
            [
              _buildInfoTile('Nombre Completo', profile.fullName),
              _buildInfoTile('Fecha de Nacimiento',
                  '${profile.dateOfBirth.day}/${profile.dateOfBirth.month}/${profile.dateOfBirth.year}'),
              _buildInfoTile('País de Nacimiento', profile.countryOfBirth),
              _buildInfoTile('Dirección Actual', profile.currentAddress),
            ],
          ),

          const SizedBox(height: 24),

          // Elegibilidad
          _buildSection(
            context,
            'Elegibilidad',
            Icons.check_circle,
            [
              _buildInfoTile('Edad', '${profile.age} años'),
              _buildInfoTile('Años con Green Card', profile.yearsWithGreenCard),
              if (profile.marriedToCitizen)
                _buildInfoTile('Casado con Ciudadano', 'Sí'),
              Card(
                color: profile.isEligible ? Colors.green.shade50 : Colors.orange.shade50,
                child: ListTile(
                  leading: Icon(
                    profile.isEligible ? Icons.check_circle : Icons.warning,
                    color: profile.isEligible ? Colors.green : Colors.orange,
                  ),
                  title: Text(
                    profile.isEligible
                        ? 'Elegible para aplicar'
                        : 'Posibles restricciones de elegibilidad',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: profile.isEligible ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
              ),
              if (profile.eligibilityWarnings.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...profile.eligibilityWarnings.map((warning) => Card(
                      color: Colors.orange.shade50,
                      child: ListTile(
                        leading: const Icon(Icons.warning, color: Colors.orange),
                        title: Text(warning),
                      ),
                    )),
              ],
            ],
          ),

          const SizedBox(height: 24),

          // Estado Civil
          _buildSection(
            context,
            'Estado Civil',
            Icons.favorite,
            [
              _buildInfoTile('Estado Actual', profile.currentMaritalStatus),
              if (profile.hasPreviousMarriages)
                _buildInfoTile('Matrimonios Anteriores', 'Sí'),
              if (profile.marriageCount != null)
                _buildInfoTile(
                    'Total de Matrimonios', profile.marriageCount.toString()),
            ],
          ),

          const SizedBox(height: 24),

          // Hijos
          if (profile.hasChildren) ...[
            _buildSection(
              context,
              'Hijos',
              Icons.family_restroom,
              [
                _buildInfoTile(
                    'Número de Hijos', profile.childrenCount.toString()),
                _buildInfoTile(
                  'Viven con Usted',
                  profile.childrenLiveWithYou == true ? 'Sí' : 'No',
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // Historial Residencial
          _buildSection(
            context,
            'Historial Residencial',
            Icons.home,
            [
              _buildInfoTile('Direcciones en 5 Años',
                  profile.addressCount.toString()),
              _buildInfoTile(
                'Vivió en Otros Estados',
                profile.livedOtherStates ? 'Sí' : 'No',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Historial Laboral
          _buildSection(
            context,
            'Historial Laboral',
            Icons.work,
            [
              _buildInfoTile(
                'Empleado Actualmente',
                profile.currentlyEmployed ? 'Sí' : 'No',
              ),
              _buildInfoTile('Empleos en 5 Años', profile.jobCount.toString()),
              _buildInfoTile(
                'Desempleado >2 Meses',
                profile.beenUnemployed ? 'Sí' : 'No',
              ),
              _buildInfoTile(
                'Trabajo Independiente',
                profile.selfEmployed ? 'Sí' : 'No',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Viajes
          if (profile.traveledOutsideUS) ...[
            _buildSection(
              context,
              'Viajes',
              Icons.flight,
              [
                _buildInfoTile('Viajes en 5 Años', profile.tripCount.toString()),
                if (profile.hadLongTrip == true)
                  Card(
                    color: Colors.orange.shade50,
                    child: const ListTile(
                      leading: Icon(Icons.warning, color: Colors.orange),
                      title: Text('Viaje >6 meses'),
                      subtitle: Text('Puede requerir explicación en la entrevista'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],

          // Antecedentes
          _buildSection(
            context,
            'Antecedentes',
            Icons.assignment,
            [
              _buildInfoTile('Arrestos', profile.hasArrests ? 'Sí' : 'No'),
              _buildInfoTile(
                  'Problemas de Impuestos', profile.hasTaxIssues ? 'Sí' : 'No'),
              _buildInfoTile('Manutención de Hijos',
                  profile.owesChildSupport ? 'Sí' : 'No'),
              _buildInfoTile(
                  'Servicio Militar', profile.hasMilitaryService ? 'Sí' : 'No'),
              _buildInfoTile('Miembro de Organizaciones',
                  profile.memberOfOrganizations ? 'Sí' : 'No'),
            ],
          ),

          const SizedBox(height: 24),

          // Juramento
          _buildSection(
            context,
            'Compromiso y Juramento',
            Icons.gavel,
            [
              _buildInfoTile(
                'Jurar Lealtad',
                profile.willingToTakeOath ? 'Sí, dispuesto' : 'No',
              ),
              _buildInfoTile(
                'Servir en las Fuerzas Armadas',
                profile.willingToServe ? 'Sí, dispuesto' : 'No',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Metadata
          Card(
            color: Colors.grey.shade100,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Completado: ${_formatDate(profile.completedAt)}',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  if (profile.lastUpdatedAt != null)
                    Text(
                      'Última Actualización: ${_formatDate(profile.lastUpdatedAt!)}',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}