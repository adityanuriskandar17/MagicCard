import 'package:flutter/material.dart';
import 'services/nfc_reader_service.dart';
import 'services/hce_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NFC HCE Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? _currentCardData;
  List<int>? _savedCardData;
  bool _isReading = false;
  bool _isNfcEnabled = false;
  String _statusMessage = 'Siap untuk membaca kartu';

  @override
  void initState() {
    super.initState();
    _checkNfcStatus();
    _loadSavedCardData();
  }

  Future<void> _checkNfcStatus() async {
    final enabled = await HceService.isNfcEnabled();
    setState(() {
      _isNfcEnabled = enabled;
      if (!enabled) {
        _statusMessage = 'NFC tidak aktif. Silakan aktifkan NFC di pengaturan.';
      }
    });
  }

  Future<void> _loadSavedCardData() async {
    final data = await HceService.getCardData();
    setState(() {
      _savedCardData = data;
    });
  }

  Future<void> _readCard() async {
    if (!_isNfcEnabled) {
      _showMessage('NFC tidak aktif', isError: true);
      return;
    }

    setState(() {
      _isReading = true;
      _statusMessage = 'Tempelkan kartu ke belakang ponsel...';
    });

    try {
      final tagData = await NfcReaderService.startTagSession();

      if (tagData != null && tagData.containsKey('error')) {
        setState(() {
          _statusMessage = tagData['error'] as String;
          _isReading = false;
        });
        _showMessage(tagData['error'] as String, isError: true);
        return;
      }

      if (tagData != null) {
        setState(() {
          _currentCardData = tagData;
          _statusMessage = 'Kartu berhasil dibaca!';
          _isReading = false;
        });
        _showMessage('Kartu berhasil dibaca!');
      } else {
        setState(() {
          _statusMessage = 'Gagal membaca kartu';
          _isReading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
        _isReading = false;
      });
      _showMessage('Error membaca kartu: $e', isError: true);
    }
  }

  Future<void> _saveCardForHce() async {
    if (_currentCardData == null) {
      _showMessage('Tidak ada data kartu untuk disimpan', isError: true);
      return;
    }

    final cardData = NfcReaderService.extractCardDataForHce(_currentCardData!);
    if (cardData == null || cardData.isEmpty) {
      _showMessage('Tidak dapat mengekstrak data kartu', isError: true);
      return;
    }

    final success = await HceService.setCardData(cardData);
    if (success) {
      setState(() {
        _savedCardData = cardData;
        _statusMessage = 'Data kartu berhasil disimpan untuk HCE!';
      });
      _showMessage('Data kartu berhasil disimpan untuk HCE!');
    } else {
      _showMessage('Gagal menyimpan data kartu', isError: true);
    }
  }

  Future<void> _clearSavedCard() async {
    final success = await HceService.clearCardData();
    if (success) {
      setState(() {
        _savedCardData = null;
        _statusMessage = 'Data kartu berhasil dihapus';
      });
      _showMessage('Data kartu berhasil dihapus');
    } else {
      _showMessage('Gagal menghapus data kartu', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatBytes(List<int>? bytes) {
    if (bytes == null || bytes.isEmpty) return 'Tidak ada data';
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NFC HCE Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isNfcEnabled ? Icons.nfc : Icons.nfc_outlined,
                          color: _isNfcEnabled ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isNfcEnabled ? 'NFC Aktif' : 'NFC Tidak Aktif',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _isNfcEnabled ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_statusMessage, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Read Card Button
            ElevatedButton.icon(
              onPressed: _isReading ? null : _readCard,
              icon: _isReading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.credit_card),
              label: Text(_isReading ? 'Membaca...' : 'Baca Kartu NFC'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Current Card Data
            if (_currentCardData != null) ...[
              Card(
                elevation: 2,
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Kartu yang Dibaca:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_currentCardData!['identifierHex'] != null)
                        _buildDataRow(
                          'ID (Hex)',
                          _currentCardData!['identifierHex'],
                        ),
                      if (_currentCardData!['type'] != null)
                        _buildDataRow('Tipe', _currentCardData!['type']),
                      if (_currentCardData!['nfca'] != null)
                        _buildDataRow(
                          'NFC-A ID',
                          _formatBytes(
                            (_currentCardData!['nfca'] as Map)['identifier']
                                as List<int>?,
                          ),
                        ),
                      if (_currentCardData!['nfcb'] != null)
                        _buildDataRow(
                          'NFC-B ID',
                          _formatBytes(
                            (_currentCardData!['nfcb'] as Map)['identifier']
                                as List<int>?,
                          ),
                        ),
                      if (_currentCardData!['ndefPayloads'] != null)
                        _buildDataRow(
                          'NDEF Payloads',
                          (_currentCardData!['ndefPayloads'] as List).join(
                            ', ',
                          ),
                        ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _saveCardForHce,
                        icon: const Icon(Icons.save),
                        label: const Text('Simpan untuk HCE'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Saved Card Data for HCE
            Card(
              elevation: 2,
              color: _savedCardData != null
                  ? Colors.green.shade50
                  : Colors.grey.shade200,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Data Kartu untuk HCE:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_savedCardData != null)
                          Icon(Icons.check_circle, color: Colors.green),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _formatBytes(_savedCardData),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                    if (_savedCardData != null) ...[
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _clearSavedCard,
                        icon: const Icon(Icons.delete),
                        label: const Text('Hapus Data'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                    if (_savedCardData == null)
                      const Text(
                        'Belum ada data kartu yang disimpan.\nBaca kartu terlebih dahulu dan simpan untuk HCE.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info Card
            Card(
              elevation: 1,
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Cara Menggunakan:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Tekan tombol "Baca Kartu NFC"\n'
                      '2. Tempelkan kartu akses ke belakang ponsel\n'
                      '3. Setelah berhasil, tekan "Simpan untuk HCE"\n'
                      '4. Buka Settings > NFC > Default payment app\n'
                      '5. Pilih "NFC HCE Demo" sebagai default HCE service\n'
                      '6. Pastikan NFC aktif\n'
                      '7. Tempelkan HP ke NFC reader untuk membuka akses',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
