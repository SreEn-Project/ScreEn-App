package com.example.translation_poc_app.ocr

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import java.io.File
import java.nio.FloatBuffer
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * PaddleOCR 인식 모델 하나 (#239). 글자 위치는 찾지 않고 줄 하나를 읽는다. ONNX Runtime CPU로 돈다.
 * 전처리 · 해독은 PaddleOCR과 같다: 높이 48, BGR, -1~1, CTC(0번은 빈칸, 끝은 띄어쓰기).
 */
class PaddleRecognizer(model: File, dictionary: File) : AutoCloseable {

    private val env = OrtEnvironment.getEnvironment()
    private val session: OrtSession = env.createSession(model.path, OrtSession.SessionOptions().apply { setIntraOpNumThreads(4) })
    private val chars: List<String> = dictionary.readLines().dropWhile { it.trim() != "character_dict:" }.drop(1)
        .takeWhile { it.startsWith("  - ") }.map { unquote(it.substring(4)) }

    private val letters: Set<Char> = chars.filter { it.length == 1 }.mapTo(HashSet()) { it[0] }

    fun canWrite(text: String): Boolean = text.all { !it.isLetter() || it in letters }

    private fun unquote(s: String) = when {
        s.length >= 2 && s.first() == '\'' && s.last() == '\'' -> s.substring(1, s.length - 1).replace("\'\'", "\'")
        s.length >= 2 && s.first() == '"' && s.last() == '"' -> s.substring(1, s.length - 1).replace("\\\"", "\"").replace("\\\\", "\\")
        else -> s
    }

    /** 줄 상자를 넓혀 읽는다. ML Kit 상자는 첫 글자에 바짝 붙어, 옆을 덜 넓히면 줄 첫 "I"가 빠진다. (글, 평균 신뢰도) */
    fun read(bitmap: Bitmap, box: Rect): Pair<String, Float> {
        val pad = max(2, box.height() / 8)
        val side = max(4, box.height() / 2)
        val src = Rect(max(0, box.left - side), max(0, box.top - pad), minOf(bitmap.width, box.right + side), minOf(bitmap.height, box.bottom + pad))
        val w = (src.width() * HEIGHT / src.height().toFloat()).roundToInt().coerceIn(8, 3200)
        val padded = max(w, 320)
        val img = Bitmap.createBitmap(w, HEIGHT, Bitmap.Config.ARGB_8888)
        Canvas(img).drawBitmap(bitmap, src, RectF(0f, 0f, w.toFloat(), HEIGHT.toFloat()), Paint(Paint.FILTER_BITMAP_FLAG))
        val px = IntArray(w * HEIGHT).also { img.getPixels(it, 0, w, 0, 0, w, HEIGHT) }
        val data = FloatArray(3 * HEIGHT * padded)
        for (y in 0 until HEIGHT) for (x in 0 until w) {
            val p = px[y * w + x]
            for (c in 0..2) data[(c * HEIGHT + y) * padded + x] = ((p shr (8 * c)) and 0xFF) / 127.5f - 1f
        }
        img.recycle()
        OnnxTensor.createTensor(env, FloatBuffer.wrap(data), longArrayOf(1, 3, HEIGHT.toLong(), padded.toLong())).use { input ->
            session.run(mapOf(session.inputNames.first() to input)).use { out ->
                val tensor = out[0] as OnnxTensor
                val (_, steps, classes) = tensor.info.shape.map { it.toInt() }
                val buf = tensor.floatBuffer
                val text = StringBuilder()
                var sum = 0f; var n = 0; var last = 0
                val row = FloatArray(classes)
                repeat(steps) {
                    buf.get(row)
                    var best = 0
                    for (i in 1 until classes) if (row[i] > row[best]) best = i
                    if (best != 0 && best != last) { text.append(chars.getOrElse(best - 1) { " " }); sum += row[best]; n++ }
                    last = best
                }
                return text.toString() to if (n == 0) 0f else sum / n
            }
        }
    }

    override fun close() = session.close()

    private companion object { const val HEIGHT = 48 }
}
