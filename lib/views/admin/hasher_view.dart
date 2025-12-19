import 'package:csslan_tex/middleware/pass_hasher.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class HasherView extends StatefulWidget {
  const HasherView({super.key});

  @override
  State<HasherView> createState() => _HahserViewState();
}

class _HahserViewState extends State<HasherView> {
  final TextEditingController _cleanPasswordInput = TextEditingController();
  final TextEditingController _adminIdInput = TextEditingController();
  final TextEditingController _passwordHashInput = TextEditingController();
  
  String adminID = "";
  String cleanPassword = "";
  String hashedPassword = "";

  // Generate and Set new ID and Password to Display on Screen
  void _generateNewAdminCredentials() {
    _generateNewId();
    _generateNewPassword();
  }

  // Generates new ID from current Date
  void _generateNewId() {
    // Get current time milliseconds
    adminID = DateTime.now().millisecondsSinceEpoch.toString().substring(6);

    setState(() {
      _adminIdInput.text = adminID;
    });
  }

  void _checkPasswordHash() {
    // Get clean password
    cleanPassword = _cleanPasswordInput.text;

    // Generate hashed password
    hashedPassword = hashPassword(cleanPassword);
    _passwordHashInput.text = hashedPassword;
  }

  // Generates new password
  void _generateNewPassword() {

    // Library UUID - Universally Unique Identifier
    var uuid = Uuid();
    String uniqueId = uuid.v4();
    cleanPassword = uniqueId.substring(0, 8);

    // Generate hash for the new password
    hashedPassword = hashPassword(cleanPassword);

    setState(() {
      // Set clean password and hash to input fields to display
      _cleanPasswordInput.text = cleanPassword;
      _passwordHashInput.text = hashedPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Создать сотрудника',
              style: TextStyle(
                fontSize: 24, // Font size
                fontWeight: FontWeight.bold, // Set font weight to bold
              ),
            ),
            SizedBox(height: 12.0),
            Text("На данной странице можно сгенерировать ID и пароль сотрудника для добавления в базу данных!", style: TextStyle(fontSize: 16),),
            SizedBox(height: 8.0),
            Text("Внимание! Поля ID сотрудника и Пароль сотрудника отдаем новому сотруднику, а поле Хеш пароля сохраняем в базу вместо самого пароля!", style: TextStyle(fontSize: 16, color: Colors.redAccent)),
            SizedBox(height: 20.0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text("ID сотрудника:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),),
              SizedBox(height: 6.0),
              TextField(
                controller: _adminIdInput,
                decoration: InputDecoration(
                  hintText: 'Здесь появится ID...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20.0),
              Text("Пароль сотрудника:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),),
              SizedBox(height: 6.0),
              TextField(
                controller: _cleanPasswordInput,
                decoration: InputDecoration(
                  hintText: 'Здесь появится пароль...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20.0),
              Text("Хеш пароля:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),),
              SizedBox(height: 6.0),
              TextField(
                controller: _passwordHashInput,
                decoration: InputDecoration(
                  hintText: 'Здесь появится хэш...',
                  border: OutlineInputBorder(),
                ),
              ),
            ]),
            SizedBox(height: 20.0,),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _generateNewAdminCredentials,
                  child: Text('Сгенерировать нового'),
                ),
                ElevatedButton(
                  onPressed: _checkPasswordHash,
                  child: Text('Хеш пароля'),
                ),
            ],)
            
          ]
        ),
      ),
    );
  }
}