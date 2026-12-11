import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() => runApp(const AngkringanApp());

// ===================== MODEL DATA =====================
class MenuItem {
  final String nama;
  final int harga;
  int jumlah;

  MenuItem({required this.nama, required this.harga, this.jumlah = 0});

  int get subtotal => harga * jumlah;

  // Salinan untuk nota, supaya tidak ikut berubah saat reset
  MenuItem salin() => MenuItem(nama: nama, harga: harga, jumlah: jumlah);
}

class Transaksi {
  final List<MenuItem> items;
  final int total;
  final String metode;
  final int dibayar;
  final int kembalian;
  final DateTime waktu;

  Transaksi({
    required this.items,
    required this.total,
    required this.metode,
    required this.dibayar,
    required this.kembalian,
    required this.waktu,
  });
}

// ===================== FUNGSI BANTU =====================
String rupiah(int angka) {
  final s = angka.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => '.',
      );
  return 'Rp $s';
}

String formatWaktu(DateTime t) {
  String d(int n) => n.toString().padLeft(2, '0');
  return '${d(t.day)}/${d(t.month)}/${t.year} ${d(t.hour)}:${d(t.minute)}';
}

// ===================== APLIKASI =====================
class AngkringanApp extends StatelessWidget {
  const AngkringanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Angkringan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      home: const KasirPage(),
    );
  }
}

// ===================== HALAMAN KASIR =====================
class KasirPage extends StatefulWidget {
  const KasirPage({super.key});

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  final List<MenuItem> _menu = [
    MenuItem(nama: 'Nasi Kucing', harga: 3000),
    MenuItem(nama: 'Sate Usus', harga: 2000),
    MenuItem(nama: 'Sate Telur Puyuh', harga: 2500),
    MenuItem(nama: 'Gorengan', harga: 1000),
    MenuItem(nama: 'Tempe Bacem', harga: 1500),
    MenuItem(nama: 'Es Teh', harga: 3000),
    MenuItem(nama: 'Teh Panas', harga: 2500),
    MenuItem(nama: 'Kopi Joss', harga: 5000),
    MenuItem(nama: 'Wedang Jahe', harga: 4000),
  ];

  int get _totalItem => _menu.fold(0, (sum, m) => sum + m.jumlah);
  int get _totalBayar => _menu.fold(0, (sum, m) => sum + m.subtotal);

  void _tambah(int i) => setState(() => _menu[i].jumlah++);

  void _kurang(int i) {
    if (_menu[i].jumlah > 0) setState(() => _menu[i].jumlah--);
  }

  void _reset() {
    setState(() {
      for (final m in _menu) {
        m.jumlah = 0;
      }
    });
  }

  Future<void> _checkout() async {
    final pesanan = _menu.where((m) => m.jumlah > 0).map((m) => m.salin()).toList();

    final selesai = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutPage(items: pesanan, total: _totalBayar),
      ),
    );

    // Jika pembayaran selesai, kosongkan pesanan
    if (selesai == true) _reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir Angkringan'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _menu.length,
        itemBuilder: (context, index) {
          final item = _menu[index];
          return Card(
            child: ListTile(
              title: Text(item.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(rupiah(item.harga)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    color: Colors.red,
                    onPressed: () => _kurang(index),
                  ),
                  SizedBox(
                    width: 24,
                    child: Text('${item.jumlah}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    color: Colors.green,
                    onPressed: () => _tambah(index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    final kosong = _totalItem == 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Item', style: TextStyle(fontSize: 16)),
                Text('$_totalItem', style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Bayar',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(rupiah(_totalBayar),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: kosong ? null : _reset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: kosong ? null : _checkout,
                    icon: const Icon(Icons.shopping_cart_checkout),
                    label: const Text('Check Out'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== HALAMAN CHECKOUT =====================
class CheckoutPage extends StatefulWidget {
  final List<MenuItem> items;
  final int total;

  const CheckoutPage({super.key, required this.items, required this.total});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final List<String> _metodeList = ['Tunai', 'QRIS', 'Transfer Bank', 'E-Wallet'];
  String _metode = 'Tunai';
  final TextEditingController _uangC = TextEditingController();

  @override
  void dispose() {
    _uangC.dispose();
    super.dispose();
  }

  int get _uangDiterima => int.tryParse(_uangC.text.replaceAll('.', '')) ?? 0;
  int get _kembalian => _uangDiterima - widget.total;

  Future<void> _bayar() async {
    int dibayar = widget.total;
    int kembalian = 0;

    if (_metode == 'Tunai') {
      if (_uangDiterima < widget.total) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uang yang diterima kurang dari total bayar')),
        );
        return;
      }
      dibayar = _uangDiterima;
      kembalian = _kembalian;
    }

    final transaksi = Transaksi(
      items: widget.items,
      total: widget.total,
      metode: _metode,
      dibayar: dibayar,
      kembalian: kembalian,
      waktu: DateTime.now(),
    );

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NotaPage(transaksi: transaksi)),
    );

    // Setelah nota ditutup, kembali ke kasir dan beri tanda selesai
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Out'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ringkasan Pesanan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...widget.items.map(
            (m) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(m.nama),
              subtitle: Text('${m.jumlah} x ${rupiah(m.harga)}'),
              trailing: Text(rupiah(m.subtotal)),
            ),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(rupiah(widget.total),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown)),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Metode Pembayaran',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          RadioGroup<String>(
            groupValue: _metode,
            onChanged: (v) => setState(() => _metode = v!),
            child: Column(
              children: _metodeList
                  .map((m) => RadioListTile<String>(
                        contentPadding: EdgeInsets.zero,
                        title: Text(m),
                        value: m,
                      ))
                  .toList(),
            ),
          ),
          if (_metode == 'Tunai') ...[
            const SizedBox(height: 8),
            TextField(
              controller: _uangC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Uang diterima',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text(
              _uangDiterima >= widget.total
                  ? 'Kembalian: ${rupiah(_kembalian)}'
                  : 'Kembalian: -',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _bayar,
            icon: const Icon(Icons.payments),
            label: const Text('Bayar Sekarang'),
          ),
        ],
      ),
    );
  }
}

// ===================== HALAMAN NOTA =====================
class NotaPage extends StatelessWidget {
  final Transaksi transaksi;

  const NotaPage({super.key, required this.transaksi});

  Future<void> _cetak() async {
    final doc = pw.Document();
    final t = transaksi;

    pw.Widget baris(String kiri, String kanan, {bool tebal = false}) {
      final gaya = pw.TextStyle(
          fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal, fontSize: 10);
      return pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [pw.Text(kiri, style: gaya), pw.Text(kanan, style: gaya)],
      );
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(12),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text('ANGKRINGAN',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            ),
            pw.Center(child: pw.Text('Nota Pembayaran', style: const pw.TextStyle(fontSize: 10))),
            pw.SizedBox(height: 6),
            pw.Text(formatWaktu(t.waktu), style: const pw.TextStyle(fontSize: 9)),
            pw.Divider(),
            ...t.items.expand((m) => [
                  pw.Text(m.nama, style: const pw.TextStyle(fontSize: 10)),
                  baris('  ${m.jumlah} x ${rupiah(m.harga)}', rupiah(m.subtotal)),
                  pw.SizedBox(height: 2),
                ]),
            pw.Divider(),
            baris('Total', rupiah(t.total), tebal: true),
            baris('Metode', t.metode),
            if (t.metode == 'Tunai') ...[
              baris('Tunai', rupiah(t.dibayar)),
              baris('Kembali', rupiah(t.kembalian)),
            ],
            pw.SizedBox(height: 10),
            pw.Center(
                child: pw.Text('Terima kasih!', style: const pw.TextStyle(fontSize: 10))),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    final t = transaksi;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nota Pembayaran'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Card(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Center(
                      child: Text('ANGKRINGAN',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    Center(child: Text(formatWaktu(t.waktu))),
                    const Divider(height: 24),
                    ...t.items.map(
                      (m) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('${m.nama}\n${m.jumlah} x ${rupiah(m.harga)}')),
                            Text(rupiah(m.subtotal)),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    _baris('Total', rupiah(t.total), tebal: true),
                    _baris('Metode', t.metode),
                    if (t.metode == 'Tunai') ...[
                      _baris('Tunai', rupiah(t.dibayar)),
                      _baris('Kembalian', rupiah(t.kembalian)),
                    ],
                    const SizedBox(height: 16),
                    const Center(child: Text('Terima kasih sudah mampir!')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _cetak,
                    icon: const Icon(Icons.print),
                    label: const Text('Cetak Nota'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.check),
                    label: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(String kiri, String kanan, {bool tebal = false}) {
    final gaya = TextStyle(
      fontSize: 16,
      fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(kiri, style: gaya), Text(kanan, style: gaya)],
      ),
    );
  }
}