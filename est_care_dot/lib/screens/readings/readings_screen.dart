import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReadingsScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ReadingsScreenState();
}

class _ReadingsScreenState extends State<ReadingsScreen> {
  final _hrCtrl = TextEditingController();
  final _sysCtrl = TextEditingController();
  final _diaCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _tempCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final _fs = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final uid = auth.currentUser!.uid;
    return Padding(
      padding: EdgeInsets.all(12),
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _fs.streamReadings(uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Center(child: Text('No readings yet'));
                final docs = (snapshot.data as dynamic).docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (c, i) {
                    final d = docs[i].data();
                    final ts = d['timestamp'] != null ? (d['timestamp'] as Timestamp).toDate().toString() : '';
                    return ListTile(
                      title: Text('HR: ${d['heartRate'] ?? '-'} bpm'),
                      subtitle: Text('\$ts\nBP: ${d['systolic']}/${d['diastolic']}'),
                    );
                  },
                );
              },
            ),
          ),

          ExpansionTile(
            title: Text('Add Reading'),
            children: [
              Row(children: [Expanded(child: TextField(controller: _hrCtrl, decoration: InputDecoration(labelText: 'Heart Rate'))), SizedBox(width:8), Expanded(child: TextField(controller: _spo2Ctrl, decoration: InputDecoration(labelText: 'SpO2')))]),
              Row(children: [Expanded(child: TextField(controller: _sysCtrl, decoration: InputDecoration(labelText: 'Systolic'))), SizedBox(width:8), Expanded(child: TextField(controller: _diaCtrl, decoration: InputDecoration(labelText: 'Diastolic')))]),
              Row(children: [Expanded(child: TextField(controller: _tempCtrl, decoration: InputDecoration(labelText: 'Temperature'))), SizedBox(width:8), Expanded(child: TextField(controller: _weightCtrl, decoration: InputDecoration(labelText: 'Weight')))]),
              TextField(controller: _notesCtrl, decoration: InputDecoration(labelText: 'Notes')),
              ElevatedButton(onPressed: () async {
                final reading = {
                  'heartRate': int.tryParse(_hrCtrl.text) ?? null,
                  'systolic': int.tryParse(_sysCtrl.text) ?? null,
                  'diastolic': int.tryParse(_diaCtrl.text) ?? null,
                  'spo2': int.tryParse(_spo2Ctrl.text) ?? null,
                  'temperature': double.tryParse(_tempCtrl.text) ?? null,
                  'weight': double.tryParse(_weightCtrl.text) ?? null,
                  'notes': _notesCtrl.text,
                  'timestamp': FieldValue.serverTimestamp(),
                  'enteredBy': uid,
                };
                await _fs.addReading(uid, reading);
                _hrCtrl.clear(); _sysCtrl.clear(); _diaCtrl.clear(); _spo2Ctrl.clear(); _tempCtrl.clear(); _weightCtrl.clear(); _notesCtrl.clear();
              }, child: Text('Save Reading')),
            ],
          )
        ],
      ),
    );
  }
}
