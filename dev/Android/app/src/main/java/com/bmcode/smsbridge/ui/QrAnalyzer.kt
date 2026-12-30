package com.bmcode.smsbridge.ui

import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import com.google.zxing.BinaryBitmap
import com.google.zxing.DecodeHintType
import com.google.zxing.PlanarYUVLuminanceSource
import com.google.zxing.ReaderException
import com.google.zxing.common.HybridBinarizer
import com.google.zxing.qrcode.QRCodeReader

/** Busca un QR en cada imagen de la cámara. */
class QrAnalyzer(private val onRead: (String) -> Unit) : ImageAnalysis.Analyzer {

    override fun analyze(image: ImageProxy) {
        val content = image.use {
            // El primer plano trae los grises, que es lo único que necesita el lector.
            val plane = it.planes[0]
            val gray = ByteArray(plane.rowStride * it.height)
            plane.buffer.get(gray, 0, minOf(plane.buffer.remaining(), gray.size))
            decode(gray, plane.rowStride, it.width, it.height)
        }
        if (content != null) onRead(content)
    }

    internal companion object {
        private val HINTS = mapOf(DecodeHintType.TRY_HARDER to true)

        /** [rowStride] puede ser mayor que [width]: algunas cámaras rellenan el final de cada fila. */
        fun decode(gray: ByteArray, rowStride: Int, width: Int, height: Int): String? = try {
            val source = PlanarYUVLuminanceSource(gray, rowStride, height, 0, 0, width, height, false)
            QRCodeReader().decode(BinaryBitmap(HybridBinarizer(source)), HINTS).text
        } catch (e: ReaderException) {
            null
        }
    }
}
