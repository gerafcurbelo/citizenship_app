// lib/core/helpers/address_helper.dart

class AddressHelper {
  /// Extrae el código de estado de una dirección completa
  /// Ejemplo: "1750 West 46th Street, Hialeah, FL, USA" → "FL"
  static String? extractStateCode(String fullAddress) {
    // Lista de códigos de estado válidos
    const stateCodes = [
      'AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'FL', 'GA',
      'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD',
      'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ',
      'NM', 'NY', 'NC', 'ND', 'OH', 'OK', 'OR', 'PA', 'RI', 'SC',
      'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA', 'WV', 'WI', 'WY',
      'DC', 'PR', 'VI', 'GU', 'AS', 'MP'
    ];

    // Buscar patrón: ", XX, " o ", XX " donde XX es un código de estado
    final regex = RegExp(r',\s*([A-Z]{2})\s*[,\s]', caseSensitive: true);
    final match = regex.firstMatch(fullAddress);
    
    if (match != null) {
      final code = match.group(1);
      if (code != null && stateCodes.contains(code)) {
        return code;
      }
    }

    // Fallback: buscar cualquier código de 2 letras válido
    final words = fullAddress.split(RegExp(r'[,\s]+'));
    for (final word in words) {
      if (word.length == 2 && stateCodes.contains(word.toUpperCase())) {
        return word.toUpperCase();
      }
    }

    return null;
  }

  /// Obtiene el nombre completo del estado desde su código
  static String? getStateName(String stateCode) {
    const stateNames = {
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
    };
    return stateNames[stateCode];
  }
}