import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:leafspec/constants.dart';
import 'package:leafspec/models/user.dart';

class UserStore {
  static final UserStore _instance = UserStore._internal();

  factory UserStore() => _instance;

  UserStore._internal();

  User user = User(
    id: '',
    name: '',
    email: '',
    password: '',
    profilePic: Image(image: ExactAssetImage('assets/images/profile.jpg')),
    favorites: [],
  );

  User getUser() {
    return user;
  }

  void setUser(User user) {
    this.user = user;
  }

  void updateFavorites(String scientificName, bool isFavourite) {
    print("updating favorites ${scientificName} ${isFavourite}");
    if (isFavourite) {
      addFavourite(scientificName);
    } else {
      removeFavourite(scientificName);
    }
  }

  void addFavourite(String species) {
    List<String> favorites = user.favorites;
    favorites.add(species);
    user.favorites = favorites;

    updateFavoriteRequest(favorites);
  }

  void removeFavourite(String species) {
    print("before:  ${user.favorites}");
    List<String> favorites = user.favorites;
    favorites.remove(species);
    user.favorites = favorites;
    print("after:  ${user.favorites}");

    updateFavoriteRequest(favorites);
  }

  void updateFavoriteRequest(List<String> favorites) {
    var url = Uri.parse('${Constants.ip}/add_favourite');

    http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        'userEmail': user.email,
        'favorites': jsonEncode(favorites),
      }),
    );
  }
}
