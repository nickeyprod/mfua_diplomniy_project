
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/views/admin/application_management_view.dart';
import 'package:csslan_tex/views/admin/application_view.dart';
import 'package:flutter/material.dart';

class UserDetailsView extends StatefulWidget {
  const UserDetailsView({super.key, required this.employeeID, required this.cssLanDB});

  final String employeeID;
  final CssLanFirestore cssLanDB;
  @override
  State<UserDetailsView> createState() => _UserDetailsViewState();
}

class _UserDetailsViewState extends State<UserDetailsView> {

  @override
  void initState() {
    super.initState();
    _loadEmployeeEquipment(); // called when screen is built first time
  }

  void _loadEmployeeEquipment() async {
    setState(() { 
      _loading = true;
    }); 

    var listOfemployeeAplications = await widget.cssLanDB.getUserApplications(widget.employeeID);
    final List<Map<String, dynamic>> appsCombined = [];
    for (var app in listOfemployeeAplications) {
      var equipItem = await widget.cssLanDB.getEquipment(app.data()["equipmentId"]);
      final combined = {"id": app.id, ...app.data(), 'equipmentItem': equipItem.data(), };
      print(combined);
      appsCombined.add(combined);
    }

    setState(() {
      _employeeApplications = appsCombined;
      _loading = false;
    });
  }

  bool _loading = true;
  List<Map<String, dynamic>> _employeeApplications = [];
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, bottom: 30, left: 10, right: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 12.0),
            Text("Заявки на выдачу:", 
              style: TextStyle(
                fontSize: 18, // Font size
                fontWeight: FontWeight.bold, // Set font weight to bold
              )
            ),
            SizedBox(height: 6.0),
            _loading ? const Center(child: CircularProgressIndicator())
          : _employeeApplications.isEmpty
            ? Center(child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Ничего не найдено', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
            ),)
            : SizedBox(
              // color: Colors.amber,
              height: 395,
              child: ListView(
                padding: EdgeInsets.all(0),
                children: _employeeApplications.map((doc) {
                  return Opacity(opacity: doc["returnAccepted"] == true ?  0.5 : 1.0, child: ListTile(
                    leading: CircleAvatar(
                        backgroundImage: AssetImage("assets/images/${doc["equipmentItem"]["imgURL"]}", // Replace with your image URL
                      ),
                    ),
                    title:  Text("Заявка на ${doc["equipmentItem"]["name"] ?? "null"}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    subtitle: Row(spacing: 10, children:  [Text("Принята: ${doc['accepted'] == true ? "Да" : "Нет"}", style: TextStyle(fontSize: 16, color: doc['accepted'] == true ? Colors.green : Colors.deepOrange)),  Text(doc['returnAccepted'] == false ? (doc['returned'] == true ? "Заявка возврата" : "Возвращено: нет") : "Возвращено: да", style: TextStyle(fontSize: 16, color: doc['returnAccepted'] == true ? Colors.green : Colors.deepOrange)) ]),
                    onTap: () async {
                      await Navigator.push(context, 
                        MaterialPageRoute(builder: (_) => 
                          Scaffold(appBar: AppBar(
                              title: Text("Заявка #${doc["id"]}}",
                                style: TextStyle(
                                  fontSize: 24, 
                                  fontWeight: FontWeight.bold, 
                                ),
                              ),
                              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                            ),
                            body: ApplicationManagementView(application: doc, cssLanDB: widget.cssLanDB)
                          )
                        )
                      );
              
                      _loadEmployeeEquipment();
                       
                    },
                  ));
              }).toList(),
          
              ),
              
            ),
            
            _employeeApplications.isEmpty == true ? Row(
              spacing: 16.0,
              children: [
                Icon(Icons.info),
                Flexible(
                  child: Text(
                  'Нажмите на кнопку снизу, чтобы выдать новую аппаратуру сотрунику.',
                    style: TextStyle(
                    fontSize: 14, // Font size
                    fontWeight: FontWeight.w200, // Set font weight to bold
                    ),
                  ),
                ),
              ]
            ) : Container(),
             ElevatedButton(
              onPressed: () async => {
                await Navigator.push(context, 
                  MaterialPageRoute(builder: (_) => 
                    Scaffold(appBar: AppBar(
                        title: Text("Заявка на выдачу",
                          style: TextStyle(
                            fontSize: 24, 
                            fontWeight: FontWeight.bold, 
                          ),
                        ),
                        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                      ),
                      body: ApplicationView(employeeID: widget.employeeID, cssLanDB: widget.cssLanDB)
                    )
                  )
                ), 
                // Navigator
                _loadEmployeeEquipment()
              },
              child: Text('Выдать аппаратуру'),
            ),
            SizedBox(height: 40)
          ]),
      ),
    );
  }
}