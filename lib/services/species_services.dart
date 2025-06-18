import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:leafspec/constants.dart';
import 'package:leafspec/models/species.dart';
import 'package:leafspec/services/user_store.dart';

class SpeciesService {
  Future<List<dynamic>> getAllSpecies() async {
    var url = Uri.parse('${Constants.ip}/get_all_species');
    try {
      final response = await http.get(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> species = json.decode(response.body);
        print('Species Data ervice: $species');
        return species;
      } else {
        throw Exception('Failed to load species: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching species: $e');
    }
  }
}

class SpeciesStore {
  static final SpeciesStore _instance = SpeciesStore._internal();

  factory SpeciesStore() => _instance;

  SpeciesStore._internal();

  List<Species> speciesData = [];
  List<Species> limitedSpeciesList = [];
  List<Species> recommendedSpecies = [];
  bool isLoading = true;

  Future<void> loadSpecies() async {
    try {
      isLoading = true;
      List species = await SpeciesService().getAllSpecies();

      speciesData = species.map((specie) => Species.fromJson(specie)).toList();
      limitedSpeciesList = speciesData.skip(speciesData.length - 5).toList();
      recommendedSpecies = speciesData.take(10).toList();

      isLoading = false;
    } catch (e) {
      print('Error loading species: $e');
      isLoading = false;
    }
  }

  void setFavorited() {
    List<Species> travelList = SpeciesStore().speciesData;
    UserStore().user.favorites.forEach((element) {
      travelList.forEach((plant) {
        if (element == plant.scientificName) {
          plant.isFavorated = true;
        }
      });
    });

    speciesData = travelList;
  }

  Species getSpeciesByName(String name) {
    List<Species> speciesList = SpeciesStore().speciesData;
    
    // Convert search term to lowercase for case-insensitive matching
    String searchTerm = name.toLowerCase();
    
    // First try to find an exact match
    try {
      return speciesList.firstWhere(
        (species) => 
          species.scientificName.toLowerCase() == searchTerm || 
          species.commonName.toLowerCase() == searchTerm,
      );
    } catch (_) {
      // If no exact match, look for partial matches
      try {
        return speciesList.firstWhere(
          (species) => 
            species.scientificName.toLowerCase().contains(searchTerm) || 
            species.commonName.toLowerCase().contains(searchTerm),
        );
      } catch (_) {
        // If still no match, try for "sounds like" or approximate matches
        // This is a simple implementation - you might want a more sophisticated
        // fuzzy matching algorithm depending on your needs
        try {
          return speciesList.firstWhere(
            (species) => 
              _isApproximateMatch(species.scientificName.toLowerCase(), searchTerm) || 
              _isApproximateMatch(species.commonName.toLowerCase(), searchTerm),
          );
        } catch (_) {
          return Species.empty();
        }
      }
    }
  }

// Helper function to determine if strings approximately match
  bool _isApproximateMatch(String source, String target) {
    // Simple implementation: check if at least half of the characters match
    if (source.isEmpty || target.isEmpty) return false;
    
    // If target is very short (1-2 chars), require it to be a substring
    if (target.length <= 2) return source.contains(target);
    
    // Count matching characters
    int matchingChars = 0;
    for (int i = 0; i < target.length && i < source.length; i++) {
      if (source.contains(target[i])) matchingChars++;
    }
    
    // Consider it a match if at least 60% of characters match
    return matchingChars / target.length >= 0.6;
  }
}
