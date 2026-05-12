class TransactionModel {
  final String transaksiId;
  final String userId;
  final String kategoriId;
  final DateTime tanggal;
  final String tipeTransaksi;
  final double jumlah;
  final String deskripsi;

  TransactionModel({
    required this.transaksiId,
    required this.userId,
    required this.kategoriId,
    required this.tanggal,
    required this.tipeTransaksi,
    required this.jumlah,
    required this.deskripsi,
  });
}