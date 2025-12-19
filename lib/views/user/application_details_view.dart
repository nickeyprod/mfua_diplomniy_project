
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:flutter/material.dart';
import 'package:csslan_tex/middleware/date_format.dart';

class ApplicationDetailsView extends StatefulWidget {
  const ApplicationDetailsView({super.key, required this.application, required this.cssLanDB});

  final Map<String, dynamic> application;
  final CssLanFirestore cssLanDB;

  @override
  State<ApplicationDetailsView> createState() => _ApplicationDetailsView();
}

class _ApplicationDetailsView extends State<ApplicationDetailsView> {

  String? equipmentId;
  String? equipmentName;
  DateTime? dateCreated;
  DateTime? serviceDate;
  DateTime? returnDate;
  String? equipmentState;
  String? equipmentImg;
  bool? returned;
  bool? accepted;

  bool _loading = false;
  
  @override
  void initState() {
    super.initState();
    equipmentId = widget.application["id"];
    _loadEquipment(); // called when screen is built first time
  }

   _makeReturn(String applicationId) async {
    DocumentReference<Map<String, dynamic>> updatedApplication = await widget.cssLanDB.userMakeEquipmentReturn(applicationId);
    final docSnapshot = await updatedApplication.get();
    final updatedApplicationData = docSnapshot.data();
    if (updatedApplicationData == null) return;
    if (updatedApplicationData["returned"] == true) {
      _showSheetReturnWith(true, null);
      return;
    } else {
      _showSheetReturnWith(true, null);
    }
  }

  void _showSheetAcceptWith(bool success, String? errorMsg) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          height: 400,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    Text(success ? 'Оборудование принято вами!' : errorMsg ?? "Неизвестная ошибка",  style: TextStyle(
                      fontSize: 26, // Font size
                      fontWeight: FontWeight.bold, // Set font weight to bold
                    ),),
                    Text("Теперь оборудование будет отображаться на вкладке \"Мое оборудование\"."),  
                    SizedBox(height: 26),
                    ElevatedButton(
                      child: const Text('К списку заявок'),
                      onPressed: () => {
                        Navigator.pop(context),
                        Navigator.pop(context)
                      }
                    ),
                  ],),
                )
                
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSheetReturnWith(bool success, String? errorMsg) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          height: 400,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                    Text(success ? 'Заявка на возврат успешно подана!' : errorMsg ?? "Неизвестная ошибка",  style: TextStyle(
                      fontSize: 26, // Font size
                      fontWeight: FontWeight.bold, // Set font weight to bold
                    ),),
                    Text("Администратор увидит вашу заявку."),  
                    SizedBox(height: 26),
                    ElevatedButton(
                      child: const Text('К списку заявок'),
                      onPressed: () => {
                        Navigator.pop(context),
                        Navigator.pop(context)
                      }
                    ),
                  ],),
                )
                
              ],
            ),
          ),
        );
      },
    );
  }


  void _acceptEquipment() async {
    final docRef = await widget.cssLanDB.acceptApplication(widget.application["id"]);
    final docSnap = await docRef.get();
    if ((docSnap.data()?['accepted'] ?? false) as bool) {
      // doc updated, get back to applications
      _showSheetAcceptWith(true, null);
    } else {
      // error
      _showSheetAcceptWith(false, "Ошибка обновления статуса заявки");
    }
  }
  void _loadEquipment() async {
    
     // For preloader to display
    setState(() => _loading = true);
    if (!mounted) return;

    setState(() {
      _loading = false;
      equipmentId = widget.application["equipmentItem"]["id"] ?? "null";
      equipmentName = widget.application["equipmentItem"]["name"] ?? "null";
      dateCreated = (widget.application["dateCreated"] as Timestamp).toDate();
      serviceDate = (widget.application["equipmentItem"]["serviceDate"] as Timestamp).toDate();
      returnDate = (widget.application["returnDate"] as Timestamp).toDate(); 
      equipmentState = widget.application["equipmentState"] ?? "null";
      equipmentImg = widget.application["equipmentItem"]["imgURL"] ?? "null";
      returned = widget.application["returned"] as bool;
      accepted = widget.application["accepted"] as bool;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: _loading ? const Center(child: CircularProgressIndicator()) :
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              Center(child: Image.asset("assets/images/$equipmentImg", width: 200,  fit: BoxFit.fill,)),
              SizedBox(height: 30),
              Text("Дата создания заявки", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(createDate(dateCreated), style: TextStyle(fontSize: 18)),  
              Text("ID аппаратуры", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(equipmentId ?? "null", style: TextStyle(fontSize: 18)),
              Text("Название", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), ),
              Text("$equipmentName", style: TextStyle(fontSize: 18)),
              
              Text("Дата сервисного обслуживания", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(createDate(serviceDate), style: TextStyle(fontSize: 18)),
              Text("Состояние аппаратуры", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(equipmentState ?? "null", style: TextStyle(fontSize: 18)),
                      
              Text("Дата возврата:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(createDate(returnDate), style: TextStyle(fontSize: 18)),
              // Spacer(),
              SizedBox(height: 20),
              !accepted! ?
              Center(
                child: ElevatedButton(
                  onPressed: _acceptEquipment,
                  child: Text('Принять аппаратуру'),
                ),
              ) : !returned! ? Center(
                child:  ElevatedButton(
                  onPressed: () {
                    _makeReturn(widget.application["id"]);
                  },
                  child: Text('Вернуть аппаратуру'),
                ),
              )
              :
              Center(
                child: Opacity(opacity: 0.5, child:  ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: Colors.grey,
                    disabledForegroundColor: Colors.white54,
                  ),
                  onPressed: () {},
                  child: Text('Заявка на возврат отправлена'),
                )),
              ),
              SizedBox(height: 20),
            ]
          ),
      ),
    );
  }
}