package com.secondcareers.second_careers

import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Saves a file into the public Downloads folder and opens it afterwards.
 * Android 10+ goes through MediaStore.Downloads (no permission needed);
 * Android 9 and below writes to the public Download directory, which needs
 * WRITE_EXTERNAL_STORAGE (the Dart side asks before calling `save`).
 */
class DownloadsChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    private val worker = Executors.newSingleThreadExecutor()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "save" -> save(call, result)
            "open" -> result.success(open(call.argument<String>("uri"), call.argument<String>("mime")))
            else -> result.notImplemented()
        }
    }

    private fun save(call: MethodCall, result: MethodChannel.Result) {
        val bytes = call.argument<ByteArray>("bytes")
        val name = call.argument<String>("name")
        val mime = call.argument<String>("mime")
        if (bytes == null || name.isNullOrBlank() || mime == null) {
            result.error("bad_args", "bytes, name and mime are required", null)
            return
        }
        worker.execute {
            val outcome = runCatching {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) saveWithMediaStore(bytes, name, mime)
                else saveToDownloadDir(bytes, name, mime)
            }
            // MethodChannel results must be sent on the main thread.
            android.os.Handler(context.mainLooper).post {
                outcome.fold(
                    { result.success(it) },
                    { result.error("save_failed", it.message, null) },
                )
            }
        }
    }

    private fun saveWithMediaStore(bytes: ByteArray, name: String, mime: String): Map<String, Any?> {
        val resolver = context.contentResolver
        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, freeName(name) { nameTaken(it) })
            put(MediaStore.Downloads.MIME_TYPE, mime)
            put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val uri = resolver.insert(collection, values) ?: error("Could not create the file in Downloads")
        try {
            resolver.openOutputStream(uri)?.use { it.write(bytes) } ?: error("Could not open the new file")
            resolver.update(uri, ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        val columns = arrayOf(
            MediaStore.Downloads.DISPLAY_NAME,
            MediaStore.Downloads.SIZE,
            MediaStore.MediaColumns.DATA,
        )
        resolver.query(uri, columns, null, null, null)?.use { c ->
            if (c.moveToFirst()) {
                return mapOf(
                    "uri" to uri.toString(),
                    "name" to c.getString(0),
                    "size" to c.getLong(1),
                    "path" to c.getString(2),
                )
            }
        }
        error("The saved file cannot be read back")
    }

    private fun nameTaken(name: String): Boolean {
        val projection = arrayOf(MediaStore.Downloads._ID)
        val selection = "${MediaStore.Downloads.DISPLAY_NAME} = ? AND ${MediaStore.Downloads.RELATIVE_PATH} LIKE ?"
        val args = arrayOf(name, "${Environment.DIRECTORY_DOWNLOADS}%")
        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        return context.contentResolver.query(collection, projection, selection, args, null)
            ?.use { it.count > 0 } ?: false
    }

    @Suppress("DEPRECATION")
    private fun saveToDownloadDir(bytes: ByteArray, name: String, mime: String): Map<String, Any?> {
        val dir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!dir.exists() && !dir.mkdirs()) error("Could not open the Download folder")
        val file = File(dir, freeName(name) { File(dir, it).exists() })
        file.writeBytes(bytes)
        MediaScannerConnection.scanFile(context, arrayOf(file.absolutePath), arrayOf(mime), null)
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.downloads", file)
        return mapOf(
            "uri" to uri.toString(),
            "name" to file.name,
            "size" to file.length(),
            "path" to file.absolutePath,
        )
    }

    /** `name.xlsx`, or `name (1).xlsx`, `name (2).xlsx`... when [taken]. */
    private fun freeName(name: String, taken: (String) -> Boolean): String {
        if (!taken(name)) return name
        val dot = name.lastIndexOf('.')
        val base = if (dot > 0) name.substring(0, dot) else name
        val ext = if (dot > 0) name.substring(dot) else ""
        var n = 1
        while (taken("$base ($n)$ext")) n++
        return "$base ($n)$ext"
    }

    private fun open(uri: String?, mime: String?): Boolean {
        if (uri.isNullOrEmpty() || mime == null) return false
        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(Uri.parse(uri), mime)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return try {
            context.startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }
}
