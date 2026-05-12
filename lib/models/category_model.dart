class CategoryModel {
  final String kategoriId;
  final String userId;
  final String namaKategori;
  final String tipeKategori; // Pemasukan atau Pengeluaran

  CategoryModel({
    required this.kategoriId,
    required this.userId,
    required this.namaKategori,
    required this.tipeKategori,
  });
}