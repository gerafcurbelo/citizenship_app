// lib/features/n400/presentation/pages/n400_wizard_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/n400/presentation/bloc/n400_wizard_bloc.dart';

class N400WizardPage extends StatelessWidget {
  final bool isRetake;

  const N400WizardPage({
    super.key,
    this.isRetake = false,
  });

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state as Authenticated;

    return BlocProvider(
      create: (context) {
        final bloc = sl<N400WizardBloc>();
        if (isRetake) {
          bloc.add(LoadExistingProfile(authState.user.uid));
        }
        return bloc;
      },
      child: _N400WizardView(
        userId: authState.user.uid,
        isRetake: isRetake,
      ),
    );
  }
}

class _N400WizardView extends StatefulWidget {
  final String userId;
  final bool isRetake;

  const _N400WizardView({
    required this.userId,
    required this.isRetake,
  });

  @override
  State<_N400WizardView> createState() => _N400WizardViewState();
}

class _N400WizardViewState extends State<_N400WizardView> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final Map<String, dynamic> _responses = {};

  // Definir todos los pasos del wizard
  final List<WizardStep> _steps = [
    // Paso 0: Información Personal
    WizardStep(
      id: 'personal_info',
      title: 'Información Personal',
      questions: [
        WizardQuestion(
          id: 'first_name',
          question: '¿Cuál es su primer nombre?',
          type: QuestionType.text,
          required: true,
        ),
        WizardQuestion(
          id: 'middle_name',
          question: '¿Cuál es su segundo nombre? (opcional)',
          type: QuestionType.text,
        ),
        WizardQuestion(
          id: 'last_name',
          question: '¿Cuál es su apellido?',
          type: QuestionType.text,
          required: true,
        ),
        WizardQuestion(
          id: 'date_of_birth',
          question: '¿Cuál es su fecha de nacimiento?',
          type: QuestionType.date,
          required: true,
        ),
        WizardQuestion(
          id: 'country_of_birth',
          question: '¿En qué país nació?',
          type: QuestionType.text,
          required: true,
        ),
        WizardQuestion(
          id: 'current_address',
          question: '¿Cuál es su dirección actual?',
          type: QuestionType.text,
          required: true,
          helpText: 'Calle, ciudad, estado, código postal',
        ),
      ],
    ),

    // Paso 1: Elegibilidad
    WizardStep(
      id: 'eligibility',
      title: 'Elegibilidad',
      questions: [
        WizardQuestion(
          id: 'age',
          question: '¿Cuántos años tiene?',
          type: QuestionType.number,
          validation: (value) => value >= 18 ? null : 'Debe tener 18 años o más',
          required: true,
        ),
        WizardQuestion(
          id: 'years_with_gc',
          question: '¿Hace cuántos años obtuvo su green card?',
          type: QuestionType.singleChoice,
          options: ['Menos de 3 años', '3-4 años', '5 o más años'],
          required: true,
        ),
        WizardQuestion(
          id: 'married_to_citizen',
          question: '¿Está casado(a) con un(a) ciudadano(a) estadounidense?',
          type: QuestionType.boolean,
          showIf: (responses) => responses['years_with_gc'] == '3-4 años',
        ),
      ],
    ),

    // Paso 2: Estado Civil
    WizardStep(
      id: 'marital_status',
      title: 'Estado Civil',
      questions: [
        WizardQuestion(
          id: 'current_marital_status',
          question: '¿Cuál es su estado civil actual?',
          type: QuestionType.singleChoice,
          options: [
            'Soltero(a) - nunca casado',
            'Casado(a)',
            'Divorciado(a)',
            'Viudo(a)',
            'Matrimonio anulado',
          ],
          required: true,
        ),
        WizardQuestion(
          id: 'previous_marriages',
          question: '¿Ha estado casado(a) anteriormente?',
          type: QuestionType.boolean,
          showIf: (responses) =>
              responses['current_marital_status'] != 'Soltero(a) - nunca casado',
        ),
        WizardQuestion(
          id: 'marriage_count',
          question: '¿Cuántas veces ha estado casado(a) en total?',
          type: QuestionType.number,
          showIf: (responses) =>
              responses['previous_marriages'] == true ||
              responses['current_marital_status'] == 'Casado(a)',
        ),
      ],
    ),

    // Paso 3: Hijos
    WizardStep(
      id: 'children',
      title: 'Hijos',
      questions: [
        WizardQuestion(
          id: 'has_children',
          question: '¿Tiene hijos (biológicos, adoptados o hijastros)?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'children_count',
          question: '¿Cuántos hijos tiene en total?',
          type: QuestionType.number,
          showIf: (responses) => responses['has_children'] == true,
        ),
        WizardQuestion(
          id: 'children_live_with_you',
          question: '¿Alguno de sus hijos vive con usted actualmente?',
          type: QuestionType.boolean,
          showIf: (responses) => responses['has_children'] == true,
        ),
      ],
    ),

    // Paso 4: Historial Residencial
    WizardStep(
      id: 'addresses',
      title: 'Historial de Direcciones',
      questions: [
        WizardQuestion(
          id: 'address_count',
          question: 'En los últimos 5 años, ¿cuántas direcciones diferentes ha tenido?',
          type: QuestionType.number,
          helpText: 'Incluya donde vive ahora',
          required: true,
        ),
        WizardQuestion(
          id: 'lived_other_states',
          question: '¿Ha vivido en otro estado en los últimos 5 años?',
          type: QuestionType.boolean,
          required: true,
        ),
      ],
    ),

    // Paso 5: Empleo
    WizardStep(
      id: 'employment',
      title: 'Historial Laboral',
      questions: [
        WizardQuestion(
          id: 'currently_employed',
          question: '¿Trabaja actualmente?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'job_count',
          question: 'En los últimos 5 años, ¿cuántos empleos diferentes ha tenido?',
          type: QuestionType.number,
          helpText: 'Incluya su trabajo actual si aplica',
          required: true,
        ),
        WizardQuestion(
          id: 'been_unemployed',
          question: '¿Ha estado desempleado por más de 2 meses seguidos?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'self_employed',
          question: '¿Ha trabajado por su cuenta (self-employed)?',
          type: QuestionType.boolean,
          required: true,
        ),
      ],
    ),

    // Paso 6: Viajes
    WizardStep(
      id: 'travel',
      title: 'Viajes Fuera de USA',
      questions: [
        WizardQuestion(
          id: 'traveled_outside_us',
          question: '¿Ha salido de Estados Unidos en los últimos 5 años?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'trip_count',
          question: '¿Cuántos viajes ha hecho aproximadamente?',
          type: QuestionType.number,
          showIf: (responses) => responses['traveled_outside_us'] == true,
        ),
        WizardQuestion(
          id: 'long_trip',
          question: '¿Alguna vez estuvo fuera por más de 6 meses seguidos?',
          type: QuestionType.boolean,
          showIf: (responses) => responses['traveled_outside_us'] == true,
          warningIf: (value) => value == true,
          warningText: 'Esto puede afectar su elegibilidad. Deberá explicarlo en la entrevista.',
        ),
      ],
    ),

    // Paso 7: Antecedentes (sensible)
    WizardStep(
      id: 'background',
      title: 'Antecedentes',
      subtitle: 'Información confidencial y sensible',
      questions: [
        WizardQuestion(
          id: 'arrests',
          question: '¿Alguna vez ha sido arrestado(a) o detenido(a)?',
          type: QuestionType.boolean,
          helpText: 'Sea honesto. Es mejor declararlo que ocultarlo.',
          required: true,
        ),
        WizardQuestion(
          id: 'tax_issues',
          question: '¿Ha tenido problemas para presentar o pagar impuestos?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'child_support',
          question: '¿Debe manutención de hijos (child support)?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'military_service',
          question: '¿Ha servido en las fuerzas armadas de algún país?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'organizations',
          question: '¿Es miembro de algún grupo u organización?',
          type: QuestionType.boolean,
          helpText: 'Clubes, organizaciones religiosas, sindicatos, etc.',
          required: true,
        ),
      ],
    ),

    // Paso 8: Confirmación de Juramento
    WizardStep(
      id: 'oath',
      title: 'Compromiso y Juramento',
      questions: [
        WizardQuestion(
          id: 'willing_to_take_oath',
          question: '¿Está dispuesto(a) a jurar lealtad a Estados Unidos?',
          type: QuestionType.boolean,
          required: true,
        ),
        WizardQuestion(
          id: 'willing_to_serve',
          question: '¿Está dispuesto(a) a servir en las fuerzas armadas si se requiere?',
          type: QuestionType.boolean,
          required: true,
          helpText: 'Hay excepciones por edad o razones religiosas',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<N400WizardBloc, N400WizardState>(
      listener: (context, state) {
        if (state is N400WizardSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Perfil N-400 guardado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );

          // Refrescar el perfil de auth y volver
          context.read<AuthBloc>().add(RefreshUserProfile());
          Navigator.of(context).pop();
        } else if (state is N400WizardError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ ${state.message}'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is N400WizardLoaded) {
          // Pre-llenar con datos existentes
          _prefillResponses(state.profile);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isRetake
              ? 'Actualizar Perfil N-400'
              : 'Configurar Estudio N-400'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _steps.length,
            ),
          ),
        ),
        body: BlocBuilder<N400WizardBloc, N400WizardState>(
          builder: (context, state) {
            if (state is N400WizardLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is N400WizardSaving) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Guardando perfil...'),
                  ],
                ),
              );
            }

            return PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _steps.length,
              itemBuilder: (context, index) {
                return _buildStepPage(_steps[index]);
              },
            );
          },
        ),
        bottomNavigationBar: _buildNavigationButtons(),
      ),
    );
  }

  void _prefillResponses(dynamic profile) {
    // TODO: Convertir N400ProfileEntity a Map para pre-llenar
    // Implementar cuando el profile esté disponible
  }

  Widget _buildStepPage(WizardStep step) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            step.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (step.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              step.subtitle!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
          const SizedBox(height: 32),
          ...step.questions.where((q) {
            if (q.showIf == null) return true;
            return q.showIf!(_responses);
          }).map((question) => _buildQuestion(question)),
        ],
      ),
    );
  }

  Widget _buildQuestion(WizardQuestion question) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  question.question,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (question.required)
                const Text(
                  '*',
                  style: TextStyle(color: Colors.red, fontSize: 20),
                ),
            ],
          ),
          if (question.helpText != null) ...[
            const SizedBox(height: 4),
            Text(
              question.helpText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
          const SizedBox(height: 12),
          _buildQuestionInput(question),
          
          // Mostrar advertencia si aplica
          if (question.warningIf != null &&
              _responses[question.id] != null &&
              question.warningIf!(_responses[question.id])) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      question.warningText ?? '',
                      style: const TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionInput(WizardQuestion question) {
    switch (question.type) {
      case QuestionType.boolean:
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _responses[question.id] = true;
                    _updateFullName(); // 👈 Actualizar full_name aquí
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _responses[question.id] == true
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                  foregroundColor: _responses[question.id] == true
                      ? Colors.white
                      : Colors.black,
                ),
                child: const Text('Sí'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _responses[question.id] = false;
                    _updateFullName(); // 👈 Actualizar full_name aquí
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _responses[question.id] == false
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                  foregroundColor: _responses[question.id] == false
                      ? Colors.white
                      : Colors.black,
                ),
                child: const Text('No'),
              ),
            ),
          ],
        );

      case QuestionType.number:
        return TextField(
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Ingrese un número',
          ),
          onChanged: (value) {
            final number = int.tryParse(value);
            if (number != null) {
              setState(() {
                _responses[question.id] = number;
                _updateFullName(); // 👈 Actualizar full_name aquí
              });
            }
          },
        );

      case QuestionType.singleChoice:
        return Column(
          children: question.options!.map((option) {
            return RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: _responses[question.id],
              onChanged: (value) {
                setState(() {
                  _responses[question.id] = value;
                  _updateFullName(); // 👈 Actualizar full_name aquí
                });
              },
            );
          }).toList(),
        );

      case QuestionType.text:
        return TextField(
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              _responses[question.id] = value;
              _updateFullName(); // 👈 Actualizar full_name aquí
            });
          },
        );

      case QuestionType.date:
        return InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              setState(() {
                _responses[question.id] = date;
                _updateFullName(); // 👈 Actualizar full_name aquí
              });
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Seleccionar fecha',
              suffixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              _responses[question.id] != null
                  ? '${(_responses[question.id] as DateTime).day}/${(_responses[question.id] as DateTime).month}/${(_responses[question.id] as DateTime).year}'
                  : 'Toque para seleccionar',
            ),
          ),
        );
    }
  }

  Widget _buildNavigationButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                  setState(() => _currentStep--);
                },
                child: const Text('Anterior'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _canProceed() ? _handleNext : null,
              child: Text(_currentStep == _steps.length - 1 ? 'Finalizar' : 'Siguiente'),
            ),
          ),
        ],
      ),
    );
  }

  bool _canProceed() {
    final currentStep = _steps[_currentStep];
    return currentStep.questions
        .where((q) => q.showIf == null || q.showIf!(_responses))
        .every((q) => !q.required || _responses.containsKey(q.id));
  }

  void _handleNext() {
    if (_currentStep < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    } else {
      _submitWizard();
    }
  }

  void _updateFullName() {
    if (_responses.containsKey('first_name') && 
        _responses.containsKey('last_name')) {
      final firstName = _responses['first_name'] ?? '';
      final middleName = _responses['middle_name'] ?? '';
      final lastName = _responses['last_name'] ?? '';
      
      _responses['full_name'] = middleName.toString().trim().isEmpty
          ? '$firstName $lastName'.trim()
          : '$firstName $middleName $lastName'.trim();
    }
  }

  void _submitWizard() {
    context.read<N400WizardBloc>().add(
          SubmitWizard(
            userId: widget.userId,
            responses: _responses,
            isRetake: widget.isRetake,
          ),
        );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

// Modelos auxiliares (mantener los que ya tienes)
class WizardStep {
  final String id;
  final String title;
  final String? subtitle;
  final List<WizardQuestion> questions;

  WizardStep({
    required this.id,
    required this.title,
    this.subtitle,
    required this.questions,
  });
}

class WizardQuestion {
  final String id;
  final String question;
  final QuestionType type;
  final List<String>? options;
  final String? helpText;
  final bool Function(Map<String, dynamic>)? showIf;
  final String? Function(dynamic)? validation;
  final bool required;
  final bool Function(dynamic)? warningIf;
  final String? warningText;

  WizardQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.options,
    this.helpText,
    this.showIf,
    this.validation,
    this.required = false,
    this.warningIf,
    this.warningText,
  });
}

enum QuestionType {
  boolean,
  number,
  singleChoice,
  text,
  date, // 👈 Nuevo tipo agregado
}