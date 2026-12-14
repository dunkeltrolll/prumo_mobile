package com.prumo.prumo_mobile

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.ContextCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    companion object {
        private const val CHANNEL = "com.prumo.prumo_mobile/system"
        private const val EQ_CHANNEL = "com.prumo.prumo_mobile/equalizer"
        private const val DOWNLOAD_CHANNEL = "com.prumo.prumo_mobile/downloads"
        private const val BACKUP_CHANNEL = "com.prumo.prumo_mobile/backup"
        private const val ANALYZER_CHANNEL = "com.prumo.prumo_mobile/analyzer"
        private const val REQ_CREATE_BACKUP = 9401
        private const val REQ_OPEN_BACKUP = 9402
        private const val MAX_BACKUP_IMPORT_BYTES = 250L * 1024L * 1024L
        private const val ACTION_NOTIFICATION_CLICK =
            "com.ryanheise.audioservice.NOTIFICATION_CLICK"
    }

    private var systemChannel: MethodChannel? = null
    private var downloadChannel: MethodChannel? = null
    // Um gerenciador por deck do Mix (slot 0 = deck A, slot 1 = deck B).
    private val eqManagers = arrayOf(PrumoEqualizerManager(), PrumoEqualizerManager())

    private var pendingBackupResult: MethodChannel.Result? = null
    private var pendingBackupTempPath: String? = null
    private var pendingMediaNotificationClick: Boolean = false

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        if (intent?.action == ACTION_NOTIFICATION_CLICK) {
            pendingMediaNotificationClick = true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        systemChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "isIgnoringBatteryOptimizations" -> {
                    result.success(isIgnoringBatteryOptimizations())
                }
                "requestIgnoreBatteryOptimizations" -> {
                    result.success(requestIgnoreBatteryOptimizations())
                }
                "openBatteryOptimizationSettings" -> {
                    result.success(openBatteryOptimizationSettings())
                }
                "getNetworkState" -> {
                    result.success(getNetworkState())
                }
                "shareText" -> {
                    val text = call.argument<String>("text") ?: ""
                    result.success(shareText(text))
                }
                "consumePendingMediaNotificationClick" -> {
                    val had = pendingMediaNotificationClick
                    pendingMediaNotificationClick = false
                    result.success(had)
                }
                "updateHomeWidget" -> {
                    val title = call.argument<String>("title") ?: "Prumo"
                    val artist = call.argument<String>("artist") ?: "Nada tocando"
                    val coverPath = call.argument<String>("coverPath")
                    val isPlaying = call.argument<Boolean>("isPlaying") ?: false
                    try {
                        PrumoWidgetProvider.updateState(
                            applicationContext,
                            title = title,
                            artist = artist,
                            coverPath = coverPath,
                            isPlaying = isPlaying,
                        )
                    } catch (_: Exception) {}
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EQ_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "apply" -> {
                        val sessionId = call.argument<Int>("sessionId") ?: -1
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val rawBands = call.argument<List<Number>>("bandsDb") ?: emptyList()
                        val bands = rawBands.map { it.toDouble() }
                        val preAmpDb = call.argument<Number>("preAmpDb")?.toDouble() ?: 0.0
                        val rgBoostDb = call.argument<Number>("replayGainBoostDb")?.toDouble() ?: 0.0
                        val volumeBoostDb = call.argument<Number>("volumeBoostDb")?.toDouble() ?: 0.0
                        val slot = (call.argument<Int>("slot") ?: 0).coerceIn(0, 1)
                        val rawOffsets = call.argument<List<Number>>("mixOffsetsDb") ?: emptyList()
                        result.success(
                            eqManagers[slot].apply(
                                sessionId = sessionId,
                                enabled = enabled,
                                bandsDb = bands,
                                preAmpDb = preAmpDb,
                                replayGainBoostDb = rgBoostDb,
                                mixOffsetsDb = rawOffsets.map { it.toDouble() },
                                volumeBoostDb = volumeBoostDb,
                            )
                        )
                    }
                    "release" -> {
                        val slot = call.argument<Int>("slot")
                        if (slot == null) {
                            eqManagers.forEach { it.release() }
                        } else {
                            eqManagers[slot.coerceIn(0, 1)].release()
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ANALYZER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "analyze" -> {
                        val path = call.argument<String>("path") ?: ""
                        val buckets = call.argument<Int>("buckets") ?: 240
                        Thread {
                            val out = try {
                                PrumoAudioAnalyzer.analyze(path, buckets)
                            } catch (e: Throwable) {
                                mapOf("error" to e.javaClass.simpleName)
                            }
                            runOnUiThread { result.success(out) }
                        }.apply { priority = Thread.MIN_PRIORITY }.start()
                    }
                    else -> result.notImplemented()
                }
            }

        val dlChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOAD_CHANNEL)
        downloadChannel = dlChannel
        PrumoDownloadService.onTimeoutCallback = {
            runOnUiThread {
                dlChannel.invokeMethod("onDownloadServiceTimeout", null)
            }
        }
        dlChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startOrUpdateForeground" -> {
                    val title = call.argument<String>("title") ?: "Baixando música..."
                    val progress = call.argument<Int>("progress") ?: -1
                    val ok = startOrUpdateDownloadForeground(title, progress)
                    result.success(ok)
                }
                "stopForeground" -> {
                    stopDownloadForeground()
                    result.success(true)
                }
                "getAvailableBytes" -> {
                    result.success(PrumoMediaStoreHelper.getAvailableBytes())
                }
                "getDownloadsRootPath" -> {
                    result.success(PrumoMediaStoreHelper.getDownloadsRootPath())
                }
                "saveToMusicDownloads" -> {
                    val tempPath = call.argument<String>("tempPath") ?: ""
                    val artistFolder = call.argument<String>("artistFolder") ?: "Desconhecido"
                    val fileName = call.argument<String>("fileName") ?: "faixa.m4a"
                    val mimeType = call.argument<String>("mimeType") ?: "audio/mp4"
                    val title = call.argument<String>("title") ?: ""
                    val artist = call.argument<String>("artist") ?: ""
                    val album = call.argument<String>("album") ?: ""
                    Thread {
                        try {
                            val saved = PrumoMediaStoreHelper.saveAudioFile(
                                context = applicationContext,
                                tempPath = tempPath,
                                artistFolder = artistFolder,
                                fileName = fileName,
                                mimeType = mimeType,
                                title = title,
                                artist = artist,
                                album = album,
                            )
                            runOnUiThread { result.success(saved) }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("SAVE_ERROR", e.message ?: "Erro ao salvar arquivo.", null)
                            }
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "exportWithSaf" -> {
                        val tempPath = call.argument<String>("tempPath") ?: ""
                        val suggestedName = call.argument<String>("suggestedName")
                            ?: "prumo-backup.prumobackup"
                        if (pendingBackupResult != null) {
                            result.error("BUSY", "Outra operação de arquivo já está em andamento.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            pendingBackupResult = result
                            pendingBackupTempPath = tempPath
                            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "application/octet-stream"
                                putExtra(Intent.EXTRA_TITLE, suggestedName)
                            }
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, REQ_CREATE_BACKUP)
                        } catch (e: Exception) {
                            pendingBackupResult = null
                            pendingBackupTempPath = null
                            result.error("SAF_ERROR", e.message ?: "Não foi possível abrir o seletor.", null)
                        }
                    }
                    "pickBackupWithSaf" -> {
                        val destTempPath = call.argument<String>("destTempPath") ?: ""
                        if (pendingBackupResult != null) {
                            result.error("BUSY", "Outra operação de arquivo já está em andamento.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            pendingBackupResult = result
                            pendingBackupTempPath = destTempPath
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                            }
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, REQ_OPEN_BACKUP)
                        } catch (e: Exception) {
                            pendingBackupResult = null
                            pendingBackupTempPath = null
                            result.error("SAF_ERROR", e.message ?: "Não foi possível abrir o seletor.", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQ_CREATE_BACKUP || requestCode == REQ_OPEN_BACKUP) {
            val res = pendingBackupResult
            val tempPath = pendingBackupTempPath
            pendingBackupResult = null
            pendingBackupTempPath = null
            if (res == null || tempPath.isNullOrEmpty()) {
                super.onActivityResult(requestCode, resultCode, data)
                return
            }
            val uri = if (resultCode == RESULT_OK) data?.data else null
            if (uri == null) {
                res.success(mapOf("cancelled" to true))
                return
            }
            if (requestCode == REQ_CREATE_BACKUP) {
                Thread {
                    try {
                        val srcFile = java.io.File(tempPath)
                        var copied = 0L
                        contentResolver.openOutputStream(uri, "wt")?.use { out ->
                            srcFile.inputStream().use { input ->
                                copied = input.copyTo(out)
                            }
                            out.flush()
                        } ?: throw java.io.IOException("Não foi possível gravar no destino escolhido.")
                        runOnUiThread {
                            res.success(mapOf("cancelled" to false, "bytes" to copied))
                        }
                    } catch (e: Exception) {
                        runOnUiThread {
                            res.error("EXPORT_WRITE_ERROR", e.message ?: "Erro ao salvar backup.", null)
                        }
                    }
                }.start()
            } else {
                Thread {
                    try {
                        val dstFile = java.io.File(tempPath)
                        dstFile.parentFile?.mkdirs()
                        var copied = 0L
                        contentResolver.openInputStream(uri)?.use { input ->
                            dstFile.outputStream().use { out ->
                                val buf = ByteArray(64 * 1024)
                                while (true) {
                                    val n = input.read(buf)
                                    if (n <= 0) break
                                    copied += n
                                    if (copied > MAX_BACKUP_IMPORT_BYTES) {
                                        throw java.io.IOException("Arquivo grande demais para ser um backup do Prumo.")
                                    }
                                    out.write(buf, 0, n)
                                }
                                out.flush()
                            }
                        } ?: throw java.io.IOException("Não foi possível ler o arquivo escolhido.")
                        runOnUiThread {
                            res.success(mapOf("cancelled" to false, "path" to tempPath, "bytes" to copied))
                        }
                    } catch (e: Exception) {
                        try { java.io.File(tempPath).delete() } catch (_: Exception) {}
                        runOnUiThread {
                            res.error("IMPORT_READ_ERROR", e.message ?: "Erro ao ler backup.", null)
                        }
                    }
                }.start()
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun startOrUpdateDownloadForeground(title: String, progress: Int): Boolean {
        return try {
            val intent = Intent(this, PrumoDownloadService::class.java).apply {
                action = PrumoDownloadService.ACTION_START_OR_UPDATE
                putExtra(PrumoDownloadService.EXTRA_TITLE, title)
                putExtra(PrumoDownloadService.EXTRA_PROGRESS, progress)
            }
            ContextCompat.startForegroundService(this, intent)
            true
        } catch (_: Exception) {
            // ForegroundServiceStartNotAllowedException (Android 12+) ou restrição do SO.
            false
        }
    }

    private fun stopDownloadForeground() {
        try {
            val intent = Intent(this, PrumoDownloadService::class.java).apply {
                action = PrumoDownloadService.ACTION_STOP
            }
            startService(intent)
        } catch (_: Exception) {}
    }

    override fun onDestroy() {
        PrumoDownloadService.onTimeoutCallback = null
        eqManagers.forEach { it.release() }
        super.onDestroy()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == ACTION_NOTIFICATION_CLICK) {
            systemChannel?.invokeMethod("onMediaNotificationClick", null)
        }
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager ?: return false
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    @SuppressLint("BatteryLife")
    private fun requestIgnoreBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        if (isIgnoringBatteryOptimizations()) return true
        return try {
            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            openBatteryOptimizationSettings()
        }
    }

    private fun openBatteryOptimizationSettings(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        return try {
            val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun shareText(text: String): Boolean {
        if (text.isBlank()) return false
        return try {
            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
            }
            val chooser = Intent.createChooser(sendIntent, "Compartilhar")
            startActivity(chooser)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun getNetworkState(): Map<String, Boolean> {
        return try {
            val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as? ConnectivityManager
                ?: return mapOf("hasInternet" to true, "isWifi" to false)
            val network = cm.activeNetwork
                ?: return mapOf("hasInternet" to false, "isWifi" to false)
            val caps = cm.getNetworkCapabilities(network)
                ?: return mapOf("hasInternet" to false, "isWifi" to false)
            val hasInternet = caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
                caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
            val isWifi = caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) ||
                caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)
            mapOf("hasInternet" to hasInternet, "isWifi" to isWifi)
        } catch (_: Exception) {
            mapOf("hasInternet" to true, "isWifi" to false)
        }
    }
}
