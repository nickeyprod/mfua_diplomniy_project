import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:flutter/material.dart';
import 'package:csslan_tex/middleware/date_format.dart';

class EquipmentDetailsView extends StatefulWidget {
  const EquipmentDetailsView({super.key, required this.employeeID, required this.equipmentItem, required this.cssLanDB});

  final String employeeID; 
  final Map<String, dynamic> equipmentItem;
  final CssLanFirestore cssLanDB;

  @override
  State<EquipmentDetailsView> createState() => _EquipmentDetailsViewState();
}

class _EquipmentDetailsViewState extends State<EquipmentDetailsView> {
  
  String? equipmentId;
  String? equipmentName;
  DateTime? serviceDate;
  String? equipmentState;
  DateTime? returnDate;
  String? imgURL;
  bool? returned;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _setAllData();
  }

  _setAllData() {
    setState(() {
      equipmentId = widget.equipmentItem["equipmentItem"]["id"];
      equipmentName = widget.equipmentItem["equipmentItem"]["name"];
      serviceDate = (widget.equipmentItem["equipmentItem"]["serviceDate"] as Timestamp).toDate();
      equipmentState = widget.equipmentItem["equipmentItem"]["status"];
      returnDate = (widget.equipmentItem["returnDate"] as Timestamp).toDate();
      imgURL = widget.equipmentItem["equipmentItem"]["imgURL"];
      returned = widget.equipmentItem["returned"] as bool;
      _loading = false;
    });
  }

  void _showSheetWith(bool success, String? errorMsg) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          height: 400,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Center(
                  child: Text(success ? 'Заявка на возврат успешно отправлена!' : "Ошибка возврата оборудования!", textAlign: TextAlign.center, style: TextStyle(
                      fontSize: 26, // Font size
                      fontWeight: FontWeight.bold, // Set font weight to bold
                    ),),
                ),
                Text(success ? "Заявка отправлена администратору." : "Попробуйте позже"),  
                SizedBox(height: 14),
                ElevatedButton(
                  child: const Text('К списку оборудования'),
                  onPressed: () => {
                    Navigator.pop(context),
                    Navigator.pop(context)
                  }
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  _makeReturn(String applicationId) async {
    print("return!~");
    DocumentReference<Map<String, dynamic>> updatedApplication = await widget.cssLanDB.userMakeEquipmentReturn(applicationId);
    final docSnapshot = await updatedApplication.get();
    final updatedApplicationData = docSnapshot.data();
    if (updatedApplicationData == null) return;
    if (updatedApplicationData["returned"] == true) {
      print("Заявка на возврат успешно инициализирована!");
      _showSheetWith(true, null);
      return;
    } else {
      _showSheetWith(true, null);
      print("Ошибка создания заявки на возврат!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: _loading ? const Center(child: CircularProgressIndicator())
            : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Image.asset("assets/images/$imgURL", width: 400, fit: BoxFit.fill,)),
              SizedBox(height: 20,),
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
              !returned! ? Center(
                child: ElevatedButton(
                  onPressed: () {
                    _makeReturn(widget.equipmentItem["id"]);
                  },
                  child: Text('Вернуть аппаратуру'),
                ),
              ) : Center(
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