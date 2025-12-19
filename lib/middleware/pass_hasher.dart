import 'package:bcrypt/bcrypt.dart';
//! DANGER ZONE 

//? This checks and returns TRUE if password is valid, false otherwise
bool isPasswordValid(String clearPassword, String hashedPassword) {
  final bool isPasswordValid = BCrypt.checkpw(clearPassword, hashedPassword);
  return isPasswordValid;
}

//? This hashes new password and returns HASH 
String hashPassword(String clearPassword) {
  final String hashedPassword = BCrypt.hashpw(clearPassword, BCrypt.gensalt());
  // $2a$10$r6huirn1laq6UXBVu6ga9.sHca6sr6tQl3Tiq9LB6/6LMpR37XEGu
  return hashedPassword;
}