// lib/core/helpers/address_helper.dart

/// Helper para procesamiento y validación de direcciones de EE.UU.
/// 
/// Proporciona métodos estáticos para:
/// - Extraer código de estado (FL, CA, NY, etc.)
/// - Extraer ZIP code
/// - Validar formato de direcciones
/// - Normalizar direcciones
class AddressHelper {
  // Constructor privado para prevenir instanciación
  AddressHelper._();

  // ==========================================================================
  // CONSTANTES
  // ==========================================================================

  /// Lista de códigos de estado válidos (50 estados + DC + territorios)
  static const List<String> validStateCodes = [
    // Estados continentales
    'AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'FL', 'GA',
    'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD',
    'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ',
    'NM', 'NY', 'NC', 'ND', 'OH', 'OK', 'OR', 'PA', 'RI', 'SC',
    'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA', 'WV', 'WI', 'WY',
    // Distrito de Columbia
    'DC',
    // Territorios
    'PR', 'VI', 'GU', 'AS', 'MP',
  ];

  /// Mapa de códigos de estado a nombres completos
  static const Map<String, String> stateNames = {
    'AL': 'Alabama',
    'AK': 'Alaska',
    'AZ': 'Arizona',
    'AR': 'Arkansas',
    'CA': 'California',
    'CO': 'Colorado',
    'CT': 'Connecticut',
    'DE': 'Delaware',
    'FL': 'Florida',
    'GA': 'Georgia',
    'HI': 'Hawaii',
    'ID': 'Idaho',
    'IL': 'Illinois',
    'IN': 'Indiana',
    'IA': 'Iowa',
    'KS': 'Kansas',
    'KY': 'Kentucky',
    'LA': 'Louisiana',
    'ME': 'Maine',
    'MD': 'Maryland',
    'MA': 'Massachusetts',
    'MI': 'Michigan',
    'MN': 'Minnesota',
    'MS': 'Mississippi',
    'MO': 'Missouri',
    'MT': 'Montana',
    'NE': 'Nebraska',
    'NV': 'Nevada',
    'NH': 'New Hampshire',
    'NJ': 'New Jersey',
    'NM': 'New Mexico',
    'NY': 'New York',
    'NC': 'North Carolina',
    'ND': 'North Dakota',
    'OH': 'Ohio',
    'OK': 'Oklahoma',
    'OR': 'Oregon',
    'PA': 'Pennsylvania',
    'RI': 'Rhode Island',
    'SC': 'South Carolina',
    'SD': 'South Dakota',
    'TN': 'Tennessee',
    'TX': 'Texas',
    'UT': 'Utah',
    'VT': 'Vermont',
    'VA': 'Virginia',
    'WA': 'Washington',
    'WV': 'West Virginia',
    'WI': 'Wisconsin',
    'WY': 'Wyoming',
    'DC': 'District of Columbia',
    'PR': 'Puerto Rico',
    'VI': 'Virgin Islands',
    'GU': 'Guam',
    'AS': 'American Samoa',
    'MP': 'Northern Mariana Islands',
  };

  // ==========================================================================
  // EXTRACCIÓN DE DATOS
  // ==========================================================================

  /// Extrae el código de estado de una dirección completa
  /// 
  /// Ejemplos:
  /// ```dart
  /// extractStateCode("1750 West 46th Street, Hialeah, FL, USA") // "FL"
  /// extractStateCode("123 Main St, New York, NY 10001") // "NY"
  /// extractStateCode("456 Oak Ave, Los Angeles, California 90001") // "CA"
  /// extractStateCode("Invalid address") // null
  /// ```
  /// 
  /// Retorna el código de estado en mayúsculas o null si no se encuentra
  static String? extractStateCode(String fullAddress) {
    if (fullAddress.isEmpty) return null;

    // Normalizar: convertir a mayúsculas para búsqueda
    final normalized = fullAddress.toUpperCase();

    // ESTRATEGIA 1: Buscar patrón ", XX, " o ", XX " 
    // donde XX es un código de estado válido
    final regexWithCommas = RegExp(r',\s*([A-Z]{2})\s*[,\s]');
    final matchWithCommas = regexWithCommas.firstMatch(normalized);
    
    if (matchWithCommas != null) {
      final code = matchWithCommas.group(1);
      if (code != null && validStateCodes.contains(code)) {
        return code;
      }
    }

    // ESTRATEGIA 2: Buscar código de estado seguido de ZIP code
    // Ejemplo: "FL 33012" o "CA 90001"
    final regexWithZip = RegExp(r'\b([A-Z]{2})\s+\d{5}\b');
    final matchWithZip = regexWithZip.firstMatch(normalized);
    
    if (matchWithZip != null) {
      final code = matchWithZip.group(1);
      if (code != null && validStateCodes.contains(code)) {
        return code;
      }
    }

    // ESTRATEGIA 3: Buscar en palabras individuales
    // Útil para formatos como "New York NY 10001"
    final words = normalized.split(RegExp(r'[,\s]+'));
    for (final word in words) {
      final trimmed = word.trim();
      if (trimmed.length == 2 && validStateCodes.contains(trimmed)) {
        return trimmed;
      }
    }

    // ESTRATEGIA 4: Buscar nombre completo del estado y convertir a código
    for (final entry in stateNames.entries) {
      if (normalized.contains(entry.value.toUpperCase())) {
        return entry.key;
      }
    }

    return null;
  }

  /// Extrae el ZIP code de una dirección completa
  /// 
  /// Soporta formatos:
  /// - ZIP de 5 dígitos: "12345"
  /// - ZIP+4: "12345-6789" (retorna solo los 5 primeros)
  /// 
  /// Ejemplos:
  /// ```dart
  /// extractZipCode("123 Main St, City, ST 12345") // "12345"
  /// extractZipCode("456 Oak Ave, City, ST 12345-6789") // "12345"
  /// extractZipCode("No zip here") // null
  /// ```
  static String? extractZipCode(String fullAddress) {
    if (fullAddress.isEmpty) return null;

    // Buscar ZIP de 5 dígitos
    final zipRegex = RegExp(r'\b\d{5}\b');
    final match = zipRegex.firstMatch(fullAddress);
    
    if (match != null) {
      return match.group(0);
    }

    // Buscar ZIP+4 y extraer solo los primeros 5
    final zipPlusFourRegex = RegExp(r'\b(\d{5})-\d{4}\b');
    final matchExtended = zipPlusFourRegex.firstMatch(fullAddress);
    
    if (matchExtended != null) {
      return matchExtended.group(1);
    }

    return null;
  }

  /// Extrae ciudad de una dirección (mejor esfuerzo)
  /// 
  /// Nota: Este método hace su mejor intento pero puede no ser 100% preciso
  /// debido a la variabilidad en formatos de dirección.
  /// 
  /// Ejemplo:
  /// ```dart
  /// extractCity("123 Main St, Miami, FL 33012") // "Miami"
  /// ```
  static String? extractCity(String fullAddress) {
    if (fullAddress.isEmpty) return null;

    // Formato común: "Street, City, State ZIP"
    final parts = fullAddress.split(',').map((e) => e.trim()).toList();
    
    if (parts.length >= 2) {
      // La ciudad suele estar en la segunda posición
      return parts[parts.length - 2].trim();
    }

    return null;
  }

  // ==========================================================================
  // VALIDACIÓN
  // ==========================================================================

  /// Valida si una dirección tiene el formato mínimo requerido
  /// 
  /// Requisitos:
  /// - Debe contener al menos 10 caracteres
  /// - Debe contener un código de estado válido
  /// - Debe contener un ZIP code válido
  /// 
  /// Retorna ValidationResult con isValid y mensaje de error si aplica
  static AddressValidationResult validateAddress(String fullAddress) {
    // Validar longitud mínima
    if (fullAddress.isEmpty) {
      return AddressValidationResult(
        isValid: false,
        errorMessage: 'La dirección no puede estar vacía',
      );
    }

    if (fullAddress.length < 10) {
      return AddressValidationResult(
        isValid: false,
        errorMessage: 'La dirección es demasiado corta',
      );
    }

    // Validar que contenga un código de estado
    final stateCode = extractStateCode(fullAddress);
    if (stateCode == null) {
      return AddressValidationResult(
        isValid: false,
        errorMessage: 'La dirección debe incluir un código de estado válido (ej: FL, CA, NY)',
      );
    }

    // Validar que contenga un ZIP code
    final zipCode = extractZipCode(fullAddress);
    if (zipCode == null) {
      return AddressValidationResult(
        isValid: false,
        errorMessage: 'La dirección debe incluir un ZIP code válido de 5 dígitos',
      );
    }

    // Validar que contenga comas (indicador de formato estructurado)
    if (!fullAddress.contains(',')) {
      return AddressValidationResult(
        isValid: false,
        errorMessage: 'La dirección debe estar en formato completo (ej: Calle, Ciudad, Estado ZIP)',
      );
    }

    return AddressValidationResult(
      isValid: true,
      stateCode: stateCode,
      zipCode: zipCode,
    );
  }

  /// Valida si un código de estado es válido
  static bool isValidStateCode(String? stateCode) {
    if (stateCode == null || stateCode.isEmpty) return false;
    return validStateCodes.contains(stateCode.toUpperCase());
  }

  /// Valida si un ZIP code tiene formato válido (5 dígitos)
  static bool isValidZipCode(String? zipCode) {
    if (zipCode == null || zipCode.isEmpty) return false;
    return RegExp(r'^\d{5}$').hasMatch(zipCode);
  }

  // ==========================================================================
  // NORMALIZACIÓN
  // ==========================================================================

  /// Normaliza una dirección a formato estándar
  /// 
  /// - Capitaliza correctamente
  /// - Elimina espacios extra
  /// - Asegura formato consistente
  /// 
  /// Ejemplo:
  /// ```dart
  /// normalizeAddress("  123  main   st, miami,  fl  33012  ")
  /// // "123 Main St, Miami, FL 33012"
  /// ```
  static String normalizeAddress(String address) {
    if (address.isEmpty) return address;

    // Eliminar espacios múltiples
    String normalized = address.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Capitalizar primera letra de cada palabra
    normalized = normalized.split(' ').map((word) {
      if (word.isEmpty) return word;
      
      // No capitalizar códigos de estado en minúscula
      if (word.length == 2 && validStateCodes.contains(word.toUpperCase())) {
        return word.toUpperCase();
      }
      
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');

    // Asegurar espacios correctos después de comas
    normalized = normalized.replaceAll(RegExp(r',\s*'), ', ');

    return normalized;
  }

  // ==========================================================================
  // GETTERS DE INFORMACIÓN
  // ==========================================================================

  /// Obtiene el nombre completo del estado desde su código
  /// 
  /// Ejemplo:
  /// ```dart
  /// getStateName("FL") // "Florida"
  /// getStateName("XX") // null
  /// ```
  static String? getStateName(String? stateCode) {
    if (stateCode == null || stateCode.isEmpty) return null;
    return stateNames[stateCode.toUpperCase()];
  }

  /// Obtiene el código de estado desde el nombre completo
  /// 
  /// Ejemplo:
  /// ```dart
  /// getStateCode("Florida") // "FL"
  /// getStateCode("florida") // "FL" (case-insensitive)
  /// getStateCode("Invalid") // null
  /// ```
  static String? getStateCode(String stateName) {
    if (stateName.isEmpty) return null;
    
    final normalized = stateName.trim().toLowerCase();
    
    for (final entry in stateNames.entries) {
      if (entry.value.toLowerCase() == normalized) {
        return entry.key;
      }
    }
    
    return null;
  }

  /// Retorna una lista de todos los códigos de estado válidos
  static List<String> getAllStateCodes() => List.unmodifiable(validStateCodes);

  /// Retorna un mapa de todos los estados (código -> nombre)
  static Map<String, String> getAllStateNames() => Map.unmodifiable(stateNames);
}

// ============================================================================
// CLASES DE RESULTADO
// ============================================================================

/// Resultado de validación de dirección
class AddressValidationResult {
  final bool isValid;
  final String? errorMessage;
  final String? stateCode;
  final String? zipCode;

  const AddressValidationResult({
    required this.isValid,
    this.errorMessage,
    this.stateCode,
    this.zipCode,
  });

  @override
  String toString() {
    if (isValid) {
      return 'AddressValidationResult(valid: true, state: $stateCode, zip: $zipCode)';
    } else {
      return 'AddressValidationResult(valid: false, error: $errorMessage)';
    }
  }
}

/// Datos estructurados extraídos de una dirección
class ParsedAddress {
  final String? streetAddress;
  final String? city;
  final String? stateCode;
  final String? stateName;
  final String? zipCode;
  final String originalAddress;

  const ParsedAddress({
    this.streetAddress,
    this.city,
    this.stateCode,
    this.stateName,
    this.zipCode,
    required this.originalAddress,
  });

  /// Factory para parsear una dirección completa
  factory ParsedAddress.parse(String fullAddress) {
    final stateCode = AddressHelper.extractStateCode(fullAddress);
    
    return ParsedAddress(
      city: AddressHelper.extractCity(fullAddress),
      stateCode: stateCode,
      stateName: stateCode != null ? AddressHelper.getStateName(stateCode) : null,
      zipCode: AddressHelper.extractZipCode(fullAddress),
      originalAddress: fullAddress,
    );
  }

  /// Indica si la dirección fue parseada exitosamente
  bool get isValid => stateCode != null && zipCode != null;

  @override
  String toString() {
    return 'ParsedAddress(city: $city, state: $stateCode, zip: $zipCode)';
  }
}