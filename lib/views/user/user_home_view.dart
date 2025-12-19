import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/views/user/application_details_view.dart';
import 'package:flutter/material.dart';

class UserHomeView extends StatefulWidget {
  const UserHomeView({super.key, required this.employeeID, required this.cssLanDB});
  final String employeeID;
  final CssLanFirestore cssLanDB;

  @override
  State<UserHomeView> createState() => _UserHomeViewState();
}

class _UserHomeViewState extends State<UserHomeView>  {

  bool _loading = true;
  List<Map<String, dynamic>> _applications = [];
  
  @override
  void initState() {
    super.initState();
    _loadAllApplications(); // called when screen is built first time
  }

  void _loadAllApplications() async {
    // For preloader to display
    setState(() => _loading = true);

    final listOfApplications = await widget.cssLanDB.getUserApplications(widget.employeeID);
    print(listOfApplications);
    final List<Map<String, dynamic>> listOfApplicationsCombined = [];
    for (var app in listOfApplications) {
      var equipItem = await widget.cssLanDB.getEquipment(app.data()["equipmentId"]);
      final combined = {"id": app.id, ...app.data(), 'equipmentItem': {"id": equipItem.id, ...?equipItem.data()} };
      print(combined);
      listOfApplicationsCombined.add(combined);
    }

    if (!mounted) return;
    setState(() {
      _applications = listOfApplicationsCombined;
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
        
          Text("Ваши заявки:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
          SizedBox(height: 16),
          _loading ? const Center(child: CircularProgressIndicator())
          : _applications.isEmpty
            ? Center(
              child: Padding(
              padding: EdgeInsets.all(18.0),
              child: Column(
                spacing: 14,
                children: [
                  Text('Заявок еще нет...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0),
                    child: Row(
                      spacing: 16.0,
                      children: [
                        Icon(Icons.info),
                        Flexible(
                          child: Text(
                          'Они появятся здесь, как только администратор создаст хотя бы одну.',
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
                children: _applications.map((doc) {
                  print(doc);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                      ),
                        child: 
                        Opacity(
                          opacity: doc["accepted"] == false ? 1.0 : 0.4,
                          child:
                            ListTile(
                              contentPadding: EdgeInsets.only(left: 8, right: 2), // Text("Заявка #${doc["id"]}".substring(0, 18)
                              leading:  CircleAvatar(
                                  backgroundImage: AssetImage("assets/images/${doc["equipmentItem"]["imgURL"]}", // Replace with your image URL
                                ),
                              ),
                              title: Text("${doc["equipmentItem"]["name"] ?? "null"}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children:  [Text("Принята: ${doc['accepted'] == true ? "Да" : "Нет"}", style: TextStyle(fontSize: 18, color: doc['accepted'] == true ? Colors.green : Colors.deepOrange)),  Text(doc['returnAccepted'] == false ? (doc['returned'] == true ? "Заявка возврата" : "Возвращено: нет") : "Возвращено: да", style: TextStyle(fontSize: 18, color: doc['returnAccepted'] == true ? Colors.green : Colors.deepOrange)) ]),
                              onTap: () async {
                                await Navigator.push(context, 
                                  MaterialPageRoute(builder: (_) => 
                                    Scaffold(appBar: AppBar(
                                        title: Text("Заявка #${ doc["id"] }",
                                          style: TextStyle(
                                            fontSize: 24, 
                                            fontWeight: FontWeight.bold, 
                                          ),
                                        ),
                                        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                                      ),
                                      body: ApplicationDetailsView(application: doc, cssLanDB: widget.cssLanDB)
                                    )
                                  )
                                );
                                
                                _loadAllApplications();
                                  
                              },
                            )
                        )
                    ),
                  );
              }).toList(),
              ) 
            ),
        ],
      ),
    );
  }
}

