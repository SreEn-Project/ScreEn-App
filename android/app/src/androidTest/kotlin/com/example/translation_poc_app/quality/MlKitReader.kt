package com.example.translation_poc_app.quality

import android.graphics.Bitmap
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import java.io.Closeable

/** 앱의 보정 · 확대 없이 ML Kit만으로 읽는다. 배율만 바꿔 견줄 때 쓴다 (부분 읽기 배율 시험). */
internal class MlKitReader(language: String) : Closeable {
    private val client = TextRecognition.getClient(
        when (language) {
            "ja" -> JapaneseTextRecognizerOptions.Builder().build()
            "zh" -> ChineseTextRecognizerOptions.Builder().build()
            else -> TextRecognizerOptions.DEFAULT_OPTIONS
        },
    )

    fun read(bitmap: Bitmap): String =
        Tasks.await(client.process(InputImage.fromBitmap(bitmap, 0))).textBlocks.flatMap { it.lines }.sortedBy { it.boundingBox?.top ?: 0 }.joinToString("\n") { it.text }

    override fun close() = client.close()
}
