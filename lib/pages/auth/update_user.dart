import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';

class UpdateUser extends StatefulWidget {
  const UpdateUser({super.key});

  @override
  _UpdateUserState createState() => _UpdateUserState();
}

class _UpdateUserState extends State<UpdateUser> {
  late String? _currentPassword;
  late String? _newPassword;
  late String? _address;

  final GlobalKey<FormState> _keyForm = GlobalKey<FormState>();
  final String _baseUrl = "10.0.2.2:9090";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Paramètres du profil"),
      ),
      body: Form(
        key: _keyForm,
        child: ListView(
          children: [
            Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Image.asset("assets/images/minecraft.jpg", width: 460, height: 215)),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: TextFormField(
                obscureText: true,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Mot de passe actuel"),
                onSaved: (String? value) {
                  _currentPassword = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Le mot de passe ne doit pas etre vide";
                  } else if (value.length < 5) {
                    return "Le mot de passe doit avoir au moins 5 caractères";
                  } else {
                    return null;
                  }
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: TextFormField(
                obscureText: true,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Nouveau mot de passe"),
                onSaved: (String? value) {
                  _newPassword = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Le mot de passe ne doit pas etre vide";
                  } else if (value.length < 5) {
                    return "Le mot de passe doit avoir au moins 5 caractères";
                  } else {
                    return null;
                  }
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: TextFormField(
                maxLines: 4,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Adresse de facturation"),
                onSaved: (String? value) {
                  _address = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "L'adresse email ne doit pas etre vide";
                  } else if (value.length < 20) {
                    return "Le mot de passe doit avoir au moins 20 caractères";
                  } else {
                    return null;
                  }
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: ElevatedButton(
                child: const Text("Enregistrer"),
                onPressed: () async {
                  if (_keyForm.currentState!.validate()) {
                    _keyForm.currentState!.save();

                    SharedPreferences prefs = await SharedPreferences.getInstance();
                    String? userId = prefs.getString("userId");

                    if (userId != null) {
                      Map<String, dynamic> updateData = {};
                      if (_newPassword != null && _newPassword!.isNotEmpty) {
                        updateData["password"] = _newPassword;
                      }
                      if (_address != null && _address!.isNotEmpty) {
                        updateData["address"] = _address;
                      }

                      if (updateData.isNotEmpty) {
                        Map<String, String> headers = {
                          "Content-Type": "application/json; charset=UTF-8",
                        };

                        http
                            .put(Uri.http(_baseUrl, "/user/$userId"), headers: headers, body: json.encode(updateData))
                            .then((http.Response response) async {
                              if (response.statusCode == 200) {
                                Map<String, dynamic> updatedUser = json.decode(response.body);
                                
                                // Mettre à jour dans SQFLite
                                await DatabaseHelper.instance.insertUser(updatedUser);

                                if (mounted) {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text("Succès"),
                                          content: const Text("Profil mis à jour avec succès"),
                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                Navigator.of(context).pop();
                                              },
                                              child: const Text("OK"),
                                            ),
                                          ],
                                        );
                                      }
                                  );
                                }
                              } else {
                                if (mounted) {
                                  showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text("Erreur"),
                                          content: const Text("Erreur lors de la mise à jour du profil"),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(),
                                              child: const Text("OK"),
                                            ),
                                          ],
                                        );
                                      }
                                  );
                                }
                              }
                            })
                            .catchError((error) {
                              if (mounted) {
                                showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text("Erreur"),
                                        content: Text("Erreur de connexion: $error"),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(context).pop(),
                                            child: const Text("OK"),
                                          ),
                                        ],
                                      );
                                    }
                                );
                              }
                            });
                      }
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}