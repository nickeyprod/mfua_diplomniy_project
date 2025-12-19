import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/middleware/date_format.dart';
import 'package:flutter/material.dart';

class ApplicationManagementView extends StatefulWidget {
  const ApplicationManagementView({super.key, required this.application, required this.cssLanDB});
  
  final Map<String, dynamic> application;
  final CssLanFirestore cssLanDB;

  @override
  State<ApplicationManagementView> createState() => _ApplicationManagementViewState();
}

class _ApplicationManagementViewState extends State<ApplicationManagementView> {


  _removeApplication(String applicationId) async {
    print("remove $applicationId");
    final isRemoved = await widget.cssLanDB.removeApplication(applicationId);
    print(isRemoved);
    return isRemoved;
  }

 void _acceptEquipmentReturn(applicationId) async {
    final docRef = await widget.cssLanDB.acceptEquipmentReturn(applicationId);
    final docSnap = await docRef.get();
    if ((docSnap.data()?['returnAccepted'] ?? false) as bool) {
      // doc updated, get back to applications
      _showSheetWith(true, null);
    } else {
      // error
      _showSheetWith(false, "Ошибка обновления статуса заявки");
    }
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
                  child: Text(success ? 'Оборудование успешно возвращено!' : "Ошибка возврата оборудования!", textAlign: TextAlign.center, style: TextStyle(
                      fontSize: 26, // Font size
                      fontWeight: FontWeight.bold, // Set font weight to bold
                    ),),
                ),
                Text(success ? "Заявка будет перемещена в историю заявок." : "Попробуйте позже"),  
                SizedBox(height: 14),
                ElevatedButton(
                  child: const Text('К списку заявок'),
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: 
                Text("Управление заявкой", 
                  style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold)
                )
              ),
              SizedBox(height: 20),
              Center(child: Image.asset("assets/images/${widget.application["equipmentItem"]["imgURL"]}", width: 200,  fit: BoxFit.fill,)),
              SizedBox(height: 30),
              Text("ID заявки:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text("${widget.application["id"] ?? "null"}"),
              Text("Дата создания:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(createDate((widget.application["dateCreated"] as Timestamp).toDate())),
              Text("ID сотрудника:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text("${widget.application["employeeId"] ?? "null"}"),
              Text("Cостояние аппаратуры:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text("${widget.application["equipmentState"] ?? "null"}"),
              Text("Дата возврата:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(createDate((widget.application["returnDate"] as Timestamp).toDate())),
              widget.application["accepted"] == true ? Row(children: [
                Text("Оборудование вовзвращено: ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(widget.application["returnAccepted"] == true ? "Да" : "Нет", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: widget.application["returnAccepted"] == true ? Colors.green : Colors.red[400]))
              ],) : Container(),
              // Spacer(),
              SizedBox(height: 30),
              Row(
                spacing: 12,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                ElevatedButton(
                  child: const Text('Удалить заявку'),
                  onPressed: () async {
                    final removed = await _removeApplication(widget.application["id"]);
                    if (!context.mounted) return;
                    if (removed  == true) {
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Ошибка: Заявка не была удалена!'), backgroundColor: const Color.fromARGB(255, 220, 76, 66)),
                      );
                    }
                  }
                ),
                (widget.application["returned"] == true && widget.application["returnAccepted"] == false) ? ElevatedButton(
                  child: const Text('Принять'),
                  onPressed: () {
                    _acceptEquipmentReturn(widget.application["id"]);
                  }
                ) : Container(),
      
              ],),
              
              SizedBox(height: 30)
            ] 
          )
      ),
    );
  }
}