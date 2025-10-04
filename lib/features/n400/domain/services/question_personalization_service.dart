// lib/features/n400/domain/services/question_personalization_service.dart

import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

class QuestionPersonalizationService {
  final LoggerService _logger;

  QuestionPersonalizationService({required LoggerService logger})
      : _logger = logger;

  /// Personaliza una lista de preguntas con el perfil del usuario
  List<PersonalizedQuestionEntity> personalizeQuestions(
    List<N400QuestionEntity> questions,
    N400ProfileEntity profile,
  ) {
    _logger.logInfo('Personalizing N-400 questions', data: {
      'totalQuestions': questions.length,
      'userName': profile.fullName,
    });

    final personalizedList = questions
        .map((question) => _personalizeQuestion(question, profile))
        .where((pq) => pq.isApplicable) // Filtrar no aplicables
        .toList();

    _logger.logInfo('Questions personalized', data: {
      'applicableQuestions': personalizedList.length,
      'filteredOut': questions.length - personalizedList.length,
    });

    return personalizedList;
  }

  /// Personaliza una pregunta individual
  PersonalizedQuestionEntity _personalizeQuestion(
    N400QuestionEntity question,
    N400ProfileEntity profile,
  ) {
    // 1. Determinar si la pregunta aplica al usuario
    final isApplicable = _isQuestionApplicable(question, profile);

    if (!isApplicable) {
      return PersonalizedQuestionEntity(
        baseQuestion: question,
        personalizedAnswer: '',
        personalizedFollowUpAnswers: [],
        isApplicable: false,
        placeholderValues: {},
      );
    }

    // 2. Extraer valores del perfil según el tema
    final placeholders = _extractPlaceholders(question, profile);

    // 3. Reemplazar placeholders en la respuesta principal
    final personalizedAnswer = _fillTemplate(
      question.possibleAnswers.isNotEmpty 
          ? question.possibleAnswers.first 
          : 'No template available',
      placeholders,
    );

    // 4. Personalizar follow-up questions
    final personalizedFollowUps = question.followUpQuestions
        .map((fq) => _fillTemplate(fq.answerTemplate, placeholders))
        .toList();

    _logger.logInfo('Question personalized', data: {
      'questionId': question.id,
      'theme': question.theme,
      'answer': personalizedAnswer,
    });

    return PersonalizedQuestionEntity(
      baseQuestion: question,
      personalizedAnswer: personalizedAnswer,
      personalizedFollowUpAnswers: personalizedFollowUps,
      isApplicable: true,
      placeholderValues: placeholders,
    );
  }

  /// Determina si una pregunta aplica al usuario
  bool _isQuestionApplicable(
    N400QuestionEntity question,
    N400ProfileEntity profile,
  ) {
    final themeLower = question.theme.toLowerCase();

    switch (themeLower) {
      case 'hijos':
      case 'children':
        return profile.hasChildren;

      case 'matrimonio':
      case 'estado civil':
      case 'marital status':
      case 'marriage':
        return profile.currentMaritalStatus != 'Soltero(a) - nunca casado' ||
            profile.hasPreviousMarriages;

      case 'viajes':
      case 'travel':
        return profile.traveledOutsideUS;

      case 'empleo':
      case 'employment':
        return true; // Todos tienen historial laboral

      case 'antecedentes':
      case 'background':
        return true; // Siempre aplicable

      case 'direcciones':
      case 'addresses':
        return true; // Siempre aplicable

      case 'elegibilidad':
      case 'eligibility':
        return true; // Siempre aplicable

      default:
        return true; // Por defecto, aplicar la pregunta
    }
  }

  /// Extrae valores del perfil según el tema de la pregunta
  Map<String, String> _extractPlaceholders(
    N400QuestionEntity question,
    N400ProfileEntity profile,
  ) {
    final Map<String, String> placeholders = {
      '{FirstName}': profile.firstName,
      '{MiddleName}': profile.middleName,
      '{LastName}': profile.lastName,
      '{FullName}': profile.fullName,
      '{CountryOfBirth}': profile.countryOfBirth,
      '{CurrentAddress}': profile.currentAddress,
      '{Age}': profile.age.toString(),
    };

    // Placeholders específicos por tema
    final themeLower = question.theme.toLowerCase();

    switch (themeLower) {
      case 'hijos':
      case 'children':
        placeholders['{Number}'] = profile.childrenCount?.toString() ?? '0';
        placeholders['{ChildrenCount}'] = profile.childrenCount?.toString() ?? '0';
        placeholders['{LiveWith}'] = profile.childrenLiveWithYou == true
            ? 'some of them live with me'
            : 'none of them live with me';
        placeholders['{ChildrenLiveWithYou}'] = 
            profile.childrenLiveWithYou == true ? 'Yes' : 'No';
        break;

      case 'matrimonio':
      case 'estado civil':
      case 'marital status':
      case 'marriage':
        placeholders['{MaritalStatus}'] = 
            _translateMaritalStatus(profile.currentMaritalStatus);
        placeholders['{MarriageCount}'] = 
            profile.marriageCount?.toString() ?? '1';
        placeholders['{MarriedToCitizen}'] = 
            profile.marriedToCitizen ? 'Yes' : 'No';
        placeholders['{PreviousMarriages}'] = 
            profile.hasPreviousMarriages ? 'Yes' : 'No';
        break;

      case 'viajes':
      case 'travel':
        placeholders['{TripCount}'] = profile.tripCount?.toString() ?? '0';
        placeholders['{LongTrip}'] = profile.hadLongTrip == true ? 'Yes' : 'No';
        placeholders['{TraveledOutsideUS}'] = 
            profile.traveledOutsideUS ? 'Yes' : 'No';
        break;

      case 'empleo':
      case 'employment':
        placeholders['{JobCount}'] = profile.jobCount.toString();
        placeholders['{CurrentlyEmployed}'] = 
            profile.currentlyEmployed ? 'Yes, I am currently employed' : 'No, I am not currently employed';
        placeholders['{SelfEmployed}'] = 
            profile.selfEmployed ? 'Yes, I have been self-employed' : 'No, I have not been self-employed';
        placeholders['{BeenUnemployed}'] = 
            profile.beenUnemployed ? 'Yes' : 'No';
        break;

      case 'direcciones':
      case 'addresses':
        placeholders['{AddressCount}'] = profile.addressCount.toString();
        placeholders['{OtherStates}'] = 
            profile.livedOtherStates ? 'Yes, I have lived in other states' : 'No, I have not lived in other states';
        placeholders['{LivedOtherStates}'] = 
            profile.livedOtherStates ? 'Yes' : 'No';
        break;

      case 'antecedentes':
      case 'background':
        placeholders['{HasArrests}'] = profile.hasArrests ? 'Yes' : 'No';
        placeholders['{TaxIssues}'] = profile.hasTaxIssues ? 'Yes' : 'No';
        placeholders['{ChildSupport}'] = profile.owesChildSupport ? 'Yes' : 'No';
        placeholders['{MilitaryService}'] = 
            profile.hasMilitaryService ? 'Yes, I have served in the military' : 'No, I have not served in the military';
        placeholders['{Organizations}'] = 
            profile.memberOfOrganizations ? 'Yes, I am a member of some organizations' : 'No, I am not a member of any organizations';
        break;

      case 'elegibilidad':
      case 'eligibility':
        placeholders['{YearsWithGC}'] = 
            _translateYearsWithGreenCard(profile.yearsWithGreenCard);
        placeholders['{IsEligible}'] = profile.isEligible ? 'Yes' : 'No';
        break;

      case 'juramento':
      case 'oath':
        placeholders['{WillingToTakeOath}'] = 
            profile.willingToTakeOath ? 'Yes, I am willing to take the Oath of Allegiance' : 'No';
        placeholders['{WillingToServe}'] = 
            profile.willingToServe ? 'Yes, I am willing to serve in the U.S. Armed Forces if required' : 'No';
        break;
    }

    return placeholders;
  }

  /// Rellena una plantilla con los valores del perfil
  String _fillTemplate(String template, Map<String, String> placeholders) {
    String result = template;

    // Ordenar por longitud descendente para evitar reemplazos parciales
    final sortedKeys = placeholders.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (var key in sortedKeys) {
      result = result.replaceAll(key, placeholders[key]!);
    }

    return result;
  }

  /// Traduce estado civil al inglés
  String _translateMaritalStatus(String status) {
    switch (status) {
      case 'Soltero(a) - nunca casado':
        return 'Single, never married';
      case 'Casado(a)':
        return 'Married';
      case 'Divorciado(a)':
        return 'Divorced';
      case 'Viudo(a)':
        return 'Widowed';
      case 'Matrimonio anulado':
        return 'Marriage annulled';
      default:
        return status;
    }
  }

  /// Traduce años con green card al inglés
  String _translateYearsWithGreenCard(String years) {
    switch (years) {
      case 'Menos de 3 años':
        return 'Less than 3 years';
      case '3-4 años':
        return '3-4 years';
      case '5 o más años':
        return '5 or more years';
      default:
        return years;
    }
  }

  /// Obtiene sugerencias de mejora para la respuesta del usuario
  List<String> getSuggestions(
    PersonalizedQuestionEntity personalizedQuestion,
    String userAnswer,
  ) {
    final suggestions = <String>[];

    // Comparar con la respuesta personalizada ideal
    final idealAnswer = personalizedQuestion.personalizedAnswer.toLowerCase();
    final userAnswerLower = userAnswer.toLowerCase();

    // Verificar si menciona información clave
    for (var entry in personalizedQuestion.placeholderValues.entries) {
      final key = entry.key;
      final value = entry.value.toLowerCase();

      if (idealAnswer.contains(value) && !userAnswerLower.contains(value)) {
        suggestions.add('Consider mentioning: "$value"');
      }
    }

    // Verificar vocabulario clave
    for (var vocab in personalizedQuestion.baseQuestion.keyVocabulary) {
      if (!userAnswerLower.contains(vocab.term.toLowerCase())) {
        suggestions.add('You might want to use the term: "${vocab.term}" (${vocab.translation})');
      }
    }

    return suggestions;
  }

  /// Calcula el porcentaje de similitud entre la respuesta del usuario y la ideal
  double calculateSimilarity(
    String userAnswer,
    String idealAnswer,
  ) {
    final userWords = userAnswer.toLowerCase().split(' ').where((w) => w.isNotEmpty).toSet();
    final idealWords = idealAnswer.toLowerCase().split(' ').where((w) => w.isNotEmpty).toSet();

    if (idealWords.isEmpty) return 0.0;

    final matchingWords = userWords.intersection(idealWords);
    return (matchingWords.length / idealWords.length) * 100;
  }
}