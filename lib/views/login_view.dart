
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/middleware/pass_hasher.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

//? >> Login View Screen 

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.cssLanDB, required this.isAuthorized, required this.setEmployeeId, required this.setAdminState, required this.initAllPages});
  // Initialize Database
  final CssLanFirestore cssLanDB;
  final Function(bool) isAuthorized;
  final Function(String) setEmployeeId;
  final Function(bool) setAdminState;
  final Function initAllPages;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {

  final TextEditingController _innerEmployeeIdInput = TextEditingController();
  final TextEditingController _employeePasswordInput = TextEditingController();
  String employeeId = "";
  String employeePassword = "";
  
  void _tryEnterToAccount() async {
    // Get entered by user data
    employeeId = _innerEmployeeIdInput.text;
    employeePassword = _employeePasswordInput.text;

    // Find employee with that ID
    var employee = await widget.cssLanDB.getEmployees(employeeId);
    Map<String, dynamic> employeeFound;

    // If employee found, check that pass is valid
    if (employee.isNotEmpty) {
      employeeFound = employee.first.data();
      final isPassValid = isPasswordValid(employeePassword, employeeFound["password"]);
      
      if (isPassValid) {
        // Password is valid, login to account
        widget.isAuthorized(true);
        widget.setEmployeeId(employeeId);
        widget.setAdminState(employeeFound["role"] == "admin");
        // Initialize all possible pages
        widget.initAllPages();

        // Save login state in shared preferences
        _saveLoginStatus(true, employeeId, employeeFound["role"] == "admin");
      } else {
        // Invalid password
        print("error wrong id or pass!");
      }
    } else {
      // Employee with such id not found
      print("Error check password of id");
    }
  }

  // Save login state in shared preferences
  Future<void> _saveLoginStatus( bool isAuthorized, String employeeId, bool isAdmin) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAuthorized', isAuthorized);
    await prefs.setString('employeeId', employeeId);
    await prefs.setBool('isAdmin', isAdmin);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22.0),
      child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Text(
                  'Страница входа в аккаунт',
                  style: TextStyle(
                    fontSize: 24, // Font size
                    fontWeight: FontWeight.bold, // Set font weight to bold
                  ),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _innerEmployeeIdInput,
                decoration: InputDecoration(
                  labelText: 'Внутренний номер сотрудника',
                  hintText: 'Введите свой номер здесь...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _employeePasswordInput,
                decoration: InputDecoration(
                  labelText: 'Пароль сотрудника',
                  hintText: 'Введите пароль...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: Row(
                  spacing: 12.0,
                  children: [
                    Icon(Icons.info),
                    Flexible(
                      child: Text(
                      'Пароль и ваш номер выдается начальником вашего отдела.',
                        style: TextStyle(
                        fontSize: 14, // Font size
                        fontWeight: FontWeight.w200, // Set font weight to bold
                        ),
                      ),
                    ),  
                  ],
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _tryEnterToAccount,
                child: Text('Войти в профиль'),
              ),
              SizedBox(height: 20),
            ],
      ),
    );
  }
}