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
      title: 'MagicCard - NFC HCE',
      debugShowCheckedModeBanner: false, // Hilangkan tulisan "Debug"pe
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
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
    _safeSetState(() {
      _isNfcEnabled = enabled;
      if (!enabled) {
        _statusMessage = 'NFC tidak aktif. Silakan aktifkan NFC di pengaturan.';
      }
    });
  }

  Future<void> _loadSavedCardData() async {
    final data = await HceService.getCardData();
    _safeSetState(() {
      _savedCardData = data;
    });
  }

  Future<void> _readCard() async {
    if (!_isNfcEnabled) {
      _showMessage('NFC tidak aktif', isError: true);
      return;
    }

    _safeSetState(() {
      _isReading = true;
      _statusMessage = 'Tempelkan kartu ke belakang ponsel...';
    });

    try {
      final tagData = await NfcReaderService.startTagSession();

      if (tagData != null && tagData.containsKey('error')) {
        _safeSetState(() {
          _statusMessage = tagData['error'] as String;
          _isReading = false;
        });
        _showMessage(tagData['error'] as String, isError: true);
        return;
      }

      if (tagData != null) {
        _safeSetState(() {
          _currentCardData = tagData;
          _statusMessage = 'Kartu berhasil dibaca!';
          _isReading = false;
        });
        _showMessage('Kartu berhasil dibaca!');
      } else {
        _safeSetState(() {
          _statusMessage = 'Gagal membaca kartu';
          _isReading = false;
        });
      }
    } catch (e) {
      _safeSetState(() {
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
      _safeSetState(() {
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
      _safeSetState(() {
        _savedCardData = null;
        _statusMessage = 'Data kartu berhasil dihapus';
      });
      _showMessage('Data kartu berhasil dihapus');
    } else {
      _showMessage('Gagal menghapus data kartu', isError: true);
    }
  }

  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) {
      return;
    }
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
        title: const Row(
          children: [
            Icon(Icons.credit_card, size: 28),
            SizedBox(width: 12),
            Text(
              'MagicCard',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary,
                Theme.of(context).colorScheme.primaryContainer,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surfaceContainerHighest,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Card
              Card(
                elevation: 6,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: _isNfcEnabled
                          ? [Colors.green.shade50, Colors.green.shade100]
                          : [Colors.red.shade50, Colors.red.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _isNfcEnabled
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isNfcEnabled ? Icons.nfc : Icons.nfc_outlined,
                              color: _isNfcEnabled
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isNfcEnabled
                                      ? 'NFC Aktif'
                                      : 'NFC Tidak Aktif',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: _isNfcEnabled
                                        ? Colors.green.shade700
                                        : Colors.red.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _statusMessage,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Read Card Button
              Container(
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _isReading ? null : _readCard,
                  icon: _isReading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.credit_card, size: 28),
                  label: Text(
                    _isReading ? 'Membaca...' : 'Baca Kartu NFC',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Current Card Data
              if (_currentCardData != null) ...[
                Card(
                  elevation: 6,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade50, Colors.blue.shade100],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.credit_card,
                                color: Colors.blue.shade700,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Data Kartu yang Dibaca',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _saveCardForHce,
                            icon: const Icon(Icons.save, size: 24),
                            label: const Text(
                              'Simpan untuk HCE',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Saved Card Data for HCE
              Card(
                elevation: 6,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: _savedCardData != null
                          ? [Colors.green.shade50, Colors.green.shade100]
                          : [Colors.grey.shade200, Colors.grey.shade300],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _savedCardData != null
                                  ? Colors.green.shade100
                                  : Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _savedCardData != null
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: _savedCardData != null
                                  ? Colors.green.shade700
                                  : Colors.grey.shade600,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Data Kartu untuk HCE',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _formatBytes(_savedCardData),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (_savedCardData != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _clearSavedCard,
                            icon: const Icon(Icons.delete, size: 24),
                            label: const Text(
                              'Hapus Data',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                      if (_savedCardData == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Belum ada data kartu yang disimpan.\nBaca kartu terlebih dahulu dan simpan untuk HCE.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Info Card
              Card(
                elevation: 4,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade50, Colors.blue.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.info_outline,
                              color: Colors.blue.shade700,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Cara Menggunakan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildInstructionStep(
                        '1',
                        'Tekan tombol "Baca Kartu NFC"',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '2',
                        'Tempelkan kartu akses ke belakang ponsel',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '3',
                        'Setelah berhasil, tekan "Simpan untuk HCE"',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '4',
                        'Buka Settings > NFC > Default payment app',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '5',
                        'Pilih "MagicCard" sebagai default HCE service',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep('6', 'Pastikan NFC aktif'),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '7',
                        'Tempelkan HP ke NFC reader untuk membuka akses',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.blue.shade200,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: Colors.blue.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ),
      ],
    );
  }
}
