library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csslan_tex/middleware/pass_hasher.dart';

part 'employee_services.dart';
part 'application_services.dart';
part 'equipment_services.dart';


class CssLanFirestore {
  
  final db = FirebaseFirestore.instance;

}