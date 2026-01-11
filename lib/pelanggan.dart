import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wisata.dart'; 

class Pelanggan {
  String id;
  String nama;
  String hp;
  TravelPackage? paketWisata;

  Pelanggan({
    required this.id,
    required this.nama,
    required this.hp,
    this.paketWisata,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nama': nama,
        'hp': hp,
        'paketId': paketWisata?.id, 
      };
}

class PelangganPage extends StatefulWidget {
  const PelangganPage({super.key});

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  final List<Pelanggan> _pelangganList = [];
  final namaController = TextEditingController();
  final hpController = TextEditingController();
  TravelPackage? _selectedPackage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    
    List<String>? rawWisata = prefs.getStringList('travel_storage');
    if (rawWisata != null) {
      samplePackages = rawWisata.map((s) => TravelPackage.fromJson(jsonDecode(s))).toList();
    }

    String? rawPelanggan = prefs.getString('pelanggan_storage');
    if (rawPelanggan != null) {
      List<dynamic> decoded = jsonDecode(rawPelanggan);
      setState(() {
        _pelangganList.clear();
        for (var item in decoded) {
          TravelPackage? matchedPackage;
          try {
            matchedPackage = samplePackages.firstWhere((p) => p.id == item['paketId']);
          } catch (e) {
            matchedPackage = null;
          }

          _pelangganList.add(Pelanggan(
            id: item['id'],
            nama: item['nama'],
            hp: item['hp'],
            paketWisata: matchedPackage,
          ));
        }
      });
    }
  }

  Future<void> _saveAllData() async {
    final prefs = await SharedPreferences.getInstance();
    String customerData = jsonEncode(_pelangganList.map((p) => p.toMap()).toList());
    await prefs.setString('pelanggan_storage', customerData);
    List<String> rawWisata = samplePackages.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList('travel_storage', rawWisata);
  }

  void _showFormPelanggan({Pelanggan? editData}) {
    if (editData != null) {
      namaController.text = editData.nama;
      hpController.text = editData.hp;
      _selectedPackage = editData.paketWisata;
    } else {
      namaController.clear();
      hpController.clear();
      _selectedPackage = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(editData == null ? 'Booking Baru' : 'Edit Booking', 
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              TextField(controller: namaController, decoration: const InputDecoration(labelText: 'Nama Pelanggan', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: hpController, decoration: const InputDecoration(labelText: 'No. WhatsApp', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
              const SizedBox(height: 10),
              DropdownButtonFormField<TravelPackage>(
                value: _selectedPackage,
                decoration: const InputDecoration(labelText: 'Pilih Destinasi', border: OutlineInputBorder()),
                items: samplePackages.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text('${p.title} (Sisa: ${p.quota})'),
                  );
                }).toList(),
                onChanged: (val) {
                  setModalState(() => _selectedPackage = val);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, padding: const EdgeInsets.all(15)),
                  onPressed: () {
                    if (namaController.text.isEmpty || _selectedPackage == null) return;
                    
                    setState(() {
                      if (editData == null) {
                        _pelangganList.add(Pelanggan(
                          id: DateTime.now().toString(),
                          nama: namaController.text,
                          hp: hpController.text,
                          paketWisata: _selectedPackage,
                        ));
                        _selectedPackage!.quota -= 1;
                      } else {
                        editData.paketWisata?.quota += 1;
                        editData.nama = namaController.text;
                        editData.hp = hpController.text;
                        editData.paketWisata = _selectedPackage;
                        _selectedPackage!.quota -= 1;
                      }
                    });
                    _saveAllData();
                    Navigator.pop(context);
                  },
                  child: const Text('Simpan Booking', style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pelanggan'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _pelangganList.isEmpty
          ? const Center(child: Text('Belum ada pelanggan yang booking'))
          : ListView.builder(
              itemCount: _pelangganList.length,
              itemBuilder: (ctx, i) {
                final p = _pelangganList[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.person, color: Colors.white)),
                    title: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Destinasi: ${p.paketWisata?.title ?? "Tidak ditemukan"}\nHP: ${p.hp}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showFormPelanggan(editData: p)),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              p.paketWisata?.quota += 1;
                              _pelangganList.removeAt(i);
                            });
                            _saveAllData();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormPelanggan(),
        backgroundColor: Colors.indigo,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}