import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  _ResetPasswordState createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  late String? _username;

  final GlobalKey<FormState> _keyForm = GlobalKey<FormState>();
  final String _baseUrl = "10.0.2.2:9090";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Réinitialiser le mot de passe"),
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
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Username"),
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
                margin: const EdgeInsets.fromLTRB(10, 20, 10, 0),
                child: ElevatedButton(
                  child: const Text("Réinitialiser le mot de passe"),
                  onPressed: () {
                    if (_keyForm.currentState!.validate()) {
                      _keyForm.currentState!.save();

                      Map<String, dynamic> resetData = {
                        "username": _username,
                      };
                      Map<String, String> headers = {
                        "Content-Type": "application/json; charset=UTF-8",
                      };

                      http
                          .post(Uri.http(_baseUrl, "/user/resetPassword"), headers: headers, body: json.encode(resetData))
                          .then((http.Response response) {
                            String message = "";
                            if (response.statusCode == 200) {
                              message = "Un email de réinitialisation a été envoyé à votre adresse email.";
                            } else if (response.statusCode == 404) {
                              message = "Utilisateur non trouvé.";
                            } else {
                              message = "Une erreur est survenue, veuillez réessayer plus tard.";
                            }

                            if (mounted) {
                              showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: const Text("Information"),
                                      content: Text(message),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            if (response.statusCode == 200) {
                                              Navigator.of(context).pop();
                                            }
                                          },
                                          child: const Text("OK"),
                                        ),
                                      ],
                                    );
                                  }
                              );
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
                  },
                )),
          ],
        ),
      ),
    );
  }
}