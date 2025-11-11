package com.example.nfc_hce_demo

import android.nfc.NfcAdapter
import android.nfc.cardemulation.CardEmulation
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.example.nfc_hce_demo.hce.MyHostApduService

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.nfc_hce_demo/hce"
    private var cardEmulation: CardEmulation? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        val nfcAdapter = NfcAdapter.getDefaultAdapter(this)
        if (nfcAdapter != null) {
            cardEmulation = CardEmulation.getInstance(nfcAdapter)
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "setCardData" -> {
                    val data = call.argument<ByteArray>("data")
                    if (data != null) {
                        MyHostApduService.setCardData(data)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "Card data is null", null)
                    }
                }
                "getCardData" -> {
                    val data = MyHostApduService.getCardData()
                    result.success(data)
                }
                "clearCardData" -> {
                    MyHostApduService.setCardData(null)
                    result.success(true)
                }
                "isNfcEnabled" -> {
                    val enabled = nfcAdapter?.isEnabled == true
                    result.success(enabled)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
