package com.example.nfc_hce_demo.hce

import android.nfc.cardemulation.HostApduService
import android.os.Bundle
import android.util.Log
import java.util.Arrays

class MyHostApduService : HostApduService() {
    
    companion object {
        private const val TAG = "MyHostApduService"
        // AID untuk aplikasi kita (Application Identifier)
        private val AID = "F0010203040506".toByteArray()
        
        // Response untuk SELECT AID command
        private val SELECT_OK_SW = byteArrayOf(0x90.toByte(), 0x00.toByte())
        private val UNKNOWN_CMD_SW = byteArrayOf(0x00.toByte(), 0x00.toByte())
        
        // Shared data untuk menyimpan card data
        @JvmStatic
        private var _cardData: ByteArray? = null
        
        @JvmStatic
        fun setCardData(data: ByteArray?) {
            _cardData = data
            Log.d(TAG, "Card data updated: ${data?.let { bytesToHex(it) }}")
        }
        
        @JvmStatic
        fun getCardData(): ByteArray? = _cardData
        
        private fun bytesToHex(bytes: ByteArray): String {
            return bytes.joinToString("") { "%02X".format(it) }
        }
    }

    override fun processCommandApdu(commandApdu: ByteArray?, extras: Bundle?): ByteArray {
        if (commandApdu == null || commandApdu.isEmpty()) {
            return UNKNOWN_CMD_SW
        }

        val command = bytesToHex(commandApdu)
        Log.d(TAG, "Received APDU: $command")

        // SELECT command (CLA=00, INS=A4)
        if (commandApdu.size >= 4 && commandApdu[0] == 0x00.toByte() && commandApdu[1] == 0xA4.toByte()) {
            // Check if AID matches
            val aidLength = if (commandApdu.size > 5) commandApdu[5].toInt() and 0xFF else 0
            if (aidLength > 0 && commandApdu.size >= 6 + aidLength) {
                val receivedAid = commandApdu.sliceArray(6 until 6 + aidLength)
                if (Arrays.equals(receivedAid, AID)) {
                    Log.d(TAG, "AID matched, returning success")
                    return SELECT_OK_SW
                }
            }
        }

        // Jika ada card data yang tersimpan, kembalikan data tersebut
        val storedData = Companion.getCardData()
        if (storedData != null && storedData.isNotEmpty()) {
            // Untuk beberapa jenis kartu, kita perlu mengembalikan data sesuai format
            // Ini adalah implementasi dasar - bisa disesuaikan dengan jenis kartu spesifik
            Log.d(TAG, "Returning stored card data")
            return storedData + SELECT_OK_SW
        }

        // Default response
        Log.d(TAG, "Returning default success response")
        return SELECT_OK_SW
    }

    override fun onDeactivated(reason: Int) {
        Log.d(TAG, "Deactivated: $reason")
    }

    private fun bytesToHex(bytes: ByteArray): String {
        return bytes.joinToString("") { "%02X".format(it) }
    }
}

