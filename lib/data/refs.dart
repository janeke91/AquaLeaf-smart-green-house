import 'package:cloud_firestore/cloud_firestore.dart';

/// Id of the test greenhouse created by tools/seed.js.
/// In Week 4 it will come from users/{uid}.greenhouseId after login.
const String kGreenhouseId = 'gh1';

DocumentReference<Map<String, dynamic>> get greenhouseRef =>
    FirebaseFirestore.instance.collection('greenhouses').doc(kGreenhouseId);
