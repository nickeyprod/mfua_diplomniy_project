
part of 'firestore_services.dart';

// ? Application Services 

extension ApplicationServices on CssLanFirestore {
  Future<DocumentReference<Object?>> createNewApplicationFor(String employeeId, String equipmentId, String equipmentState, DateTime returnDate) async {
 
    // Create new object of Application
    var newApplication = {
      'employeeId': employeeId,
      'equipmentId': equipmentId,
      'accepted': false,
      'returned': false,
      'dateCreated': DateTime.now().toUtc(),
      'returnDate': returnDate,
      'equipmentState': equipmentState,
      "returnAccepted": false
    };

    // Add a new application for specific employee with specific equipment
    DocumentReference<Object?> appCreated = await db.collection("applications").add(newApplication);
    print('DocumentSnapshot added with ID: ${appCreated.id}');
    return appCreated;
  }

   // Get all applications by employee ID
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getUserApplications(String employeeId) async {
    QuerySnapshot<Map<String, dynamic>> applicationsSnapshot = await db.collection("applications")
      .where('employeeId', isEqualTo: employeeId).get();
    return applicationsSnapshot.docs;
  }

  // Get all accepted by user applications
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getUserAcceptedApplications(String employeeId) async {
    QuerySnapshot<Map<String, dynamic>> applicationsSnapshot = await db.collection("applications")
      .where('employeeId', isEqualTo: employeeId)
      .where('accepted', isEqualTo: true).get();
    return applicationsSnapshot.docs;
  }

  // Accept application by employee 
  Future<DocumentReference<Map<String, dynamic>>> acceptApplication(String applicationId) async {
    final applicationDoc = db.collection("applications").doc(applicationId);
    // Update only the specified field to true
    await applicationDoc.update({"accepted": true});
    return applicationDoc;
  }

  // Remove application By  ID
  Future<bool> removeApplication(String applicationId) async {
    await db.collection('applications').doc(applicationId).delete();
    final verify = await db.collection('applications').doc(applicationId).get();
    return !verify.exists;
  }

   // Update returned field by ID application 
   Future<DocumentReference<Map<String, dynamic>>>  userMakeEquipmentReturn(String applicationId) async {
    final applicationDoc = db.collection("applications").doc(applicationId);
    // Update only the specified field to true
    await applicationDoc.update({"returned": true});
    return applicationDoc;
  }

  // Update returned field by ID application 
  Future<DocumentReference<Map<String, dynamic>>>  acceptEquipmentReturn(String applicationId) async {
    final applicationDoc = db.collection("applications").doc(applicationId);
    // Update only the specified field to true
    await applicationDoc.update({"returnAccepted": true});
    return applicationDoc;
  }
}