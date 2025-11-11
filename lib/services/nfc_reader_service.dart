import 'package:nfc_manager/nfc_manager.dart';
import 'dart:typed_data';
import 'dart:async';

class NfcReaderService {
  /// Start listening untuk NFC tag
  static Future<Map<String, dynamic>?> startTagSession() async {
    try {
      bool isAvailable = await NfcManager.instance.isAvailable();
      if (!isAvailable) {
        return {'error': 'NFC tidak tersedia atau tidak aktif'};
      }

      final Completer<Map<String, dynamic>?> completer =
          Completer<Map<String, dynamic>?>();
      bool isReading = true;

      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
          NfcPollingOption.iso18092,
        },
        onDiscovered: (NfcTag tag) async {
          if (!isReading) return;
          isReading = false;

          try {
            // Extract data dari berbagai teknologi NFC
            Map<String, dynamic> data = {};

            // Access tag data using dynamic access (TagPigeon object)
            try {
              // ignore: invalid_use_of_protected_member
              final tagDataObj = tag.data;

              // Use dynamic access to get properties from TagPigeon
              {
                // Get ID using dynamic access
                try {
                  final id = (tagDataObj as dynamic).id as Uint8List?;
                  if (id != null) {
                    data['identifierHex'] = _bytesToHex(id);
                    data['handle'] = id.toList();
                  }
                } catch (e) {
                  // ID not available
                }

                // NfcA data
                try {
                  final nfcaObj = (tagDataObj as dynamic).nfca;
                  if (nfcaObj != null) {
                    final nfcaId =
                        (nfcaObj as dynamic).identifier as Uint8List?;
                    final nfcaAtqa = (nfcaObj as dynamic).atqa as Uint8List?;
                    final nfcaSak = (nfcaObj as dynamic).sak as int?;
                    if (nfcaId != null) {
                      data['nfca'] = {
                        'identifier': nfcaId.toList(),
                        'atqa': nfcaAtqa?.toList(),
                        'sak': nfcaSak,
                      };
                    }
                  }
                } catch (e) {
                  // Not NfcA tag
                }

                // NfcB data
                try {
                  final nfcbObj = (tagDataObj as dynamic).nfcb;
                  if (nfcbObj != null) {
                    final nfcbId =
                        (nfcbObj as dynamic).identifier as Uint8List?;
                    final nfcbAppData =
                        (nfcbObj as dynamic).applicationData as Uint8List?;
                    final nfcbProtoInfo =
                        (nfcbObj as dynamic).protocolInfo as Uint8List?;
                    if (nfcbId != null) {
                      data['nfcb'] = {
                        'identifier': nfcbId.toList(),
                        'applicationData': nfcbAppData?.toList(),
                        'protocolInfo': nfcbProtoInfo?.toList(),
                      };
                    }
                  }
                } catch (e) {
                  // Not NfcB tag
                }

                // NfcF data
                try {
                  final nfcfObj = (tagDataObj as dynamic).nfcf;
                  if (nfcfObj != null) {
                    final nfcfId =
                        (nfcfObj as dynamic).identifier as Uint8List?;
                    final nfcfSysCode =
                        (nfcfObj as dynamic).systemCode as Uint8List?;
                    if (nfcfId != null) {
                      data['nfcf'] = {
                        'identifier': nfcfId.toList(),
                        'systemCode': nfcfSysCode?.toList(),
                      };
                    }
                  }
                } catch (e) {
                  // Not NfcF tag
                }

                // NfcV data
                try {
                  final nfcvObj = (tagDataObj as dynamic).nfcv;
                  if (nfcvObj != null) {
                    final nfcvId =
                        (nfcvObj as dynamic).identifier as Uint8List?;
                    final nfcvDsfId = (nfcvObj as dynamic).dsfId as int?;
                    if (nfcvId != null) {
                      data['nfcv'] = {
                        'identifier': nfcvId.toList(),
                        'dsfid': nfcvDsfId,
                      };
                    }
                  }
                } catch (e) {
                  // Not NfcV tag
                }

                // NDEF data
                try {
                  final ndefObj = (tagDataObj as dynamic).ndef;
                  if (ndefObj != null) {
                    final cachedMsg = (ndefObj as dynamic).cachedMessage;
                    if (cachedMsg != null) {
                      final records = (cachedMsg as dynamic).records as List?;
                      if (records != null && records.isNotEmpty) {
                        List<String> payloads = [];
                        for (var record in records) {
                          try {
                            final payload =
                                (record as dynamic).payload as Uint8List?;
                            if (payload != null) {
                              payloads.add(String.fromCharCodes(payload));
                            }
                          } catch (e) {
                            // Skip invalid record
                          }
                        }
                        if (payloads.isNotEmpty) {
                          data['ndefPayloads'] = payloads;
                        }
                      }
                    }
                  }
                } catch (e) {
                  // Not NDEF tag
                }
              }
            } catch (e) {
              print('Error accessing tag data: $e');
            }

            await NfcManager.instance.stopSession();
            if (!completer.isCompleted) {
              completer.complete(data);
            }
          } catch (e) {
            print('Error processing tag: $e');
            await NfcManager.instance.stopSession();
            if (!completer.isCompleted) {
              completer.complete({'error': 'Error memproses tag: $e'});
            }
          }
        },
      );

      // Wait for tag to be discovered or timeout
      return await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          NfcManager.instance.stopSession();
          return {'error': 'Timeout: Kartu tidak ditemukan dalam 30 detik'};
        },
      );
    } catch (e) {
      print('Error starting NFC session: $e');
      return {'error': 'Error membaca kartu: $e'};
    }
  }

  /// Stop NFC session
  static Future<void> stopTagSession() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (e) {
      print('Error stopping NFC session: $e');
    }
  }

  /// Convert bytes to hex string
  static String _bytesToHex(Uint8List bytes) {
    return bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join(' ')
        .toUpperCase();
  }

  /// Convert hex string to bytes
  static Uint8List hexToBytes(String hex) {
    hex = hex.replaceAll(' ', '').replaceAll(':', '');
    List<int> bytes = [];
    for (int i = 0; i < hex.length; i += 2) {
      bytes.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return Uint8List.fromList(bytes);
  }

  /// Extract card data untuk HCE dari tag data
  static List<int>? extractCardDataForHce(Map<String, dynamic> tagData) {
    // Prioritas: identifierHex > nfca identifier > nfcb identifier > nfcf identifier
    if (tagData.containsKey('identifierHex')) {
      final hex = tagData['identifierHex'] as String;
      return hexToBytes(hex).toList();
    }

    if (tagData.containsKey('nfca')) {
      final nfca = tagData['nfca'] as Map<String, dynamic>;
      if (nfca.containsKey('identifier')) {
        final identifier = nfca['identifier'];
        if (identifier is List) {
          return identifier.map((e) => e as int).toList();
        } else if (identifier is Uint8List) {
          return identifier.toList();
        }
      }
    }

    if (tagData.containsKey('nfcb')) {
      final nfcb = tagData['nfcb'] as Map<String, dynamic>;
      if (nfcb.containsKey('identifier')) {
        final identifier = nfcb['identifier'];
        if (identifier is List) {
          return identifier.map((e) => e as int).toList();
        } else if (identifier is Uint8List) {
          return identifier.toList();
        }
      }
    }

    if (tagData.containsKey('nfcf')) {
      final nfcf = tagData['nfcf'] as Map<String, dynamic>;
      if (nfcf.containsKey('identifier')) {
        final identifier = nfcf['identifier'];
        if (identifier is List) {
          return identifier.map((e) => e as int).toList();
        } else if (identifier is Uint8List) {
          return identifier.toList();
        }
      }
    }

    return null;
  }
}
