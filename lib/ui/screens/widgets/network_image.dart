import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:leafspec/services/fetch_image.dart';

Widget networkImageWidget(String imageUrl) {
  print('Image URL: $imageUrl');
  return FutureBuilder<Uint8List>(
    future: fetchImageBytes(imageUrl),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return Center(child: CircularProgressIndicator()); // Show loader
      } else if (snapshot.hasError) {
        return Center(
            child: Icon(Icons.error, color: Colors.red)); // Show error icon
      } else {
        return Image.memory(snapshot.data!,
            fit: BoxFit.cover); // Display the image
      }
    },
  );
}
