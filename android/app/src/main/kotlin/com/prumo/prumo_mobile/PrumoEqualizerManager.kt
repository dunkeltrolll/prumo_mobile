package com.prumo.prumo_mobile

import android.media.audiofx.DynamicsProcessing
import android.media.audiofx.Equalizer
import android.media.audiofx.LoudnessEnhancer
import android.os.Build
import kotlin.math.abs
import kotlin.math.ln
import kotlin.math.roundToInt

/**
 * Gerencia o equalizador de 10 bandas e o ganho de entrada (pré-amp + ReplayGain)
 * ligados ao `audioSessionId` ativo do ExoPlayer / just_audio.
 *
 * - Android 9+ (API 28+): usa `DynamicsProcessing` com 10 bandas reais
 *   (31, 63, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz), pré-amp real em dB e
 *   limiter suave (-0,5 dB) contra distorção.
 * - Android 7-8.1 (API 24-27) ou fallback em caso de falha do hardware: usa o
 *   `Equalizer` padrão do Android (normalmente 5 bandas), mapeando as 10 bandas
 *   por proximidade logarítmica de frequência.
 */
class PrumoEqualizerManager {
    companion object {
        private val BAND_FREQS_HZ = floatArrayOf(
            31f, 63f, 125f, 250f, 500f, 1000f, 2000f, 4000f, 8000f, 16000f
        )

        // Frequências de corte superiores (médias geométricas entre bandas).
        private val BAND_CUTOFFS_HZ = floatArrayOf(
            44f, 88f, 177f, 355f, 710f, 1420f, 2840f, 5680f, 11360f, 20000f
        )
    }

    private var currentSessionId: Int = -1
    private var dynamics: DynamicsProcessing? = null
    private var legacyEq: Equalizer? = null
    private var loudnessEnhancer: LoudnessEnhancer? = null
    private var activeEngine: String = "none"
    private var activeBandCount: Int = 0

    fun apply(
        sessionId: Int,
        enabled: Boolean,
        bandsDb: List<Double>,
        preAmpDb: Double,
        replayGainBoostDb: Double,
        mixOffsetsDb: List<Double> = emptyList(),
        volumeBoostDb: Double = 0.0,
    ): Map<String, Any> {
        if (sessionId <= 0) {
            return statusMap()
        }

        val normalized = FloatArray(10) { i ->
            if (i < bandsDb.size) bandsDb[i].toFloat().coerceIn(-12f, 12f) else 0f
        }
        val safeBoost = volumeBoostDb.toFloat().coerceIn(0f, 12f)
        // Offsets temporários do Mix (Bass Swap / filtros) somados às bandas do usuário.
        val offsets = FloatArray(10) { i ->
            if (i < mixOffsetsDb.size) mixOffsetsDb[i].toFloat().coerceIn(-36f, 0f) else 0f
        }
        val hasOffsets = offsets.any { abs(it) > 0.05f }
        val needEffect = enabled || replayGainBoostDb > 0.05 || hasOffsets || safeBoost > 0.05f

        // Se a sessão mudou, libera efeito anterior e cria na nova sessão.
        if (sessionId != currentSessionId) {
            releaseInternal()
            currentSessionId = sessionId
        }

        if (!needEffect) {
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    dynamics?.enabled = false
                }
                legacyEq?.enabled = false
                loudnessEnhancer?.enabled = false
            } catch (_: Exception) {}
            return statusMap()
        }

        // Tenta DynamicsProcessing (API 28+) primeiro.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && activeEngine != "legacy_equalizer") {
            val ok = applyDynamicsProcessing(
                sessionId = sessionId,
                eqEnabled = enabled,
                bandsDb = normalized,
                preAmpDb = preAmpDb.toFloat(),
                replayGainBoostDb = replayGainBoostDb.toFloat() + safeBoost,
                offsets = offsets,
            )
            if (ok) {
                try { loudnessEnhancer?.enabled = false } catch (_: Exception) {}
                return statusMap()
            }
        }

        // Fallback: Equalizer padrão + LoudnessEnhancer para boost de som.
        applyLegacyEqualizer(
            sessionId = sessionId,
            eqEnabled = enabled,
            bandsDb = normalized,
        )
        applyLoudnessBoost(sessionId = sessionId, boostDb = safeBoost)
        return statusMap()
    }

    private fun applyDynamicsProcessing(
        sessionId: Int,
        eqEnabled: Boolean,
        bandsDb: FloatArray,
        preAmpDb: Float,
        replayGainBoostDb: Float,
        offsets: FloatArray,
    ): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return false
        return try {
            var dp = dynamics
            if (dp == null) {
                val cfg = DynamicsProcessing.Config.Builder(
                    DynamicsProcessing.VARIANT_FAVOR_FREQUENCY_RESOLUTION,
                    2, // estéreo
                    true, // preEqInUse
                    10, // 10 bandas reais
                    false, // mbcInUse
                    0,
                    false, // postEqInUse
                    0,
                    true, // limiterInUse (proteção contra clipping)
                ).build()
                dp = DynamicsProcessing(0, sessionId, cfg)
                dynamics = dp
                activeEngine = "dynamics_processing"
                activeBandCount = 10
            }

            val totalInputGain = (if (eqEnabled) preAmpDb else 0f) + replayGainBoostDb
            dp.setInputGainAllChannelsTo(totalInputGain.coerceIn(-24f, 18f))

            val hasOffsets = offsets.any { abs(it) > 0.05f }
            val eq = DynamicsProcessing.Eq(true, eqEnabled || hasOffsets, 10)
            for (i in 0 until 10) {
                val gain = (if (eqEnabled) bandsDb[i] else 0f) + offsets[i]
                val band = DynamicsProcessing.EqBand(true, BAND_CUTOFFS_HZ[i], gain.coerceIn(-40f, 15f))
                eq.setBand(i, band)
            }
            dp.setPreEqAllChannelsTo(eq)

            val limiter = DynamicsProcessing.Limiter(
                true, // inUse
                true, // enabled
                0, // linkGroup
                1f, // attackTime ms
                60f, // releaseTime ms
                10f, // ratio
                -0.5f, // threshold dB
                0f, // postGain dB
            )
            dp.setLimiterAllChannelsTo(limiter)
            dp.enabled = true
            true
        } catch (_: Exception) {
            // Falha no DynamicsProcessing do aparelho: libera e cai para Equalizer padrão.
            try {
                dynamics?.release()
            } catch (_: Exception) {}
            dynamics = null
            activeEngine = "none"
            activeBandCount = 0
            false
        }
    }

    private fun applyLegacyEqualizer(
        sessionId: Int,
        eqEnabled: Boolean,
        bandsDb: FloatArray,
    ) {
        try {
            var eq = legacyEq
            if (eq == null) {
                eq = Equalizer(0, sessionId)
                legacyEq = eq
                activeEngine = "legacy_equalizer"
                activeBandCount = eq.numberOfBands.toInt()
            }
            if (!eqEnabled) {
                eq.enabled = false
                return
            }

            val numBands = eq.numberOfBands.toInt()
            if (numBands <= 0) return
            val range = eq.bandLevelRange
            val minMb = range[0].toInt()
            val maxMb = range[1].toInt()

            // Mapeia cada banda física do aparelho à média das bandas UI mais próximas.
            val sums = FloatArray(numBands)
            val counts = IntArray(numBands)
            val hwLogFreqs = FloatArray(numBands) { b ->
                val hz = (eq.getCenterFreq(b.toShort()) / 1000f).coerceAtLeast(20f)
                ln(hz)
            }

            for (uiIdx in 0 until 10) {
                val uiLog = ln(BAND_FREQS_HZ[uiIdx])
                var bestHw = 0
                var bestDist = Float.MAX_VALUE
                for (b in 0 until numBands) {
                    val d = abs(hwLogFreqs[b] - uiLog)
                    if (d < bestDist) {
                        bestDist = d
                        bestHw = b
                    }
                }
                sums[bestHw] += bandsDb[uiIdx]
                counts[bestHw] += 1
            }

            for (b in 0 until numBands) {
                val avgDb = if (counts[b] > 0) sums[b] / counts[b] else 0f
                val mb = (avgDb * 100f).roundToInt().coerceIn(minMb, maxMb)
                eq.setBandLevel(b.toShort(), mb.toShort())
            }
            eq.enabled = true
        } catch (_: Exception) {
            activeEngine = "unavailable"
            activeBandCount = 0
        }
    }

    private fun applyLoudnessBoost(sessionId: Int, boostDb: Float) {
        try {
            if (boostDb <= 0.05f) {
                loudnessEnhancer?.enabled = false
                return
            }
            val le = loudnessEnhancer ?: LoudnessEnhancer(sessionId).also {
                loudnessEnhancer = it
            }
            le.setTargetGain((boostDb * 100f).roundToInt().coerceIn(0, 1200))
            le.enabled = true
        } catch (_: Exception) {}
    }

    fun release() {
        releaseInternal()
        currentSessionId = -1
    }

    private fun releaseInternal() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                dynamics?.release()
            }
        } catch (_: Exception) {}
        dynamics = null

        try {
            legacyEq?.release()
        } catch (_: Exception) {}
        legacyEq = null

        try {
            loudnessEnhancer?.release()
        } catch (_: Exception) {}
        loudnessEnhancer = null

        activeEngine = "none"
        activeBandCount = 0
    }

    private fun statusMap(): Map<String, Any> = mapOf(
        "engine" to activeEngine,
        "bandCount" to activeBandCount,
        "supportsPositiveBoost" to (activeEngine == "dynamics_processing" || Build.VERSION.SDK_INT >= Build.VERSION_CODES.P),
    )
}
