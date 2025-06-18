import 'package:flutter/material.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String password;
  final Image profilePic;
  List<String> favorites;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.profilePic,
    this.favorites = const [],
  });

  // factory user.fromJson(Map<String, dynamic> json) {
  //   return user(
  //     name: json['name'],
  //     email: json['email'],
  //     password: json['password'],
  //     profilePic: json['profilePic'],
  //     favorites: json['favorites'],
  //   );
  // }

  // Map<String, dynamic> toJson() {
  //   return {
  //     'name': name,
  //     'email': email,
  //     'password': password,
  //     'profilePic': profilePic,
  //     'favorites': favorites,
  //   };
  // }

  // static saveFavourite(String plantId) {
  //   List<String> favorites = user().favorites;
  //   favorites.add(plantId);
  //   user().favorites = favorites;
  // }
}
