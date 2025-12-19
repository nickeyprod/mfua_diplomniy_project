
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/views/admin/user_details_view.dart';
import 'package:flutter/material.dart';

class AdminHomeView extends StatefulWidget {
  const AdminHomeView({super.key, required this.employeeID, required this.cssLanDB});
  final String employeeID;
  final CssLanFirestore cssLanDB;


  @override
  State<AdminHomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<AdminHomeView>  {

  final TextEditingController _employeeSearchInput = TextEditingController();
  String _searchQuery = "";
  bool _loading = true;
  bool _onlyUsers = false;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _employees = [];
  
  @override
  void initState() {
    super.initState();
    _loadAllEmployees(); // called when screen is built first time
  }

  void _loadAllEmployees() async {
    // For preloader to display
    setState(() => _loading = true);

    var listOfemployees = await widget.cssLanDB.getEmployeesBy(null, null, onlyUsers: _onlyUsers);
    if (!mounted) return;
    setState(() {
      _employees = listOfemployees;
      _loading = false;
    });
  }

  void _onSearchChanged(String value) async {
    setState(() { 
      _loading = true;
      _searchQuery = value; 
    });

    var listOfemployeesFound = await widget.cssLanDB.getEmployeesBy("id", _searchQuery, onlyUsers: _onlyUsers);

    setState(() {
      _employees = listOfemployeesFound;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            Text("Аккаунт администратора", style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),),
            Text("Добрый день, администратор #${widget.employeeID}", style: TextStyle(fontSize: 16.0)),
            SizedBox(height: 20.0),
            TextField(
              controller: _employeeSearchInput,
              decoration: InputDecoration(
                labelText: 'Поиск сотрудника',
                hintText: 'Введите ID сотрудника',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // called on every keystroke
                _onSearchChanged(value);
              },
            ),
            CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.all(0),
              title: Text('Только Users'),
              value: _onlyUsers,
              onChanged: (val) { 
                setState(() {
                  _onlyUsers = val ?? false;
                });
                _loadAllEmployees();
              }
            )
          ],),
          
          Padding(
            padding: const EdgeInsets.only(top: 0, bottom: 10.0),
            child: Divider(
              height: 0,         // vertical space occupied
              thickness: 2,       // line thickness
              indent: 1,         // left inset
              endIndent: 1,      // right inset
              color: Colors.grey, // line color
            ),
          ),
          Text("Cписок сотрудников:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
          _loading ? const Center(child: Padding(
            padding: EdgeInsets.only(top: 20.0),
            child: CircularProgressIndicator(),
          ))
          : _employees.isEmpty
            ? Center(child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Ничего не найдено', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
            ),)
            : Expanded(
              child: ListView(
                children: _employees.map((doc) {
                  final data = doc.data();
                  return ListTile(
                    leading: CircleAvatar(child: Text(( _employees.indexOf(doc) + 1).toString())),
                    title: Text("ID: ${data['id'] ?? 'No id'}"),
                    subtitle: Text("Роль: ${data['role'] ?? 'no role'}"),
                    onTap: () async {
                      await Navigator.push(context, 
                        MaterialPageRoute(builder: (_) => 
                          Scaffold(appBar: AppBar(
                              title: Text("Сотрудник #${ data["id"] ?? "no id"}",
                                style: TextStyle(
                                  fontSize: 24, 
                                  fontWeight: FontWeight.bold, 
                                ),
                              ),
                              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                            ),
                            body: UserDetailsView(employeeID: data["id"] ?? "no id", cssLanDB: widget.cssLanDB)
                          )
                        )
                      );
         
                      _loadAllEmployees(); // Navigator
                    }, // OnTap
                  );
              }).toList(),
              ) 
            ),
        ],
      ),
      
    );
    
    
    
  }
}

