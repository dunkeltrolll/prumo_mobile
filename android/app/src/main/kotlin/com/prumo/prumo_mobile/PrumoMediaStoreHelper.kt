package com.prumo.prumo_mobile

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.provider.MediaStore
import java.io.File
import java.io.FileInputStream

/**
 * Grava arquivos baixados em `Music/Prumo Downloads/<Artista>/` sem sobrescrever
 * arquivos existentes:
 * - Android 10+ (API 29+): via `MediaStore.Audio.Media` com `IS_PENDING`.
 * - Android 9 e abaixo (API 24-28): diretamente na pasta pública `Music` + `MediaScannerConnection`.
 */
object PrumoMediaStoreHelper {
    private const val ROOT_SUBDIR = "Prumo Downloads"

    fun getAvailableBytes(): Long {
        return try {
            val path = Environment.getExternalStorageDirectory()
            val stat = StatFs(path.path)
            stat.availableBytes
        } catch (_: Exception) {
            -1L
        }
    }

    fun getDownloadsRootPath(): String {
        val musicDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MUSIC)
        return File(musicDir, ROOT_SUBDIR).absolutePath
    }

    fun saveAudioFile(
        context: Context,
        tempPath: String,
        artistFolder: String,
        fileName: String,
        mimeType: String,
        title: String,
        artist: String,
        album: String,
    ): Map<String, String> {
        val source = File(tempPath)
        if (!source.exists() || source.length() <= 0L) {
            throw IllegalStateException("Arquivo temporário ausente ou vazio.")
        }

        val safeFolder = artistFolder.ifBlank { "Desconhecido" }
        val rootPath = getDownloadsRootPath()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val relPath = "${Environment.DIRECTORY_MUSIC}/$ROOT_SUBDIR/$safeFolder/"
            val uniqueName = resolveUniqueNameForDir(File(File(rootPath), safeFolder), fileName)

            val resolver = context.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Audio.Media.DISPLAY_NAME, uniqueName)
                put(MediaStore.Audio.Media.MIME_TYPE, mimeType)
                put(MediaStore.Audio.Media.RELATIVE_PATH, relPath)
                put(MediaStore.Audio.Media.IS_MUSIC, 1)
                put(MediaStore.Audio.Media.TITLE, title)
                put(MediaStore.Audio.Media.ARTIST, artist)
                put(MediaStore.Audio.Media.ALBUM, album)
                put(MediaStore.Audio.Media.IS_PENDING, 1)
            }

            val uri = resolver.insert(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("Não foi possível criar entrada no MediaStore.")

            try {
                resolver.openOutputStream(uri)?.use { out ->
                    FileInputStream(source).use { inp ->
                        inp.copyTo(out, bufferSize = 64 * 1024)
                    }
                    out.flush()
                } ?: throw IllegalStateException("Não foi possível abrir fluxo de saída.")

                val done = ContentValues().apply {
                    put(MediaStore.Audio.Media.IS_PENDING, 0)
                }
                resolver.update(uri, done, null, null)

                // Consulta o caminho real gravado pelo MediaStore (para evitar duplicatas no scanner).
                var resolvedPath = File(File(rootPath, safeFolder), uniqueName).absolutePath
                try {
                    resolver.query(
                        uri,
                        arrayOf(MediaStore.Audio.Media.DATA, MediaStore.Audio.Media.DISPLAY_NAME),
                        null,
                        null,
                        null,
                    )?.use { cursor ->
                        if (cursor.moveToFirst()) {
                            val dataIdx = cursor.getColumnIndex(MediaStore.Audio.Media.DATA)
                            if (dataIdx >= 0) {
                                val p = cursor.getString(dataIdx)
                                if (!p.isNullOrBlank()) resolvedPath = p
                            }
                        }
                    }
                } catch (_: Exception) {}

                return mapOf(
                    "savedPath" to resolvedPath,
                    "displayName" to uniqueName,
                    "rootFolder" to rootPath,
                )
            } catch (e: Exception) {
                // Remove entrada pendente/corrompida se algo falhou.
                try {
                    resolver.delete(uri, null, null)
                } catch (_: Exception) {}
                throw e
            }
        } else {
            val targetDir = File(File(rootPath), safeFolder)
            if (!targetDir.exists()) targetDir.mkdirs()
            val uniqueName = resolveUniqueNameForDir(targetDir, fileName)
            val targetFile = File(targetDir, uniqueName)

            source.copyTo(targetFile, overwrite = false)
            MediaScannerConnection.scanFile(
                context,
                arrayOf(targetFile.absolutePath),
                arrayOf(mimeType),
                null,
            )
            return mapOf(
                "savedPath" to targetFile.absolutePath,
                "displayName" to uniqueName,
                "rootFolder" to rootPath,
            )
        }
    }

    private fun resolveUniqueNameForDir(dir: File, fileName: String): String {
        val dot = fileName.lastIndexOf('.')
        val base = if (dot > 0) fileName.substring(0, dot) else fileName
        val ext = if (dot > 0) fileName.substring(dot) else ""

        var candidate = fileName
        var counter = 2
        while (File(dir, candidate).exists() && counter < 1000) {
            candidate = "$base ($counter)$ext"
            counter++
        }
        return candidate
    }
}
