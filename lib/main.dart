import 'dart:ui';

import 'package:flutter/material.dart';

import 'services/hce_service.dart';
import 'services/nfc_reader_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MagicCard - NFC HCE',
      debugShowCheckedModeBanner: false,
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
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const SplashWrapper(),
    );
  }
}

class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _showSplash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      child: _showSplash
          ? const SplashScreen(key: ValueKey('splash'))
          : const HomePage(key: ValueKey('home')),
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
      } else {
        _statusMessage = 'NFC siap digunakan.';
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
    if (!mounted) return;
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
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: colorScheme.primaryContainer.withOpacity(0.4),
              ),
              child: Icon(Icons.credit_card, color: colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MagicCard',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  'NFC & Host Card Emulation',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.color
                            ?.withOpacity(0.7),
                      ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan status NFC',
            onPressed: _checkNfcStatus,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.surfaceVariant.withOpacity(0.12),
              colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 90, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroCard(context, colorScheme),
                const SizedBox(height: 24),
                _buildStatusCard(context, colorScheme),
                const SizedBox(height: 20),
                _buildActionButtons(colorScheme),
                if (_currentCardData != null) ...[
                  const SizedBox(height: 20),
                  _buildCurrentCardDetails(colorScheme),
                ],
                const SizedBox(height: 20),
                _buildSavedCardSection(colorScheme),
                const SizedBox(height: 20),
                _buildInstructionSection(context, colorScheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, ColorScheme colorScheme) {
    final identifier = _currentCardData?['identifierHex'] as String?;
    final cardType =
        _currentCardData?['type'] as String? ?? 'Tempelkan kartu akses untuk memulai';
    final hasSavedCard = _savedCardData != null && _savedCardData!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [
            colorScheme.primary.withOpacity(0.95),
            colorScheme.secondary.withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.35),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MagicCard',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
          ),
          Text(
            'Virtual pass untuk akses cepat',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
          ),
          const SizedBox(height: 24),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF0F2027),
                    Color(0xFF203A43),
                    Color(0xFF2C5364),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Virtual Access',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Colors.white70,
                                  letterSpacing: 1.5,
                                ),
                          ),
                          const Icon(Icons.nfc, color: Colors.white70),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        identifier ?? 'Belum ada kartu',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cardType,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    ],
                  ),
                  Positioned(
                    right: -10,
                    top: -10,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -20,
                    bottom: -20,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildInfoChip(
                Icons.nfc,
                'NFC',
                _isNfcEnabled ? 'Aktif' : 'Nonaktif',
                colorScheme,
                inverse: true,
              ),
              _buildInfoChip(
                Icons.layers,
                'Tag',
                _currentCardData != null ? 'Terbaca' : 'Menunggu',
                colorScheme,
                inverse: true,
              ),
              _buildInfoChip(
                Icons.shield,
                'HCE',
                hasSavedCard ? 'Siap' : 'Belum siap',
                colorScheme,
                inverse: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, ColorScheme colorScheme) {
    final isEnabled = _isNfcEnabled;
    final gradientColors = isEnabled
        ? const [Color(0xFF56ab2f), Color(0xFFA8E063)]
        : const [Color(0xFFFF512F), Color(0xFFF09819)];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isEnabled ? Icons.wifi_tethering : Icons.wifi_tethering_off,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnabled ? 'NFC siap digunakan' : 'Aktifkan NFC terlebih dahulu',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  _statusMessage,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.15),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: _checkNfcStatus,
            icon: const Icon(Icons.refresh),
            label: const Text('Cek ulang'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ColorScheme colorScheme) {
    return Column(
      children: [
        SizedBox(
          height: 62,
          child: ElevatedButton.icon(
            onPressed: _isReading ? null : _readCard,
            icon: _isReading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.contactless),
            label: Text(
              _isReading ? 'Sedang membaca...' : 'Scan Kartu NFC',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              elevation: 6,
              shadowColor: colorScheme.primary.withOpacity(0.4),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed:
                    _currentCardData != null && !_isReading ? _saveCardForHce : null,
                icon: const Icon(Icons.save_alt),
                label: const Text('Simpan HCE'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _savedCardData != null ? _clearSavedCard : null,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Data'),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.errorContainer,
                  foregroundColor: colorScheme.onErrorContainer,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentCardDetails(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.data_object, color: colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Text(
                'Detail Kartu Terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_currentCardData!['identifierHex'] != null)
            _buildDataRow('ID (Hex)', _currentCardData!['identifierHex']),
          if (_currentCardData!['type'] != null)
            _buildDataRow('Tipe', _currentCardData!['type']),
          if (_currentCardData!['nfca'] != null)
            _buildDataRow(
              'NFC-A ID',
              _formatBytes(
                (_currentCardData!['nfca'] as Map)['identifier'] as List<int>?,
              ),
            ),
          if (_currentCardData!['nfcb'] != null)
            _buildDataRow(
              'NFC-B ID',
              _formatBytes(
                (_currentCardData!['nfcb'] as Map)['identifier'] as List<int>?,
              ),
            ),
          if (_currentCardData!['ndefPayloads'] != null)
            _buildDataRow(
              'NDEF Payloads',
              (_currentCardData!['ndefPayloads'] as List).join(', '),
            ),
        ],
      ),
    );
  }

  Widget _buildSavedCardSection(ColorScheme colorScheme) {
    final hasSavedCard = _savedCardData != null && _savedCardData!.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: hasSavedCard
              ? [colorScheme.secondaryContainer, colorScheme.primaryContainer]
              : [colorScheme.surfaceVariant, colorScheme.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.secondary.withOpacity(0.2),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  hasSavedCard ? Icons.shield_moon : Icons.shield_outlined,
                  color: hasSavedCard ? Colors.green.shade800 : Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Data Kartu untuk HCE',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: hasSavedCard ? Colors.green.shade900 : colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              _formatBytes(_savedCardData),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (!hasSavedCard)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Belum ada kartu yang tersimpan. Scan kartu lalu tekan "Simpan HCE".',
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInstructionSection(BuildContext context, ColorScheme colorScheme) {
    const steps = [
      'Tekan tombol "Scan Kartu NFC" dan dekatkan kartu fisik.',
      'Tunggu hingga data kartu muncul di layar.',
      'Tekan "Simpan HCE" untuk mengaktifkan emulasi.',
      'Buka Settings > NFC > Default payment app dan pilih MagicCard.',
      'Aktifkan NFC dan tempelkan HP ke reader untuk mencoba.',
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outline.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, color: colorScheme.primary),
              const SizedBox(width: 10),
              Text(
                'Cara Menggunakan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < steps.length; i++) ...[
            _buildInstructionStep('${i + 1}', steps[i], colorScheme),
            if (i != steps.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip(
    IconData icon,
    String label,
    String value,
    ColorScheme colorScheme, {
    bool inverse = false,
  }) {
    final background = inverse
        ? Colors.white.withOpacity(0.18)
        : colorScheme.surfaceVariant.withOpacity(0.6);
    final foreground = inverse ? Colors.white : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: inverse ? Colors.white24 : colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: foreground.withOpacity(0.7),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: foreground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionStep(
    String number,
    String text,
    ColorScheme colorScheme,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                colorScheme.primary.withOpacity(0.85),
                colorScheme.secondary.withOpacity(0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary,
              colorScheme.secondary,
              colorScheme.tertiary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.15),
                ),
                child: Icon(
                  Icons.credit_card,
                  size: 56,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Magic Card',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
              ),
              Text(
                'by Aditya NI',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white70,
                      letterSpacing: 1.1,
                    ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white.withOpacity(0.15),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.nfc, color: Colors.white70),
                    SizedBox(width: 12),
                    Text(
                      'NFC HCE Demo',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const SizedBox(
                width: 34,
                height: 34,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
