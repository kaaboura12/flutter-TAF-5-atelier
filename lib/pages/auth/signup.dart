import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';
import 'package:workshop_4sim2_2526/pages/navigations/nav_tab.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  late String _username;
  late String _email;
  late String _password;
  late int _birthYear;
  late String _address;
  bool _isLoading = false;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final String _baseUrl = "10.0.2.2:9090";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inscription"),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Image.asset("assets/images/minecraft.jpg", width: 460, height: 215)),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: TextFormField(
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Username"),
                validator: (String? value) {
                  if(value!.length < 5 || value.isEmpty)
                    return "Le nom d'utilisateur doit contenir au moins 5 caractères.";
                  return null;
                },
                onSaved: (String? value) {
                  _username = value!;
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: TextFormField(
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Email"),
                validator: (value) {
                  RegExp regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if(!regex.hasMatch(value!))
                    return "Veuillez entrer une adresse email valide.";
                  return null;
                },
                onSaved: (value) {
                  _email = value!;
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: TextFormField(
                obscureText: true,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Mot de passe"),
                validator: (value) {
                  if(value!.length < 5 || value.isEmpty)
                    return "Le mot de passe doit contenir au moins 5 caractères.";
                  return null;
                },
                onSaved: (value) {
                  _password = value!;
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Année de naissance"),
                validator: (value) {
                  if(value!.isEmpty || value.length < 4)
                    return "Veuillez entrer une année de naissance valide.";
                  int year = int.parse(value);
                  if(year > 2025)
                    return "Veuillez entrer une année de naissance valide.";
                  return null;
                },
                onSaved: (value) {
                  _birthYear = int.parse(value!);
                },
              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
              child: TextFormField(
                maxLines: 4,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Adresse de facturation"),
                validator: (value) {
                  if(value!.isEmpty || value.length < 20)
                    return "Veuillez entrer une adresse de facturation.";
                  return null;
                },
                onSaved: (value) {
                  _address = value!;
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      setState(() {
                        _isLoading = true;
                      });

                      try {
                        Map<String, dynamic> userData = {
                          "username": _username,
                          "email": _email,
                          "password": _password,
                          "birthYear": _birthYear,
                          "address": _address,
                        };
                        Map<String, String> headers = {
                          "Content-Type": "application/json; charset=UTF-8",
                        };

                        print("Tentative d'inscription pour: $_username");
                        
                        // Ajouter un timeout de 10 secondes
                        http.Response response = await http.post(
                          Uri.http(_baseUrl, "/user/signup"),
                          headers: headers,
                          body: json.encode(userData),
                        ).timeout(
                          const Duration(seconds: 10),
                          onTimeout: () {
                            throw TimeoutException('La requête a pris trop de temps. Le serveur ne répond pas.');
                          },
                        );

                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }

                        if (response.statusCode == 200 || response.statusCode == 201) {
                          Map<String, dynamic> userFromServer = json.decode(response.body);

                          // Shared Preferences
                          SharedPreferences prefs = await SharedPreferences.getInstance();
                          prefs.setString("userId", userFromServer["_id"].toString());
                          print("User ID sauvegardé: ${prefs.get("userId")}");

                          // SQFLite
                          await DatabaseHelper.instance.insertUser(userFromServer);
                          List<Map<String, dynamic>> users = await DatabaseHelper.instance.getAllUsers();
                          print("Utilisateurs dans la base: $users");

                          if (mounted) {
                            Navigator.pushReplacementNamed(context, "/navTab");
                          }
                        } else {
                          String message = "";
                          if (response.statusCode == 409) {
                            message = "Ce nom d'utilisateur ou cet email est déjà utilisé";
                          } else {
                            message = "Une erreur est survenue, veuillez réessayer plus tard";
                          }
                          if (mounted) {
                            showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text("Erreur d'inscription"),
                                    content: Text(message),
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
                      } on TimeoutException catch (e) {
                        // Timeout spécifique
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                          showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text("⏱️ Timeout"),
                                  content: const Text(
                                    "La connexion au serveur a pris trop de temps.\n\n"
                                    "Vérifiez que :\n"
                                    "• Le serveur est démarré\n"
                                    "• L'adresse IP est correcte (10.0.2.2:9090)\n"
                                    "• Votre connexion réseau fonctionne\n\n"
                                    "Réessayez dans quelques instants."
                                  ),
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
                      } catch (e) {
                        // Autres erreurs
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                          String errorMessage = "Impossible de se connecter au serveur.";
                          
                          if (e.toString().contains("Failed host lookup") || 
                              e.toString().contains("Network is unreachable")) {
                            errorMessage = "Impossible de joindre le serveur.\n\nVérifiez votre connexion réseau et que le serveur est démarré.";
                          } else if (e.toString().contains("Connection refused")) {
                            errorMessage = "Le serveur refuse la connexion.\n\nVérifiez que le serveur est démarré sur 10.0.2.2:9090";
                          }
                          
                          showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text("❌ Erreur de connexion"),
                                  content: Text("$errorMessage\n\nErreur technique: $e"),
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
                    }
                  },
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("S'inscrire"),
                ),
                const SizedBox(
                  width: 20,
                ),
                ElevatedButton(
                  child: const Text("Annuler"),
                  onPressed: () {
                    _formKey.currentState!.reset();
                  },
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}