
part of 'firestore_services.dart';

// ? Employee Services 

extension EmployeeServices on CssLanFirestore {
  Future<DocumentReference<Object?>> addEmployee(String employeeId, String password) async {
    // Hash password before saving to database
    final hashedPassword = hashPassword(password);
    // Create new object of Employee
    var newEmployee = {
      'id': employeeId,
      'password': hashedPassword,
      'role': 'user',
      'department': "default" 
    };

    // Add a new document with a generated ID
    DocumentReference<Object?> employee = await db.collection("employees").add(newEmployee);
    print('DocumentSnapshot added with ID: ${employee.id}');
    return employee;
  }

  // Get an employee by ID
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getEmployees(String employeeId) async {
    QuerySnapshot<Map<String, dynamic>> employeesSnapshot = await db.collection("employees")
      .where('id', isEqualTo: employeeId).get();
    return employeesSnapshot.docs;
  }

  // Get employees by some field equal to passed value
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getEmployeesBy(String? field, String? value, {bool onlyUsers = false}) async {
    final end = '$value\uf8ff';
    // If not provided, get all employees
    if (field == null || value == null) { 
      if (onlyUsers == true) {
        QuerySnapshot<Map<String, dynamic>> allEmployees = await db.collection("employees").where("role", isEqualTo: "user").get();
        return allEmployees.docs;
      } else {
        QuerySnapshot<Map<String, dynamic>> allEmployees = await db.collection("employees").get();
        return allEmployees.docs;
      }
    }
    if (onlyUsers == true) {
      QuerySnapshot<Map<String, dynamic>> employeesSnapshot = await db.collection("employees")
      .where(field, isGreaterThanOrEqualTo: value)
      .where(field, isLessThanOrEqualTo: end)
      .where("role", isEqualTo: "user").get();
      return employeesSnapshot.docs;
    }

    QuerySnapshot<Map<String, dynamic>> employeesSnapshot = await db.collection("employees")
      .where(field, isGreaterThanOrEqualTo: value)
      .where(field, isLessThanOrEqualTo: end)
      .get();
      return employeesSnapshot.docs;
    
  }
}