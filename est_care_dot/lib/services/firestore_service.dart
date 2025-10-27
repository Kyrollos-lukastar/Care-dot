import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  Future<void> addReading(String patientId, Map<String, dynamic> reading) async {
    final col = _fs.collection('patients').doc(patientId).collection('readings');
    await col.add(reading);
  }

  Stream<QuerySnapshot> streamReadings(String patientId) {
    return _fs.collection('patients').doc(patientId).collection('readings')
      .orderBy('timestamp', descending: true)
      .snapshots();
  }

  Future<void> createConsultation(Map<String, dynamic> data) async {
    await _fs.collection('consultations').add(data);
  }

  Stream<QuerySnapshot> streamChats(String chatId) {
    return _fs.collection('chats').doc(chatId).collection('messages').orderBy('timestamp').snapshots();
  }

  Future<void> sendMessage(String chatId, Map<String, dynamic> message) async {
    await _fs.collection('chats').doc(chatId).collection('messages').add(message);
  }
}
