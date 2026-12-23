package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Rect
import java.io.File

/** 한글이 있는 줄은 한국어 모델, 나머지는 공용 모델로 읽는다 (#239). 모델은 처음 필요할 때 연다. */
class PaddleLineReader(private val dir: File) : LineReader, AutoCloseable {

    private val opened = HashMap<PaddleModel, PaddleRecognizer>()

    private fun modelFor(text: String) = if (text.any { it in '가'..'힣' }) PaddleModel.KOREAN else PaddleModel.COMMON

    @Synchronized
    private fun open(model: PaddleModel): PaddleRecognizer = opened.getOrPut(model) {
        PaddleRecognizer(File(dir, model.onnx.name), File(dir, model.dictionary.name))
    }

    @Synchronized
    override fun read(bitmap: Bitmap, box: Rect, original: String): Pair<String, Float>? =
        open(modelFor(original)).takeIf { it.canWrite(original) }?.read(bitmap, box)

    @Synchronized
    override fun close() {
        opened.values.forEach { it.close() }
        opened.clear()
    }
}
