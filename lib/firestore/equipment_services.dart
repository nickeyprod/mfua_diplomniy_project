part of 'firestore_services.dart';

// ? Equipment Services 

extension EquipmentServices on CssLanFirestore {
  // Add new Equipment
  Future<DocumentReference<Object?>> addEquipment(String name, String equipmentState, DateTime serviceDate) async {
 
    // Create new object of Equipment item
    var newEquipment = {
      'name': name,
      'equipmentState': equipmentState,
      'serviceDate': serviceDate
    };

    // Add a new document 
    DocumentReference<Object?> equipment = await db.collection("equipment").add(newEquipment);
    print('DocumentSnapshot added with ID: $newEquipment');
    return equipment;
  }

  // Get an equipment item by ID
  Future<DocumentSnapshot<Map<String, dynamic>> > getEquipment(String equipmentId) async {
    DocumentSnapshot<Map<String, dynamic>> documentSnapshot = await db.collection("equipment")
      .doc(equipmentId).get();
    return documentSnapshot;
  }

  // Get equipment by some field equal to passed value
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getEquipmentBy(String? field, String? value) async {
    final end = '$value\uf8ff';
    // If not provided, get all equipment
    if (field == null || value == null) { 
      QuerySnapshot<Map<String, dynamic>> allEquipment = await db.collection("equipment").get();
      return allEquipment.docs;
    }

    QuerySnapshot<Map<String, dynamic>> equipmentSnapshot = await db.collection("equipment")
      .where(field, isGreaterThanOrEqualTo: value)
      .where(field, isLessThanOrEqualTo: end)
      .get();
      return equipmentSnapshot.docs;
    
  }
}
