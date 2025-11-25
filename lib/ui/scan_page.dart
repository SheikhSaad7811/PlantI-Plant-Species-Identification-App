import 'package:flutter/material.dart';
import 'package:leafspec/constants.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:leafspec/models/species.dart';
import 'package:leafspec/services/species_services.dart';
import 'package:leafspec/services/user_store.dart';
import 'package:leafspec/ui/screens/detail_page.dart';
import 'package:leafspec/ui/screens/widgets/feedback_dialog.dart';
import 'dart:convert';
import 'package:path/path.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  TextEditingController resultController = TextEditingController();
  TextEditingController confidenceController = TextEditingController();

  SpeciesStore _speciesStore = SpeciesStore();
  bool _isLoading = false;

  Species getSpecies(String name) {
    return _speciesStore.getSpeciesByName(name);
  }

  // Method to upload image to backend
  Future<void> _uploadImage(File image, BuildContext context) async {
    setState(() {
      _isLoading = true;
      resultController.clear();
      confidenceController.clear();
    });

    var uri = Uri.parse("${Constants.ip}/predict_species");
    var request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('image', image.path,
        filename: basename(image.path)));

    var response = await request.send();

    if (response.statusCode == 200) {
      var responseData = await http.Response.fromStream(response);
      var result = json.decode(responseData.body);

      // Check if the image is identified as a plant
      if (result['is_plant'] == true) {
        setState(() {
          resultController.text = result['predicted_species'].toString();
          confidenceController.text = result['species_confidence'].toString();
          _isLoading = false;
        });
        print("Prediction: ${result['predicted_species']}");
        print("Species confidence: ${result['species_confidence']}");
        print("Binary confidence: ${result['binary_confidence']}");
      } else {
        // Image is not identified as a plant
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                result['message'] ?? "The uploaded image is not a plant leaf."),
            backgroundColor: Colors.orange,
          ),
        );
        print(
            "Not a plant - Binary confidence: ${result['binary_confidence']}");
      }
    } else {
      var responseData = await http.Response.fromStream(response);
      var result = json.decode(responseData.body);
      if (result['error'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error']),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
      print("Failed to upload image: ${response.statusCode}");
    }
  }

  Future<void> uploadFeedback(
      bool isCorrect, String feedback, BuildContext context) async {
    final userResponse = {
      'isCorrect': isCorrect ? "Correct" : "Incorrect",
      'feedback': feedback,
    };
    final feedbackMap = {
      "userId": UserStore().getUser().email,
      'speciesClassified': resultController.text,
      'userResponse': userResponse,
    };
    var url = Uri.parse('${Constants.ip}/feedback');
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(feedbackMap),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Thank you for your feedback!'),
          backgroundColor: Constants.primaryColor,
        ),
      );
    }
  }

  // Method to open camera
  Future<void> _openCamera(BuildContext context) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);

    setState(() {
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });

        _uploadImage(_imageFile!, context);
      } else {
        print('No image selected.');
      }
    });
  }

  // Method to open gallery
  Future<void> _openGallery(BuildContext context) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    setState(() {
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });

        _uploadImage(_imageFile!, context);
      } else {
        print('No image selected.');
      }
    });
  }

  // Method to show selection options: Camera or Gallery
  void _showImageSourceSelection(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: Icon(Icons.camera_alt),
                  title: Text('Camera'),
                  onTap: () {
                    _openCamera(context);
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library),
                  title: Text('Gallery'),
                  onTap: () {
                    _openGallery(context);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }

  void _showFeedbackDialog(BuildContext context) {
    TextEditingController feedbackController = TextEditingController();
    bool isCorrect = true;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Submit Feedback',
                style: TextStyle(
                  color: Constants.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Was the identification accurate?'),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<bool>(
                            title: Text('Yes'),
                            value: true,
                            groupValue: isCorrect,
                            onChanged: (value) {
                              setDialogState(() {
                                isCorrect = value!;
                              });
                            },
                            activeColor: Constants.primaryColor,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<bool>(
                            title: Text('No'),
                            value: false,
                            groupValue: isCorrect,
                            onChanged: (value) {
                              setDialogState(() {
                                isCorrect = value!;
                              });
                            },
                            activeColor: Constants.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text('If incorrect, what is the correct species?'),
                    SizedBox(height: 10),
                    TextField(
                      controller: feedbackController,
                      decoration: InputDecoration(
                        hintText: 'Enter correct species name if known',
                        border: OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Constants.primaryColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    uploadFeedback(isCorrect, feedbackController.text, context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Constants.primaryColor,
                  ),
                  child: Text(
                    'Submit',
                    style: TextStyle(color: (Constants.white)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      color: Constants.primaryColor.withOpacity(.15),
                    ),
                    child: Icon(
                      Icons.close,
                      color: Constants.primaryColor,
                    ),
                  ),
                ),
                // GestureDetector(
                //   onTap: () {
                //     debugPrint('favorite');
                //   },
                //   child: Container(
                //     height: 40,
                //     width: 40,
                //     decoration: BoxDecoration(
                //       borderRadius: BorderRadius.circular(25),
                //       color: Constants.primaryColor.withOpacity(.15),
                //     ),
                //     child: IconButton(
                //       onPressed: () {},
                //       icon: Icon(
                //         Icons.share,
                //         color: Constants.primaryColor,
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
          Positioned(
            top: 100,
            right: 20,
            left: 20,
            child: Container(
              width: size.width * .8,
              height: size.height * .8,
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        _showImageSourceSelection(context);
                      },
                      child: Column(
                        children: [
                          _imageFile != null
                              ? Container(
                                  height: 200,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: Constants.primaryColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.file(
                                      _imageFile!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                              : Container(
                                  height: 200,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    color:
                                        Constants.primaryColor.withOpacity(0.1),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/images/code-scan.png',
                                        height: 80,
                                      ),
                                      SizedBox(height: 10),
                                      Text(
                                        'Tap to Scan',
                                        style: TextStyle(
                                          color: Constants.primaryColor,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          const SizedBox(height: 30),

                          // Results section with loading indicator
                          if (_isLoading)
                            CircularProgressIndicator(
                              color: Constants.primaryColor,
                              backgroundColor: Colors.grey[300],
                            )
                          else if (resultController.text.isNotEmpty)
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 5,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Identification Results',
                                    style: TextStyle(
                                      color: Constants.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Divider(),
                                  SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        'Species: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          resultController.text,
                                          style: TextStyle(
                                            color: Constants.primaryColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 15),
                                  Text(
                                    'Confidence Score:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: double.tryParse(
                                            confidenceController.text) ??
                                        0,
                                    backgroundColor: Colors.grey[300],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Constants.primaryColor),
                                  ),
                                  SizedBox(height: 5),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      '${((double.tryParse(confidenceController.text) ?? 0) * 100).toStringAsFixed(0)}%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Constants.primaryColor,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  // Replace the existing InkWell button with this Row of two buttons
                                  SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: InkWell(
                                          onTap: () {
                                            if (resultController.text.isEmpty) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'No species detected!'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            } else {
                                              Species specie = _speciesStore
                                                  .getSpeciesByName(
                                                      resultController.text);
                                              if (specie.commonName.isEmpty) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                        'Species not found in database!'),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                                return;
                                              }
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      DetailPage(
                                                          species: specie),
                                                ),
                                              );
                                            }
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 12),
                                            decoration: BoxDecoration(
                                              color: Constants.primaryColor,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              'View Details',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        flex: 2,
                                        child: InkWell(
                                          onTap: () {
                                            if (resultController.text.isEmpty) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'No species detected to provide feedback on!'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            } else {
                                              _showFeedbackDialog(context);
                                            }
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              border: Border.all(
                                                  color:
                                                      Constants.primaryColor),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              'Feedback',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: Constants.primaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              'Scan a leaf to identify the plant species',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
