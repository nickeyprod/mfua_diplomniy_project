
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:flutter/material.dart';

class ApplicationView extends StatefulWidget {
  const ApplicationView({super.key, required this.employeeID, required this.cssLanDB});

  final String employeeID;
  final CssLanFirestore cssLanDB;

  @override
  State<ApplicationView> createState() => _ApplicationViewState();
}

class _ApplicationViewState extends State<ApplicationView> {
  
  final TextEditingController _employeeIDInput = TextEditingController();
  final TextEditingController _equipmentStateInput = TextEditingController();

  QueryDocumentSnapshot<Map<String,dynamic>>? _selectedEquipment;
  DateTime? _returnDate;

  @override
  void initState() {
    super.initState();
    _loadAllEquipment(); // called when screen is built first time
  }

  void _loadAllEquipment() async {
    setState(() { 
      _loading = true;
      _employeeIDInput.text = widget.employeeID;
    });

    var listOfEquipment = await widget.cssLanDB.getEquipmentBy(null, null);

    setState(() {
      _equipmentList = listOfEquipment;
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
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(success ? 'Заявка успешно создана!' : "Ошибка создания заявки!",  style: TextStyle(
                    fontSize: 26, // Font size
                    fontWeight: FontWeight.bold, // Set font weight to bold
                  ),),
                Text("Сотрудник может найти ее в своем аккаунте"),  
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

  void _createApplication() async {
    
    // Check that apparature selected
    if (_selectedEquipment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: Вы не выбрали аппаратуру!'), backgroundColor: const Color.fromARGB(255, 220, 76, 66)),
      );
      return;
    } else if (_equipmentStateInput.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: Вы не заполнили состояние аппаратуры!'), backgroundColor: const Color.fromARGB(255, 220, 76, 66)),
      );
      return;
    } else if (_returnDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: Вы не указали дату возврата!'), backgroundColor: const Color.fromARGB(255, 220, 76, 66)),
      );
      return;
    }
    var equipmentID = _selectedEquipment?.id;
    if (equipmentID == null) {
      // Show error
      _showSheetWith(false, "Не найден ID оборудования!");
      return;
    }

    try {
      // Create Application
      var _ = await widget.cssLanDB.createNewApplicationFor(_employeeIDInput.text, equipmentID, _equipmentStateInput.text, _returnDate!);
      // Show when success
      _showSheetWith(true, null);
    } catch (e) {
      // Show error
      _showSheetWith(false, e.toString());
    }
       
  }

  bool _loading = true;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _equipmentList = [];
  

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(), // The date displayed when the picker opens
      firstDate: DateTime(2000), // The earliest selectable date
      lastDate: DateTime(2100), // The latest selectable date
    );
    if (picked != null) {
      // Do something with the selected date, e.g., update a Text widget
      setState(() {
        _returnDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _loading ? const Center(child: CircularProgressIndicator()) :
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 28.0),
                Text("Выдается сотруднику, ID:",
                  style: TextStyle(
                    fontSize: 16, // Font size
                    fontWeight: FontWeight.bold, // Set font weight to bold
                  ),
                ),
                SizedBox(height: 10.0),
                TextField(
                  enabled: false,
                  controller: _employeeIDInput,
                  decoration: InputDecoration(
                    hintText: 'ID сотрудника',
                    border: OutlineInputBorder(),
                  )
                ),
                SizedBox(height: 16.0),
                Text("Выберите аппаратуру:", 
                  style: TextStyle(
                    fontSize: 16, // Font size
                    fontWeight: FontWeight.bold, // Set font weight to bold
                  )
                ),
          
                DropdownButtonFormField<QueryDocumentSnapshot<Map<String,dynamic>>>(
                  isExpanded: true,
                  initialValue: _selectedEquipment,
                  items: _equipmentList.map((e) {
                    final name = (e.data()['name'] ?? '') as String;
                    return DropdownMenuItem<QueryDocumentSnapshot<Map<String,dynamic>>>(
                      value: e,
                      child: Text(name),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() { 
                    _selectedEquipment = v;
                    _equipmentStateInput.text = v?.data()["status"] ?? "";
                  }),
                ),
                
                SizedBox(height: 16.0),
                Text("Укажите состояние аппаратуры:", 
                  style: TextStyle(
                    fontSize: 16, // Font size
                    fontWeight: FontWeight.bold, // Set font weight to bold
                  )
                ),
                TextField(
                  controller: _equipmentStateInput,
                  decoration: InputDecoration(
                    hintText: 'Новое, царапины, вмятины и т.п.',
                    border: OutlineInputBorder(),
                  )
                ),
                SizedBox(height: 16.0),
                // Divider(),
                Row(
                  children: [
                    Text("Дата возврата:", 
                      style: TextStyle(
                        fontSize: 16, // Font size
                        fontWeight: FontWeight.bold, // Set font weight to bold
                      )
                    ),
                    SizedBox(width: 16.0),
                    
                    ElevatedButton(
                      onPressed: () => _selectDate(context),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0), // Example: horizontal and vertical padding
                      ),
                      child: const Text('Указать'),
                    ),
                  ]
                ),
                Text(_returnDate == null ? "Дата возврата не указана!" : "${_returnDate?.day.toString()}/${_returnDate?.month.toString()}/${_returnDate?.year.toString()} г.",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _returnDate == null ? Colors.red.shade400 : Colors.black
                  )
                ),
                Divider(),
                SizedBox(height: 6.0),
              ]
            ),
            Spacer(),
            ElevatedButton(
              onPressed: () => {
                _createApplication()
              },
              child: Text('Создать заявку'),
            ),
            SizedBox(height: 28.0)
          ]
        ),
      ),
    );
  }
}