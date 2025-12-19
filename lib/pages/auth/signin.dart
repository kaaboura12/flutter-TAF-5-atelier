import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workshop_4sim2_2526/helpers/database_helper.dart';

import 'package:workshop_4sim2_2526/pages/auth/reset_password.dart';
import 'package:workshop_4sim2_2526/pages/auth/signup.dart';
import 'package:workshop_4sim2_2526/pages/home/home.dart';

class Signin extends StatefulWidget {
  const Signin({super.key});

  @override
  State<Signin> createState() => _SigninState();
}

class _SigninState extends State<Signin> {
  late String? _username;
  late String? _password;
  bool _isLoading = false;

  final GlobalKey<FormState> _keyForm = GlobalKey<FormState>();
  final String _baseUrl = "10.0.2.2:9090";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("S'authentifier"),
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
              margin: const EdgeInsets.fromLTRB(10, 50, 10, 10),
              child: TextFormField(
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Username"),
                onSaved: (String? value) {
                  _username = value;
                },
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Le username ne doit pas etre vide";
                  } else if (value.length < 5) {
                    return "Le username doit avoir au moins 5 caractères";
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
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Mot de passe"),
                onSaved: (String? value) {
                  _password = value;
                },
                validator: (String? value) {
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
                margin: const EdgeInsets.fromLTRB(10, 20, 10, 0),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () async {
                    if (_keyForm.currentState!.validate()) {
                      _keyForm.currentState!.save();

                      setState(() {
                        _isLoading = true;
                      });

                      try {
                        // Vérifier les credentials avec le serveur
                        Map<String, dynamic> userData = {
                          "username": _username,
                          "password": _password,
                        };
                        Map<String, String> headers = {
                          "Content-Type": "application/json; charset=UTF-8",
                        };

                        print("Tentative de connexion pour: $_username");
                        
                        // Ajouter un timeout de 10 secondes
                        http.Response response = await http.post(
                          Uri.http(_baseUrl, "/user/signin"),
                          headers: headers,
                          body: json.encode(userData),
                        ).timeout(
                          const Duration(seconds: 10),
                          onTimeout: () {
                            throw TimeoutException('La requête a pris trop de temps. Le serveur ne répond pas.');
                          },
                        );

                        print("Réponse du serveur: ${response.statusCode}");

                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }

                        // Vérifier si les credentials sont corrects
                        if (response.statusCode == 200) {
                          // ✅ Credentials corrects - décoder la réponse
                          Map<String, dynamic> userFromServer = json.decode(response.body);
                          String username = userFromServer['username'] ?? 'Utilisateur';
                          print("✅ Connexion réussie pour: $username");

                          // Sauvegarder dans Shared Preferences
                          SharedPreferences prefs = await SharedPreferences.getInstance();
                          prefs.setString("userId", userFromServer["_id"].toString());
                          print("✅ User ID sauvegardé dans SharedPreferences: ${prefs.get("userId")}");

                          // Sauvegarder dans SQLite
                          await DatabaseHelper.instance.insertUser(userFromServer);
                          print("✅ Utilisateur sauvegardé dans SQLite");

                          // Afficher un message de succès
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("✅ Connexion réussie ! Bienvenue $username"),
                                backgroundColor: Colors.green,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            
                            // Rediriger vers la page home (navTab contient la page home)
                            Navigator.pushReplacementNamed(context, "/navTab");
                            print("✅ Redirection vers la page home réussie");
                          }
                        } else if (response.statusCode == 401) {
                          // Credentials incorrects
                          print("Échec de connexion: Username ou mot de passe incorrect");
                          if (mounted) {
                            showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text("Échec de connexion"),
                                    content: const Text("Username ou mot de passe incorrect.\n\nVeuillez vérifier vos identifiants et réessayer."),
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
                        } else {
                          // Autre erreur
                          print("Erreur serveur: ${response.statusCode}");
                          if (mounted) {
                            showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text("Erreur de connexion"),
                                    content: Text("Une erreur est survenue (Code: ${response.statusCode}).\n\nVeuillez réessayer plus tard."),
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
                      : const Text("S'authentifier"),
                )),
            Container(
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                child: ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Colors.red),
                  ),
                  child: const Text("Créer un compte"),
                  onPressed: () {
                    Navigator.pushNamed(context, "/signup");
                  },
                )),
            Container(
              margin: const EdgeInsets.fromLTRB(0, 20, 0, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Mot de passe oublié ?"),
                  SizedBox(
                    width: 10,
                  ),
                  GestureDetector(
                    child: Text("Cliquez ici", style: TextStyle(color: Colors.blue)),
                    onTap: () {
                      Navigator.pushNamed(context,"/resetPwd");
                    },
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}