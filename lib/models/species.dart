import 'package:leafspec/services/species_services.dart';
import 'package:leafspec/services/user_store.dart';

class Species {
  //final int id;
  bool isFavorated;
  final String commonName;
  final String scientificName;
  final String family;
  final List<String> origin;
  final String type;
  final Dimension dimension;
  final String cycle;
  final List<String> propagation;
  final HardinessZone hardiness;
  final String watering;
  final List<String> sunlight;
  final List<String> soil;
  final String growthRate;
  final bool droughtTolerant;
  final String maintenance;
  final List<String> leafColor;
  final Flower flower;
  final List<String> pruningMonths;
  final bool medicinal;
  final String description;
  final List<String> pests;
  final Tolerances tolerances;
  final Images images;

  Species({
    //required this.id,
    required this.isFavorated,
    required this.commonName,
    required this.scientificName,
    required this.family,
    required this.origin,
    required this.type,
    required this.dimension,
    required this.cycle,
    required this.propagation,
    required this.hardiness,
    required this.watering,
    required this.sunlight,
    required this.soil,
    required this.growthRate,
    required this.droughtTolerant,
    required this.maintenance,
    required this.leafColor,
    required this.flower,
    required this.pruningMonths,
    required this.medicinal,
    required this.description,
    required this.pests,
    required this.tolerances,
    required this.images,
  });

  factory Species.fromJson(Map<String, dynamic> json) {
    return Species(
      //id: json['id'],
      isFavorated: false,
      commonName: json['common_name'],
      scientificName: json['scientific_name'],
      family: json['family'],
      origin: List<String>.from(json['origin']),
      type: json['type'],
      dimension: Dimension.fromJson(json['dimension']),
      cycle: json['cycle'],
      propagation: List<String>.from(json['propagation']),
      hardiness: HardinessZone.fromJson(json['hardiness']),
      watering: json['watering'],
      sunlight: List<String>.from(json['sunlight']),
      soil: List<String>.from(json['soil']),
      growthRate: json['growth_rate'],
      droughtTolerant: json['drought_tolerant'],
      maintenance: json['maintenance'],
      leafColor: List<String>.from(json['leaf_color']),
      flower: Flower.fromJson(json['flower']),
      pruningMonths: List<String>.from(json['pruning_months']),
      medicinal: json['medicinal'],
      description: json['description'],
      pests: List<String>.from(json['pests']),
      tolerances: Tolerances.fromJson(json['tolerances']),
      images: Images.fromJson(json['images']),
    );
  }

  static Future<List> getAllSpecies() async {
    List speciesList = [];
    List species = await SpeciesService().getAllSpecies();
    print('Species Data model: $species');
    for (var specie in species) {
      speciesList.add(Species.fromJson(specie));
    }
    print('Species Data list: $speciesList');
    return speciesList;
  }

  static List<Species> getFavoritedPlants() {
    List<Species> travelList = SpeciesStore().speciesData;
    UserStore().user.favorites.forEach((element) {
      travelList.forEach((plant) {
        if (element == plant.scientificName) {
          plant.isFavorated = true;
        }
      });
    });
    return travelList.where((element) => element.isFavorated == true).toList();
  }

  static Species empty() {
    return Species(
      isFavorated: false,
      commonName: '',
      scientificName: '',
      family: '',
      origin: [],
      type: '',
      dimension: Dimension(minValue: '', maxValue: '', unit: ''),
      cycle: '',
      propagation: [],
      hardiness: HardinessZone(min: '', max: ''),
      watering: '',
      sunlight: [],
      soil: [],
      growthRate: '',
      droughtTolerant: false,
      maintenance: '',
      leafColor: [],
      flower: Flower(color: '', bloomingSeason: ''),
      pruningMonths: [],
      medicinal: false,
      description: '',
      pests: [],
      tolerances: Tolerances(saltTolerant: false, invasive: false, indoor: false),
      images: Images(thumbnail: '', full: ''),
    );
  }
}

class Dimension {
  final String minValue;
  final String maxValue;
  final String unit;

  Dimension({
    required this.minValue,
    required this.maxValue,
    required this.unit,
  });

  factory Dimension.fromJson(Map<String, dynamic> json) {
    return Dimension(
      minValue: json['min_value'].toString(),
      maxValue: json['max_value'].toString(),
      unit: json['unit'],
    );
  }
}

class HardinessZone {
  final String min;
  final String max;

  HardinessZone({required this.min, required this.max});

  factory HardinessZone.fromJson(Map<String, dynamic> json) {
    return HardinessZone(
      min: json['min'].toString(),
      max: json['max'].toString(),
    );
  }
}

class Flower {
  final String color;
  final String bloomingSeason;

  Flower({
    required this.color,
    required this.bloomingSeason,
  });

  factory Flower.fromJson(Map<String, dynamic> json) {
    return Flower(
      color: json['color'],
      bloomingSeason: json['blooming_season'],
    );
  }
}

class Tolerances {
  final bool saltTolerant;
  final bool invasive;
  final bool indoor;

  Tolerances({
    required this.saltTolerant,
    required this.invasive,
    required this.indoor,
  });

  factory Tolerances.fromJson(Map<String, dynamic> json) {
    return Tolerances(
      saltTolerant: json['salt_tolerant'],
      invasive: json['invasive'],
      indoor: json['indoor'],
    );
  }
}

class Images {
  final String thumbnail;
  final String full;

  Images({
    required this.thumbnail,
    required this.full,
  });

  factory Images.fromJson(Map<String, dynamic> json) {
    return Images(
      thumbnail: json['default']['thumbnail'],
      full: json['default']['full'],
    );
  }
}
