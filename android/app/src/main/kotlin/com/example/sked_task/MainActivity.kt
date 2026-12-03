package com.example.sked_task

import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread

/**
 * Además de mostrar Flutter, recibe los respaldos .json que se abren desde
 * otras apps. Flutter los pide con "takeFile" cuando está listo, y se le avisa
 * con "fileAvailable" si llega uno con la app ya abierta.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pendingFile: Uri? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Si Android recrea la pantalla, el archivo ya se atendió antes.
        if (savedInstanceState == null) storeFile(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (storeFile(intent)) channel?.invokeMethod("fileAvailable", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "takeFile") takeFile(result) else result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun storeFile(intent: Intent?): Boolean {
        if (intent?.action != Intent.ACTION_VIEW) return false
        // Al volver desde apps recientes se repite el último intent.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return false
        val uri = intent.data ?: return false
        // Solo contenido compartido por otras apps, nunca rutas de archivo.
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) return false
        pendingFile = uri
        return true
    }

    private fun takeFile(result: MethodChannel.Result) {
        val uri = pendingFile
        pendingFile = null
        if (uri == null) {
            result.success(null)
            return
        }
        thread {
            try {
                val content = readText(uri)
                runOnUiThread {
                    if (content != null) {
                        result.success(content)
                    } else {
                        result.error("too_large", "El archivo es demasiado grande para ser un respaldo.", null)
                    }
                }
            } catch (e: Exception) {
                runOnUiThread {
                    result.error("read_failed", "No se pudo leer el archivo. Descárgalo e inténtalo de nuevo.", e.message)
                }
            }
        }
    }

    /** Devuelve el texto del archivo, o null si supera el límite. */
    private fun readText(uri: Uri): String? {
        val input = contentResolver.openInputStream(uri) ?: throw IOException("Sin contenido")
        input.use {
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val count = it.read(buffer)
                if (count < 0) break
                if (output.size() + count > MAX_BYTES) return null
                output.write(buffer, 0, count)
            }
            return String(output.toByteArray(), Charsets.UTF_8)
        }
    }

    private companion object {
        const val CHANNEL = "sked_task/opened_file"
        const val MAX_BYTES = 20 * 1024 * 1024
    }
}
