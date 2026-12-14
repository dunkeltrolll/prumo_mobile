package com.prumo.prumo_mobile

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Build
import java.nio.ByteOrder
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.exp
import kotlin.math.ln
import kotlin.math.log2
import kotlin.math.max
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

/**
 * Analisador offline de faixas locais para o Mix de playlist:
 * - Forma de onda (picos normalizados por segmento) para o editor de transições.
 * - Estimativa de BPM (envelope de onsets + autocorrelação).
 * - Estimativa de tom (cromagrama via FFT + perfis de Krumhansl-Schmuckler).
 *
 * Decodifica com `MediaExtractor` + `MediaCodec` (sem bibliotecas nativas extras),
 * sempre em thread de fundo. Nunca altera o arquivo.
 */
object PrumoAudioAnalyzer {
    private const val ANALYSIS_RATE = 11025
    private const val MAX_ANALYSIS_SECONDS = 150
    private const val ENVELOPE_HOP = 110 // ~100 quadros/s a 11025 Hz
    private const val FFT_SIZE = 4096

    private val NOTE_NAMES = arrayOf("C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B")

    // Perfis de Krumhansl-Kessler.
    private val MAJOR_PROFILE = doubleArrayOf(6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88)
    private val MINOR_PROFILE = doubleArrayOf(6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17)

    fun analyze(path: String, buckets: Int): Map<String, Any?> {
        val safeBuckets = buckets.coerceIn(32, 1200)
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            extractor.setDataSource(path)
            var trackIndex = -1
            var format: MediaFormat? = null
            for (i in 0 until extractor.trackCount) {
                val f = extractor.getTrackFormat(i)
                val mime = f.getString(MediaFormat.KEY_MIME) ?: continue
                if (mime.startsWith("audio/")) {
                    trackIndex = i
                    format = f
                    break
                }
            }
            if (trackIndex < 0 || format == null) {
                return mapOf("error" to "no_audio_track")
            }
            extractor.selectTrack(trackIndex)
            val mime = format.getString(MediaFormat.KEY_MIME)!!
            var sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            var channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT).coerceAtLeast(1)
            val durationUs = if (format.containsKey(MediaFormat.KEY_DURATION)) {
                format.getLong(MediaFormat.KEY_DURATION)
            } else {
                0L
            }
            if (durationUs <= 0L) {
                return mapOf("error" to "unknown_duration")
            }

            val dec = MediaCodec.createDecoderByType(mime)
            codec = dec
            dec.configure(format, null, null, 0)
            dec.start()

            val peaks = FloatArray(safeBuckets)
            val bucketUs = durationUs.toDouble() / safeBuckets
            var floatPcm = false

            val maxAnalysisSamples = ANALYSIS_RATE * MAX_ANALYSIS_SECONDS
            val analysis = FloatArray(maxAnalysisSamples)
            var analysisCount = 0
            var decimAcc = 0.0
            var decimSum = 0.0
            var decimN = 0

            val info = MediaCodec.BufferInfo()
            var inputDone = false
            var outputDone = false
            val timeoutUs = 10_000L
            var idleLoops = 0

            while (!outputDone) {
                if (!inputDone) {
                    val inIndex = dec.dequeueInputBuffer(timeoutUs)
                    if (inIndex >= 0) {
                        val inBuf = dec.getInputBuffer(inIndex)
                        val size = if (inBuf != null) extractor.readSampleData(inBuf, 0) else -1
                        if (size < 0) {
                            dec.queueInputBuffer(inIndex, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            inputDone = true
                        } else {
                            dec.queueInputBuffer(inIndex, 0, size, extractor.sampleTime, 0)
                            extractor.advance()
                        }
                    }
                }

                val outIndex = dec.dequeueOutputBuffer(info, timeoutUs)
                when {
                    outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        val of = dec.outputFormat
                        if (of.containsKey(MediaFormat.KEY_SAMPLE_RATE)) sampleRate = of.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                        if (of.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) channels = of.getInteger(MediaFormat.KEY_CHANNEL_COUNT).coerceAtLeast(1)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && of.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
                            floatPcm = of.getInteger(MediaFormat.KEY_PCM_ENCODING) == android.media.AudioFormat.ENCODING_PCM_FLOAT
                        }
                    }
                    outIndex >= 0 -> {
                        idleLoops = 0
                        val outBuf = dec.getOutputBuffer(outIndex)
                        if (outBuf != null && info.size > 0) {
                            outBuf.position(info.offset)
                            outBuf.limit(info.offset + info.size)
                            outBuf.order(ByteOrder.LITTLE_ENDIAN)
                            val frameStep = 1.0 / sampleRate
                            val decimRatio = sampleRate.toDouble() / ANALYSIS_RATE
                            val baseUs = info.presentationTimeUs
                            if (floatPcm) {
                                val fb = outBuf.asFloatBuffer()
                                val frames = fb.remaining() / channels
                                for (fi in 0 until frames) {
                                    var mono = 0f
                                    for (c in 0 until channels) mono += fb.get()
                                    mono /= channels
                                    val tUs = baseUs + (fi * frameStep * 1_000_000.0).toLong()
                                    val b = (tUs / bucketUs).toInt().coerceIn(0, safeBuckets - 1)
                                    val a = abs(mono)
                                    if (a > peaks[b]) peaks[b] = a
                                    if (analysisCount < maxAnalysisSamples) {
                                        decimSum += mono; decimN++; decimAcc += 1.0
                                        if (decimAcc >= decimRatio) {
                                            analysis[analysisCount++] = (decimSum / decimN).toFloat()
                                            decimAcc -= decimRatio; decimSum = 0.0; decimN = 0
                                        }
                                    }
                                }
                            } else {
                                val sb = outBuf.asShortBuffer()
                                val frames = sb.remaining() / channels
                                for (fi in 0 until frames) {
                                    var mono = 0f
                                    for (c in 0 until channels) mono += sb.get() / 32768f
                                    mono /= channels
                                    val tUs = baseUs + (fi * frameStep * 1_000_000.0).toLong()
                                    val b = (tUs / bucketUs).toInt().coerceIn(0, safeBuckets - 1)
                                    val a = abs(mono)
                                    if (a > peaks[b]) peaks[b] = a
                                    if (analysisCount < maxAnalysisSamples) {
                                        decimSum += mono; decimN++; decimAcc += 1.0
                                        if (decimAcc >= decimRatio) {
                                            analysis[analysisCount++] = (decimSum / decimN).toFloat()
                                            decimAcc -= decimRatio; decimSum = 0.0; decimN = 0
                                        }
                                    }
                                }
                            }
                        }
                        dec.releaseOutputBuffer(outIndex, false)
                        if ((info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                            outputDone = true
                        }
                    }
                    else -> {
                        if (inputDone) {
                            idleLoops++
                            if (idleLoops > 300) outputDone = true // proteção contra decoders travados
                        }
                    }
                }
            }

            // Normaliza picos.
            var maxPeak = 0f
            for (v in peaks) if (v > maxPeak) maxPeak = v
            val normPeaks = ArrayList<Double>(safeBuckets)
            for (v in peaks) {
                normPeaks.add(if (maxPeak > 0f) (v / maxPeak).toDouble() else 0.0)
            }

            val bpm = if (analysisCount > ANALYSIS_RATE * 10) estimateBpm(analysis, analysisCount) else null
            val key = if (analysisCount > ANALYSIS_RATE * 10) estimateKey(analysis, analysisCount) else null

            return mapOf(
                "peaks" to normPeaks,
                "durationMs" to (durationUs / 1000L),
                "bpm" to bpm,
                "key" to key,
            )
        } catch (e: Exception) {
            return mapOf("error" to (e.javaClass.simpleName))
        } finally {
            try { codec?.stop() } catch (_: Exception) {}
            try { codec?.release() } catch (_: Exception) {}
            try { extractor.release() } catch (_: Exception) {}
        }
    }

    private fun estimateBpm(samples: FloatArray, count: Int): Double? {
        val frames = count / ENVELOPE_HOP
        if (frames < 400) return null
        val env = DoubleArray(frames)
        for (f in 0 until frames) {
            var sum = 0.0
            val start = f * ENVELOPE_HOP
            for (i in start until start + ENVELOPE_HOP) {
                val s = samples[i].toDouble()
                sum += s * s
            }
            env[f] = ln(1.0 + 1000.0 * sqrt(sum / ENVELOPE_HOP))
        }
        // Onset = diferença positiva suavizada, sem a média local.
        val onset = DoubleArray(frames)
        for (f in 1 until frames) onset[f] = max(0.0, env[f] - env[f - 1])
        val win = 16
        val detr = DoubleArray(frames)
        var acc = 0.0
        for (f in 0 until frames) {
            acc += onset[f]
            if (f >= win) acc -= onset[f - win]
            val mean = acc / minOf(f + 1, win)
            detr[f] = max(0.0, onset[f] - mean)
        }

        val frameRate = ANALYSIS_RATE.toDouble() / ENVELOPE_HOP
        val minLag = (60.0 * frameRate / 200.0).toInt()
        val maxLag = (60.0 * frameRate / 60.0).toInt()
        val scores = DoubleArray(maxLag + 2)
        for (lag in minLag..maxLag) {
            var s = 0.0
            for (f in 0 until frames - lag) s += detr[f] * detr[f + lag]
            val bpmAtLag = 60.0 * frameRate / lag
            // Prior perceptual centrado em ~120 BPM (log-gaussiano).
            val prior = exp(-0.5 * (log2(bpmAtLag / 120.0) / 0.9).let { it * it })
            scores[lag] = s * prior
        }
        var bestLag = minLag
        for (lag in minLag..maxLag) if (scores[lag] > scores[bestLag]) bestLag = lag
        if (scores[bestLag] <= 0.0) return null

        // Interpolação parabólica para precisão sub-quadro.
        var refined = bestLag.toDouble()
        if (bestLag in (minLag + 1) until maxLag) {
            val a = scores[bestLag - 1]
            val b = scores[bestLag]
            val c = scores[bestLag + 1]
            val denom = a - 2 * b + c
            if (denom != 0.0) refined = bestLag + 0.5 * (a - c) / denom
        }
        var bpm = 60.0 * frameRate / refined
        while (bpm < 70.0) bpm *= 2.0
        while (bpm > 180.0) bpm /= 2.0
        return (bpm * 10.0).roundToInt() / 10.0
    }

    private fun estimateKey(samples: FloatArray, count: Int): String? {
        val chroma = DoubleArray(12)
        val re = DoubleArray(FFT_SIZE)
        val im = DoubleArray(FFT_SIZE)
        val window = DoubleArray(FFT_SIZE) { i -> 0.5 - 0.5 * cos(2.0 * PI * i / (FFT_SIZE - 1)) }
        val binHz = ANALYSIS_RATE.toDouble() / FFT_SIZE
        val minBin = (65.0 / binHz).toInt().coerceAtLeast(1)
        val maxBin = (2000.0 / binHz).toInt().coerceAtMost(FFT_SIZE / 2 - 1)
        // Pré-calcula a classe de altura de cada bin.
        val binPc = IntArray(FFT_SIZE / 2) { -1 }
        for (b in minBin..maxBin) {
            val f = b * binHz
            val midi = 12.0 * log2(f / 440.0) + 69.0
            binPc[b] = ((midi.roundToInt() % 12) + 12) % 12
        }
        var pos = 0
        var framesUsed = 0
        while (pos + FFT_SIZE <= count) {
            for (i in 0 until FFT_SIZE) {
                re[i] = samples[pos + i] * window[i]
                im[i] = 0.0
            }
            fft(re, im)
            for (b in minBin..maxBin) {
                val pc = binPc[b]
                if (pc >= 0) chroma[pc] += sqrt(re[b] * re[b] + im[b] * im[b])
            }
            framesUsed++
            pos += FFT_SIZE
        }
        if (framesUsed < 10) return null

        var bestScore = Double.NEGATIVE_INFINITY
        var bestKey: String? = null
        for (tonic in 0 until 12) {
            val maj = correlation(chroma, MAJOR_PROFILE, tonic)
            if (maj > bestScore) { bestScore = maj; bestKey = NOTE_NAMES[tonic] }
            val min = correlation(chroma, MINOR_PROFILE, tonic)
            if (min > bestScore) { bestScore = min; bestKey = NOTE_NAMES[tonic] + "m" }
        }
        return bestKey
    }

    private fun correlation(chroma: DoubleArray, profile: DoubleArray, tonic: Int): Double {
        val meanC = chroma.average()
        val meanP = profile.average()
        var num = 0.0
        var dc = 0.0
        var dp = 0.0
        for (i in 0 until 12) {
            val c = chroma[(i + tonic) % 12] - meanC
            val p = profile[i] - meanP
            num += c * p
            dc += c * c
            dp += p * p
        }
        val den = sqrt(dc * dp)
        return if (den > 0) num / den else 0.0
    }

    /** FFT radix-2 iterativa in-place. */
    private fun fft(re: DoubleArray, im: DoubleArray) {
        val n = re.size
        var j = 0
        for (i in 1 until n) {
            var bit = n shr 1
            while (j and bit != 0) {
                j = j xor bit
                bit = bit shr 1
            }
            j = j xor bit
            if (i < j) {
                val tr = re[i]; re[i] = re[j]; re[j] = tr
                val ti = im[i]; im[i] = im[j]; im[j] = ti
            }
        }
        var len = 2
        while (len <= n) {
            val ang = -2.0 * PI / len
            val wRe = cos(ang)
            val wIm = sin(ang)
            var i = 0
            while (i < n) {
                var curRe = 1.0
                var curIm = 0.0
                for (k in 0 until len / 2) {
                    val uRe = re[i + k]
                    val uIm = im[i + k]
                    val vRe = re[i + k + len / 2] * curRe - im[i + k + len / 2] * curIm
                    val vIm = re[i + k + len / 2] * curIm + im[i + k + len / 2] * curRe
                    re[i + k] = uRe + vRe
                    im[i + k] = uIm + vIm
                    re[i + k + len / 2] = uRe - vRe
                    im[i + k + len / 2] = uIm - vIm
                    val nRe = curRe * wRe - curIm * wIm
                    curIm = curRe * wIm + curIm * wRe
                    curRe = nRe
                }
                i += len
            }
            len = len shl 1
        }
    }
}
