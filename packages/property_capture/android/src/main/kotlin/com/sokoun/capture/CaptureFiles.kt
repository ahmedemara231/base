package com.sokoun.capture

import android.graphics.ImageFormat
import android.graphics.Rect
import android.graphics.YuvImage
import android.media.Image
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.security.MessageDigest

internal object CaptureFiles {
    fun sha(bytes: ByteArray) = MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
    fun atomic(file: File, bytes: ByteArray) {
        file.parentFile!!.mkdirs()
        val temp = File(file.path + ".pending")
        FileOutputStream(temp).use { it.write(bytes); it.fd.sync() }
        check(temp.renameTo(file)) { "Atomic capture commit failed" }
        val directory = android.system.Os.open(file.parentFile!!.path,
            android.system.OsConstants.O_RDONLY, 0)
        try { android.system.Os.fsync(directory) } finally { android.system.Os.close(directory) }
    }
    fun nv21(image: Image): ByteArray {
        val width = image.width; val height = image.height
        val output = ByteArray(width * height * 3 / 2)
        image.planes.forEachIndexed { index, plane ->
            val buffer = plane.buffer.duplicate(); val offset = buffer.position()
            val w = if (index == 0) width else width / 2
            val h = if (index == 0) height else height / 2
            for (y in 0 until h) for (x in 0 until w) {
                val target = if (index == 0) y * width + x else width * height + y * width + x * 2 + (if (index == 1) 1 else 0)
                output[target] = buffer.get(offset + y * plane.rowStride + x * plane.pixelStride)
            }
        }
        return output
    }
    fun quality(bytes: ByteArray, width: Int, height: Int): Map<String, Double> {
        val w = 160; val h = 120
        val pixels = DoubleArray(w*h) { i -> (bytes[(i/w * height/h) * width + (i%w * width/w)].toInt() and 255).toDouble() }
        var sum = 0.0; var square = 0.0; var count = 0
        for (y in 1 until h-1) for (x in 1 until w-1) {
            val i = y*w+x; val lap = pixels[i-1]+pixels[i+1]+pixels[i-w]+pixels[i+w]-4*pixels[i]
            sum += lap; square += lap*lap; count++
        }
        return mapOf("sharpness" to (square/count - (sum/count)*(sum/count)),
            "darkFraction" to pixels.count { it < 20 }.toDouble()/pixels.size,
            "clippedFraction" to pixels.count { it > 245 }.toDouble()/pixels.size)
    }
    fun persist(folder: File, pixels: ByteArray, width: Int, height: Int, metadata: JSONObject): Map<String, Any> {
        val id = metadata.getString("frameId")
        val output = java.io.ByteArrayOutputStream()
        check(YuvImage(pixels, ImageFormat.NV21, width, height, null).compressToJpeg(Rect(0,0,width,height), 95, output))
        val bytes = output.toByteArray()
        metadata.getJSONObject("image").put("sha256", sha(bytes))
        val image = File(folder, "$id.jpg"); val record = File(folder, "$id.json")
        atomic(image, bytes)
        atomic(record, metadata.toString().toByteArray())
        return mapOf("path" to image.path, "metadata" to metadata.toString())
    }
    fun recover(folder: File): List<Map<String, Any>> = folder.listFiles()?.filter { it.extension == "json" }?.mapNotNull { file ->
        try {
            val value = JSONObject(file.readText())
            val id = java.util.UUID.fromString(value.getString("frameId")).toString()
            val image = File(folder, id + ".jpg")
            if (sha(image.readBytes()) != value.getJSONObject("image").getString("sha256")) null
            else mapOf("path" to image.path, "metadata" to value.toString())
        } catch (_: Exception) { null }
    } ?: emptyList()
}
