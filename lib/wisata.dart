import 'dart:io';
import 'dart:async';
import 'dart:convert'; 
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'share.dart'; 

List<TravelPackage> samplePackages = [];
void main() {
  runApp(const MaterialApp(
    home: PackageListPage(),
    debugShowCheckedModeBanner: false,
  ));
}


class TravelPackage {
  final String id;
  String title;
  String location;
  int price;
  int days;
  String description;
  String imageAsset;
  bool isLocalFile;
  int quota;
  final DateTime createdAt;

  TravelPackage({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.days,
    required this.description,
    required this.imageAsset,
    required this.quota,
    this.isLocalFile = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'location': location,
        'price': price,
        'days': days,
        'description': description,
        'imageAsset': imageAsset,
        'isLocalFile': isLocalFile,
        'quota': quota,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TravelPackage.fromJson(Map<String, dynamic> json) => TravelPackage(
        id: json['id'],
        title: json['title'],
        location: json['location'],
        price: json['price'],
        days: json['days'],
        description: json['description'],
        imageAsset: json['imageAsset'],
        isLocalFile: json['isLocalFile'],
        quota: json['quota'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class PackageListPage extends StatefulWidget {
  const PackageListPage({super.key});

  @override
  State<PackageListPage> createState() => _PackageListPageState();
}

class _PackageListPageState extends State<PackageListPage> {
  
  String searchText = '';
  String sortBy = 'Terbaru';
  String selectedCategory = 'Semua';
  final List<String> categories = ['Semua', 'Pantai', 'Gunung', 'Budaya', 'Kota'];

  final PageController _bannerController = PageController();
final List<Map<String, dynamic>> banners = [
  {
    'color': Colors.deepOrange, 
    'title': 'Flash Sale Bromo', 
    'desc': 'Hemat budget liburan.', 
    'image': 'https://images.unsplash.com/photo-1544450181-11af58421ee1?w=500',
    'rotation': 3.14159, 
  },
  {
    'color': Colors.indigo, 
    'title': 'Promo Awal Tahun', 
    'desc': 'Diskon hingga 30%!', 
    'image': 'assets/images/jogja.jpg',
    'rotation': 3.14159, 
  },
];
  final titleController = TextEditingController();
  final locationController = TextEditingController();
  final priceController = TextEditingController();
  final daysController = TextEditingController();
  final quotaController = TextEditingController();
  final descController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadDataFromHP(); 
    
    Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_bannerController.hasClients) {
        int nextPage = (_bannerController.page?.toInt() ?? 0) + 1;
        if (nextPage >= banners.length) nextPage = 0;
        _bannerController.animateToPage(nextPage, duration: const Duration(milliseconds: 800), curve: Curves.easeInOut);
      }
    });
  }


  Future<void> _saveDataToHP() async {
    final prefs = await SharedPreferences.getInstance();
    // Ubah List Objek menjadi List String JSON
    List<String> rawData = samplePackages.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList('travel_storage', rawData);
  }

  Future<void> _loadDataFromHP() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? rawData = prefs.getStringList('travel_storage');
    
    if (rawData != null && rawData.isNotEmpty) {
      setState(() {
        samplePackages = rawData.map((s) => TravelPackage.fromJson(jsonDecode(s))).toList();
      });
    } else {
      setState(() {
        samplePackages = [
          TravelPackage(
            id: '1',
            title: 'Eksotisme Raja Ampat',
            location: 'Papua Barat',
            price: 8500000,
            days: 5,
            quota: 10,
            description: 'Menjelajahi surga bawah laut terbaik dunia.',
            imageAsset: 'https://images.unsplash.com/photo-1516690561799-46d8f74f90f6?q=80&w=500',
            createdAt: DateTime.now(),
          ),
        ];
      });
    }
  }


  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) setState(() => _selectedImage = File(pickedFile.path));
  }

  void _showDetail(TravelPackage p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, 
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8, 
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                      child: p.isLocalFile 
                        ? Image.file(File(p.imageAsset), height: 300, width: double.infinity, fit: BoxFit.cover)
                        : Image.network(p.imageAsset, height: 300, width: double.infinity, fit: BoxFit.cover),
                    ),
                    Positioned(
                      right: 20,
                      top: 20,
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.9),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 5),
                                Text(p.location, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => TravelShareService.sharePackage(p),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.share, size: 18),
                            label: const Text("Share"),
                          ),
                        ],
                      ),
                      const Divider(height: 40),
                      // Info Row
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildInfoColumn('Harga', 'Rp ${p.price}'),
                            _buildInfoColumn('Durasi', '${p.days} Hari'),
                            _buildInfoColumn('Kuota', '${p.quota} Pack'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text('Deskripsi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                        p.description, 
                        style: const TextStyle(height: 1.6, color: Colors.black87, fontSize: 15),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: const Text("Tutup Detail", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          const Text('Urutkan Berdasarkan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          _buildSortTile('Terbaru', Icons.new_releases),
          _buildSortTile('Harga Tertinggi', Icons.arrow_upward),
          _buildSortTile('Harga Terendah', Icons.arrow_downward),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSortTile(String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: sortBy == value ? Colors.indigo : Colors.grey),
      title: Text(value),
      onTap: () { setState(() => sortBy = value); Navigator.pop(context); },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<TravelPackage> displayList = samplePackages.where((p) {
      final matchesSearch = p.title.toLowerCase().contains(searchText.toLowerCase());
      final matchesCategory = selectedCategory == 'Semua' || 
          p.description.toLowerCase().contains(selectedCategory.toLowerCase());
      return matchesSearch && matchesCategory;
    }).toList();

    if (sortBy == 'Harga Tertinggi') displayList.sort((a, b) => b.price.compareTo(a.price));
    else if (sortBy == 'Harga Terendah') displayList.sort((a, b) => a.price.compareTo(b.price));
    else displayList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 80, floating: true, pinned: true,
            backgroundColor: Colors.white,
            title: const Text('Mau Liburan Ke Mana?', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18)),
            actions: [IconButton(onPressed: _showSortOptions, icon: const Icon(Icons.tune, color: Colors.indigo))],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 180,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: banners.length,
                    itemBuilder: (ctx, i) => _buildPromotionBanner(banners[i]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: TextField(
                    onChanged: (v) => setState(() => searchText = v),
                    decoration: InputDecoration(
                      hintText: 'Cari destinasi...',
                      prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20),
                    itemCount: categories.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(categories[i]),
                        selected: selectedCategory == categories[i],
                        onSelected: (v) => setState(() => selectedCategory = categories[i]),
                        selectedColor: Colors.indigo,
                        labelStyle: TextStyle(color: selectedCategory == categories[i] ? Colors.white : Colors.black),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 10), child: Text('Rekomendasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((ctx, i) => _buildTravelCard(displayList[i]), childCount: displayList.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        onPressed: () => _showFormDialog(),
        label: const Text('Paket Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPromotionBanner(Map b) {
    return Container(
      margin: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: b['color'], borderRadius: BorderRadius.circular(20), image: DecorationImage(image: NetworkImage(b['image']), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken))),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(b['title'], style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(b['desc'], style: const TextStyle(color: Colors.white70)),
        ]),
      ),
    );
  }
Widget _buildTravelCard(TravelPackage p) {
    return InkWell(
      onTap: () => _showDetail(p),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), 
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)
          ]
        ),
        child: Row( 
          children: [
            // Gambar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: p.isLocalFile 
                ? Image.file(File(p.imageAsset), width: 70, height: 70, fit: BoxFit.cover) 
                : Image.network(p.imageAsset, width: 70, height: 70, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            // Info Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('Rp ${p.price}', style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600)),
                  Text('Sisa Kuota: ${p.quota}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      constraints: const BoxConstraints(), 
                      padding: const EdgeInsets.all(8),
                      icon: const Icon(Icons.share, color: Colors.green, size: 20),
                      onPressed: () => TravelShareService.sharePackage(p),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                      onPressed: () => _showFormDialog(package: p),
                    ),
                  ],
                ),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  onPressed: () {
                    setState(() => samplePackages.remove(p));
                    _saveDataToHP();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  void _showFormDialog({TravelPackage? package}) {
    final isEdit = package != null;
    if (isEdit) {
      titleController.text = package.title;
      locationController.text = package.location;
      priceController.text = package.price.toString();
      quotaController.text = package.quota.toString();
      descController.text = package.description;
    } else {
      titleController.clear(); locationController.clear(); priceController.clear();
      quotaController.clear(); descController.clear(); _selectedImage = null;
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEdit ? 'Edit Paket' : 'Tambah Paket'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () async { await _pickImage(); setDialogState(() {}); },
                  child: Container(
                    height: 100, width: double.infinity, color: Colors.grey[200],
                    child: _selectedImage != null 
                      ? Image.file(_selectedImage!, fit: BoxFit.cover) 
                      : (isEdit && package.isLocalFile 
                          ? Image.file(File(package.imageAsset), fit: BoxFit.cover)
                          : (isEdit ? Image.network(package.imageAsset, fit: BoxFit.cover) : const Icon(Icons.camera_alt))),
                  ),
                ),
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Nama Paket')),
                TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Lokasi')),
                TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Harga'), keyboardType: TextInputType.number),
                TextField(controller: quotaController, decoration: const InputDecoration(labelText: 'Kuota'), keyboardType: TextInputType.number),
                TextField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Deskripsi Lengkap')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  if (isEdit) {
                    package.title = titleController.text;
                    package.location = locationController.text;
                    package.price = int.parse(priceController.text);
                    package.quota = int.parse(quotaController.text);
                    package.description = descController.text;
                    if (_selectedImage != null) {
                      package.imageAsset = _selectedImage!.path;
                      package.isLocalFile = true;
                    }
                  } else {
                    samplePackages.add(TravelPackage(
                      id: DateTime.now().toString(),
                      title: titleController.text,
                      location: locationController.text,
                      price: int.parse(priceController.text),
                      days: 3,
                      quota: int.parse(quotaController.text),
                      description: descController.text,
                      imageAsset: _selectedImage?.path ?? 'https://via.placeholder.com/150',
                      isLocalFile: _selectedImage != null,
                      createdAt: DateTime.now(),
                    ));
                  }
                });
                _saveDataToHP(); 
                Navigator.pop(context);
              }, 
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}