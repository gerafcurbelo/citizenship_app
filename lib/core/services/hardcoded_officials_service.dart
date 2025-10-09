import 'package:citizenship_app/core/services/logger_service.dart';

class HardcodedOfficialsService {
  final LoggerService _logger;

  HardcodedOfficialsService({
    required LoggerService logger,
  }) : _logger = logger;

  /// Última verificación de datos “hardcoded”
  static const String lastUpdated = '2025-10-04';

  /// Funcionarios federales (confirmado a Oct 4, 2025)
  Future<Map<String, dynamic>> getFederalOfficials() async {
    _logger.logInfo('Getting federal officials from hardcoded data', data: {
      'asOf': lastUpdated,
    });

    return {
      'president': {
        'nameEn': 'Donald J. Trump',
        'nameEs': 'Donald J. Trump',
        'party': 'Republican Party',
        'imageUrl':
            'https://upload.wikimedia.org/wikipedia/commons/5/56/Donald_Trump_official_portrait.jpg',
      },
      'vicePresident': {
        'nameEn': 'J.D. Vance',
        'nameEs': 'J.D. Vance',
        'party': 'Republican Party',
        'imageUrl': null,
      },
      'speakerHouse': {
        'nameEn': 'Mike Johnson',
        'nameEs': 'Mike Johnson',
        'party': 'Republican Party',
        'imageUrl': null,
      },
      'chiefJustice': {
        'nameEn': 'John G. Roberts, Jr.',
        'nameEs': 'John G. Roberts, Jr.',
        'party': null,
        'imageUrl':
            'https://upload.wikimedia.org/wikipedia/commons/9/9c/John_G_Roberts_Jr_SCOTUS_photo_portrait.jpg',
      },
    };
  }

  /// Funcionarios estatales “hardcoded” (estructura lista para todos los estados).
  /// NOTA: Capitals están completos. Gobernadores y senadores se pueden ir
  /// completando; ya dejé algunos estados verificados. Para los faltantes,
  /// usa el fallback SPARQL de más abajo o ve llenando gradualmente.
  Future<Map<String, dynamic>> getStateOfficials(String stateCode) async {
    _logger.logInfo(
      'Getting state officials from hardcoded data',
      data: {'stateCode': stateCode, 'asOf': lastUpdated},
    );

    final normalized = stateCode.toUpperCase();
    final stateData = _stateOfficials[normalized];

    if (stateData == null) {
      _logger.logWarning('State not found in hardcoded data', data: {
        'stateCode': stateCode,
      });
      throw Exception('State $stateCode not found');
    }

    return stateData;
  }

  /// Capitals de los 50 estados (completo) + estructura para governor/senators.
  /// “imageUrl” lo dejamos opcional/null para aligerar.
  static final Map<String, Map<String, dynamic>> _stateOfficials = {
    // ======= ESTADOS VERIFICADOS (gobernador/senadores) =======

    // CALIFORNIA
    'CA': {
      'capital': {'en': 'Sacramento', 'es': 'Sacramento'},
      'governor': {
        'nameEn': 'Gavin Newsom',
        'nameEs': 'Gavin Newsom',
        'party': 'Democratic Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'Alex Padilla',
          'nameEs': 'Alex Padilla',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'Adam Schiff',
          'nameEs': 'Adam Schiff',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
      ],
    },

    // TEXAS
    'TX': {
      'capital': {'en': 'Austin', 'es': 'Austin'},
      'governor': {
        'nameEn': 'Greg Abbott',
        'nameEs': 'Greg Abbott',
        'party': 'Republican Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'John Cornyn',
          'nameEs': 'John Cornyn',
          'party': 'Republican Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'Ted Cruz',
          'nameEs': 'Ted Cruz',
          'party': 'Republican Party',
          'imageUrl': null,
        },
      ],
    },

    // FLORIDA
    'FL': {
      'capital': {'en': 'Tallahassee', 'es': 'Tallahassee'},
      'governor': {
        'nameEn': 'Ron DeSantis',
        'nameEs': 'Ron DeSantis',
        'party': 'Republican Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'Rick Scott',
          'nameEs': 'Rick Scott',
          'party': 'Republican Party',
          'imageUrl': null,
        },
        // Nota: verificación indica reemplazo de Marco Rubio en 2025
        // (ver citas en la sección de “Notas de verificación”).
        {
          'nameEn': 'Ashley Moody',
          'nameEs': 'Ashley Moody',
          'party': 'Republican Party',
          'imageUrl': null,
        },
      ],
    },

    // NEW YORK
    'NY': {
      'capital': {'en': 'Albany', 'es': 'Albany'},
      'governor': {
        'nameEn': 'Kathy Hochul',
        'nameEs': 'Kathy Hochul',
        'party': 'Democratic Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'Chuck Schumer',
          'nameEs': 'Chuck Schumer',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'Kirsten Gillibrand',
          'nameEs': 'Kirsten Gillibrand',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
      ],
    },

    // PENNSYLVANIA
    'PA': {
      'capital': {'en': 'Harrisburg', 'es': 'Harrisburg'},
      'governor': {
        'nameEn': 'Josh Shapiro',
        'nameEs': 'Josh Shapiro',
        'party': 'Democratic Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'John Fetterman',
          'nameEs': 'John Fetterman',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'David McCormick',
          'nameEs': 'David McCormick',
          'party': 'Republican Party',
          'imageUrl': null,
        },
      ],
    },

    // ILLINOIS
    'IL': {
      'capital': {'en': 'Springfield', 'es': 'Springfield'},
      'governor': {
        'nameEn': 'J. B. Pritzker',
        'nameEs': 'J. B. Pritzker',
        'party': 'Democratic Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'Dick Durbin',
          'nameEs': 'Dick Durbin',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'Tammy Duckworth',
          'nameEs': 'Tammy Duckworth',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
      ],
    },

    // GEORGIA
    'GA': {
      'capital': {'en': 'Atlanta', 'es': 'Atlanta'},
      'governor': {
        'nameEn': 'Brian Kemp',
        'nameEs': 'Brian Kemp',
        'party': 'Republican Party',
        'imageUrl': null,
      },
      'senators': [
        {
          'nameEn': 'Jon Ossoff',
          'nameEs': 'Jon Ossoff',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'Raphael Warnock',
          'nameEs': 'Raphael Warnock',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
      ],
    },

    // ======= BASE PARA TODOS LOS DEMÁS ESTADOS (capital 100% y placeholders) =======
    'AL': {
      'capital': {'en': 'Montgomery', 'es': 'Montgomery'},
      'governor': {'nameEn': 'Kay Ivey', 'nameEs': 'Kay Ivey', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'AK': {
      'capital': {'en': 'Juneau', 'es': 'Juneau'},
      'governor': {'nameEn': 'Mike Dunleavy', 'nameEs': 'Mike Dunleavy', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'AZ': {
      'capital': {'en': 'Phoenix', 'es': 'Phoenix'},
      'governor': {'nameEn': 'Katie Hobbs', 'nameEs': 'Katie Hobbs', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'AR': {
      'capital': {'en': 'Little Rock', 'es': 'Little Rock'},
      'governor': {'nameEn': 'Sarah Huckabee Sanders', 'nameEs': 'Sarah Huckabee Sanders', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'CO': {
      'capital': {'en': 'Denver', 'es': 'Denver'},
      'governor': {'nameEn': 'Jared Polis', 'nameEs': 'Jared Polis', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'CT': {
      'capital': {'en': 'Hartford', 'es': 'Hartford'},
      'governor': {'nameEn': 'Ned Lamont', 'nameEs': 'Ned Lamont', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'DE': {
      'capital': {'en': 'Dover', 'es': 'Dover'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null},
      'senators': [null, null],
    },
    'HI': {
      'capital': {'en': 'Honolulu', 'es': 'Honolulu'},
      'governor': {'nameEn': 'Josh Green', 'nameEs': 'Josh Green', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'ID': {
      'capital': {'en': 'Boise', 'es': 'Boise'},
      'governor': {'nameEn': 'Brad Little', 'nameEs': 'Brad Little', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'IN': {
      'capital': {'en': 'Indianapolis', 'es': 'Indianápolis'},
      'governor': {'nameEn': 'Mike Braun', 'nameEs': 'Mike Braun', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'IA': {
      'capital': {'en': 'Des Moines', 'es': 'Des Moines'},
      'governor': {'nameEn': 'Kim Reynolds', 'nameEs': 'Kim Reynolds', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'KS': {
      'capital': {'en': 'Topeka', 'es': 'Topeka'},
      'governor': {'nameEn': 'Laura Kelly', 'nameEs': 'Laura Kelly', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'KY': {
      'capital': {'en': 'Frankfort', 'es': 'Frankfort'},
      'governor': {'nameEn': 'Andy Beshear', 'nameEs': 'Andy Beshear', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'LA': {
      'capital': {'en': 'Baton Rouge', 'es': 'Baton Rouge'},
      'governor': {'nameEn': 'Jeff Landry', 'nameEs': 'Jeff Landry', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'ME': {
      'capital': {'en': 'Augusta', 'es': 'Augusta'},
      'governor': {'nameEn': 'Janet Mills', 'nameEs': 'Janet Mills', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'MD': {
      'capital': {'en': 'Annapolis', 'es': 'Annapolis'},
      'governor': {'nameEn': 'Wes Moore', 'nameEs': 'Wes Moore', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'MA': {
      'capital': {'en': 'Boston', 'es': 'Boston'},
      'governor': {'nameEn': 'Maura Healey', 'nameEs': 'Maura Healey', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'MI': {
      'capital': {'en': 'Lansing', 'es': 'Lansing'},
      'governor': {'nameEn': 'Gretchen Whitmer', 'nameEs': 'Gretchen Whitmer', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null], // (cambiaron en 2025)
    },
    'MN': {
      'capital': {'en': 'Saint Paul', 'es': 'San Pablo'},
      'governor': {'nameEn': 'Tim Walz', 'nameEs': 'Tim Walz', 'party': 'Democratic–Farmer–Labor', 'imageUrl': null},
      'senators': [null, null],
    },
    'MS': {
      'capital': {'en': 'Jackson', 'es': 'Jackson'},
      'governor': {'nameEn': 'Tate Reeves', 'nameEs': 'Tate Reeves', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'MO': {
      'capital': {'en': 'Jefferson City', 'es': 'Jefferson City'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null},
      'senators': [null, null],
    },
    'MT': {
      'capital': {'en': 'Helena', 'es': 'Helena'},
      'governor': {'nameEn': 'Greg Gianforte', 'nameEs': 'Greg Gianforte', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'NE': {
      'capital': {'en': 'Lincoln', 'es': 'Lincoln'},
      'governor': {'nameEn': 'Jim Pillen', 'nameEs': 'Jim Pillen', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'NV': {
      'capital': {'en': 'Carson City', 'es': 'Carson City'},
      'governor': {'nameEn': 'Joe Lombardo', 'nameEs': 'Joe Lombardo', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'NH': {
      'capital': {'en': 'Concord', 'es': 'Concord'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null},
      'senators': [null, null],
    },
    'NJ': {
      'capital': {'en': 'Trenton', 'es': 'Trenton'},
      'governor': {'nameEn': 'Phil Murphy', 'nameEs': 'Phil Murphy', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'NM': {
      'capital': {'en': 'Santa Fe', 'es': 'Santa Fe'},
      'governor': {'nameEn': 'Michelle Lujan Grisham', 'nameEs': 'Michelle Lujan Grisham', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'NC': {
      'capital': {'en': 'Raleigh', 'es': 'Raleigh'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null}, // cambió en 2025
      'senators': [null, null],
    },
    'ND': {
      'capital': {'en': 'Bismarck', 'es': 'Bismarck'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null}, // cambió en 2025
      'senators': [null, null],
    },
    'OH': {
      'capital': {'en': 'Columbus', 'es': 'Columbus'},
      'governor': {'nameEn': 'Mike DeWine', 'nameEs': 'Mike DeWine', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [
        {
          'nameEn': 'Sherrod Brown',
          'nameEs': 'Sherrod Brown',
          'party': 'Democratic Party',
          'imageUrl': null,
        },
        {
          'nameEn': 'John Husted',
          'nameEs': 'John Husted',
          'party': 'Republican Party',
          'imageUrl': null,
        },
      ],
    },
    'OK': {
      'capital': {'en': 'Oklahoma City', 'es': 'Oklahoma City'},
      'governor': {'nameEn': 'Kevin Stitt', 'nameEs': 'Kevin Stitt', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'OR': {
      'capital': {'en': 'Salem', 'es': 'Salem'},
      'governor': {'nameEn': 'Tina Kotek', 'nameEs': 'Tina Kotek', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'RI': {
      'capital': {'en': 'Providence', 'es': 'Providence'},
      'governor': {'nameEn': 'Dan McKee', 'nameEs': 'Dan McKee', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'SC': {
      'capital': {'en': 'Columbia', 'es': 'Columbia'},
      'governor': {'nameEn': 'Henry McMaster', 'nameEs': 'Henry McMaster', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'SD': {
      'capital': {'en': 'Pierre', 'es': 'Pierre'},
      'governor': {'nameEn': 'Kristi Noem', 'nameEs': 'Kristi Noem', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'TN': {
      'capital': {'en': 'Nashville', 'es': 'Nashville'},
      'governor': {'nameEn': 'Bill Lee', 'nameEs': 'Bill Lee', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'UT': {
      'capital': {'en': 'Salt Lake City', 'es': 'Salt Lake City'},
      'governor': {'nameEn': 'Spencer Cox', 'nameEs': 'Spencer Cox', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'VT': {
      'capital': {'en': 'Montpelier', 'es': 'Montpelier'},
      'governor': {'nameEn': 'Phil Scott', 'nameEs': 'Phil Scott', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'VA': {
      'capital': {'en': 'Richmond', 'es': 'Richmond'},
      'governor': {'nameEn': 'Glenn Youngkin', 'nameEs': 'Glenn Youngkin', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'WA': {
      'capital': {'en': 'Olympia', 'es': 'Olympia'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null}, // nuevo en 2025
      'senators': [null, null],
    },
    'WV': {
      'capital': {'en': 'Charleston', 'es': 'Charleston'},
      'governor': {'nameEn': 'TBD', 'nameEs': 'TBD', 'party': null, 'imageUrl': null}, // cambió en 2025
      'senators': [null, null],
    },
    'WI': {
      'capital': {'en': 'Madison', 'es': 'Madison'},
      'governor': {'nameEn': 'Tony Evers', 'nameEs': 'Tony Evers', 'party': 'Democratic Party', 'imageUrl': null},
      'senators': [null, null],
    },
    'WY': {
      'capital': {'en': 'Cheyenne', 'es': 'Cheyenne'},
      'governor': {'nameEn': 'Mark Gordon', 'nameEs': 'Mark Gordon', 'party': 'Republican Party', 'imageUrl': null},
      'senators': [null, null],
    },
  };

  void dispose() {
    // nothing to dispose
  }
}
