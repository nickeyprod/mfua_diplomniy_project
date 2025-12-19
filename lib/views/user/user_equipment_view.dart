import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/views/user/equipment_details_view.dart';
import 'package:flutter/material.dart';

class UserEquipmentView extends StatefulWidget {
  const UserEquipmentView({super.key, required this.employeeID, required this.cssLanDB});

  final String employeeID;
  final CssLanFirestore cssLanDB;

  @override
  State<UserEquipmentView> createState() => _UserEquipmentViewState();
}

class _UserEquipmentViewState extends State<UserEquipmentView> {

  bool _loading = true;
  final List<Map<String, dynamic>> _userEquipment = [];

  @override
  void initState() {
    super.initState();
    _loadUserEquipment(); // called when screen is built first time
  }

  void _loadUserEquipment() async {
    // For preloader to display
    setState(() => _loading = true);

    final listOfApplications = await widget.cssLanDB.getUserAcceptedApplications(widget.employeeID);
    print(listOfApplications);

    for (var app in listOfApplications) {
      var equipItem = await widget.cssLanDB.getEquipment(app.data()["equipmentId"]);
      final equipmentItem = {"id": app.id, ...app.data(), "equipmentItem": {"id": equipItem.id, ...?equipItem.data()}};
      if (equipmentItem.isEmpty == false && app["returnAccepted"] == false) {
        _userEquipment.add(equipmentItem);
      }
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
            Text("Аккаунт сотрудника", style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),),
            Text("Добрый день, сотрудник #${widget.employeeID}", style: TextStyle(fontSize: 16.0)),
            SizedBox(height: 20.0),
          ],),
          Padding(
            padding: const EdgeInsets.only(bottom: 10.0),
            child: Divider(height: 0,),
          ),
        
          Text("Ваше оборудование:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
          SizedBox(height: 16),
           _loading ? const Center(child: CircularProgressIndicator())
          : _userEquipment.isEmpty
            ? Center(
              child: Padding(
              padding: EdgeInsets.all(18.0),
              child: Column(
                spacing: 14,
                children: [
                  Text('Оборудования еще нет...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0),
                    child: Row(
                      spacing: 16.0,
                      children: [
                        Icon(Icons.info),
                        Flexible(
                          child: Text(
                          'Оно появится здесь, как только вы одобрите хотя бы одну заявку.',
                            style: TextStyle(
                            fontSize: 14, // Font size
                            fontWeight: FontWeight.w200, // Set font weight to bold
                            ),
                          ),
                        ),  
                      ],
                    ),
                  ),
              ],) 
            ),)
            : Expanded(
              child: ListView(
                children: _userEquipment.map((doc) {
                  print(doc);
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                    ),
                      child: ListTile(
                            contentPadding: EdgeInsets.only(left: 8, right: 6), // Text("Заявка #${doc["id"]}".substring(0, 18)
                            leading: CircleAvatar(
                                backgroundImage: AssetImage("assets/images/${doc["equipmentItem"]["imgURL"]}", // Replace with your image URL
                              ),
                            ),
                            title: Text("${doc["equipmentItem"]["name"] ?? "null"}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            subtitle: Text("Состояние: ${doc["equipmentItem"]['status']}", style: TextStyle(fontSize: 18, color: Colors.black38), ),
                            onTap: () {
                              Navigator.push(context, 
                                MaterialPageRoute(builder: (_) => 
                                  Scaffold(appBar: AppBar(
                                      title: Text("Оборудование #${ doc["equipmentItem"]["id"] }",
                                        style: TextStyle(
                                          fontSize: 24, 
                                          fontWeight: FontWeight.bold, 
                                        ),
                                      ),
                                      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                    ),
                                    body: EquipmentDetailsView(employeeID: widget.employeeID, equipmentItem: doc, cssLanDB: widget.cssLanDB,)
                                  )
                                )
                              );
                            },
                          )
                  );
              }).toList(),
              ) 
            ),
        ]
      )
    );
  }
}