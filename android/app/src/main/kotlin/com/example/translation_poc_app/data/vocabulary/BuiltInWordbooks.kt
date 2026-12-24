package com.example.translation_poc_app.data.vocabulary

import android.database.SQLException
import android.util.Log
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import org.json.JSONException
import org.json.JSONObject

private const val BASE =
    "https://raw.githubusercontent.com/SreEn-Project/ScreEn-App/29aa2ddc06dc6ad4d9aae68932743ed9a8b974a8/dist/wordbooks/app"

/**
 * 내려받을 수 있는 기본 제공 단어장 (AD-24, #209, 단어 · 발음 · 예문은 CC BY-SA 4.0).
 * 주소는 특정 커밋으로 고정하고 [sha256]이 맞는 파일만 쓴다. 책을 더하거나 고치면
 * `tools/starter_wordbook/build_app.py`(일본어는 `build_app_ja.py`)가 출력한 값과 새 커밋으로 바꾼다.
 */
enum class BuiltInWordbookSource(
    val id: String,
    file: String,
    val language: String,
    val target: String,
    val wordCount: Int,
    val sizeBytes: Int,
    val sha256: String,
    /** 단어장 색 (0~5). */
    val color: Int,
) {
    DAILY("en-daily", "en-ko/daily.json", "en", "ko", 2796, 272030, "37da3ae6dda86865008135f6267da58c8960cc9fbf3c11f7f5a62dfeeb6c6a54", 0),
    SPOKEN("en-spoken", "en-ko/spoken.json", "en", "ko", 719, 68023, "0c2a9066a94ca7521060575e57909c8829bc2c36b82c99538bb7919ccfe51d8f", 1),
    TOEIC("en-toeic", "en-ko/toeic.json", "en", "ko", 1231, 119825, "1bff68e65f83b2f28887e89a2aa4ccaac6a5f8c695301fc4e177bf71256122ae", 2),
    BUSINESS("en-business", "en-ko/business.json", "en", "ko", 1732, 169656, "d9b3f728ca9aae883d0b133088238976836b6841f155087da2481233cfed0007", 3),
    ACADEMIC("en-academic", "en-ko/academic.json", "en", "ko", 950, 92830, "3a811061938fa345a201b655d16b5c3bcb0730e5b0d247751619fea1fcb8e15e", 4),
    JA_DAILY("ja-daily", "ja-ko/daily.json", "ja", "ko", 1500, 116699, "b94cc468bf9fbea63d3d31a3ca7df99f9a261e4159bc3699de59aa3c29fa36b5", 0),
    JA_N5N4("ja-n5n4", "ja-ko/n5n4.json", "ja", "ko", 1299, 103690, "2c76f7c967fcb8c5cc7245803dede3c38514867453ee4e35594859bc00c42811", 1),
    JA_N3("ja-n3", "ja-ko/n3.json", "ja", "ko", 2072, 150396, "9aafdbc735ba14bc5a6bac363ed12d2dc57d02cee3542b9a2ca4bf3ca92515e1", 2),
    JA_N2("ja-n2", "ja-ko/n2.json", "ja", "ko", 1603, 110655, "5ec5a614ebf6277ee5b7ffc5ee9beed25d6ac638b085a968938ddbf173ffb92d", 3),
    JA_N1("ja-n1", "ja-ko/n1.json", "ja", "ko", 2616, 183402, "1d998e2e7229c38d7d1d1308f07ee7ebef6baa49683951f650d42a8d343ac3fc", 4);

    val url = "$BASE/$file"
}

enum class BuiltInDownloadOutcome { DONE, NETWORK, FAILED }

/** 기본 제공 단어장을 받아 보통 단어장으로 넣는다. 지우면 다시 받을 수 있다. */
class BuiltInWordbooks internal constructor(
    private val dao: VocabularyDao,
    private val fetch: (url: String, maxBytes: Int) -> ByteArray,
    private val clock: () -> Long = System::currentTimeMillis,
    private val log: (String) -> Unit = {},
) {
    constructor(dao: VocabularyDao) : this(dao, { url, max -> httpGet(url, max) }, log = { Log.w("BuiltInWordbooks", it) })

    /** 같은 단어장을 두 번 눌러도 한 번만 넣는다. */
    private val lock = Mutex()

    /** [name]은 화면 언어로 된 단어장 이름. 이미 받았으면 그대로 [BuiltInDownloadOutcome.DONE]. */
    suspend fun download(id: String, name: String): BuiltInDownloadOutcome {
        val source = BuiltInWordbookSource.entries.firstOrNull { it.id == id } ?: return BuiltInDownloadOutcome.FAILED
        return lock.withLock {
            if (dao.wordbookByBuiltInId(id) != null) return@withLock BuiltInDownloadOutcome.DONE
            try {
                withContext(Dispatchers.IO) {
                    val bytes = fetch(source.url, source.sizeBytes)
                    if (sha256(bytes) != source.sha256) {
                        log("받은 파일이 달라 버림: $id")
                        return@withContext BuiltInDownloadOutcome.FAILED
                    }
                    val now = clock()
                    val words = parse(String(bytes, Charsets.UTF_8), now)
                    dao.importBuiltIn(
                        WordbookEntity(
                            name = VocabularyRepository.cleanName(name) ?: id,
                            createdAt = now,
                            color = source.color,
                            language = source.language,
                            builtInId = id,
                        ),
                        words,
                    )
                    BuiltInDownloadOutcome.DONE
                }
            } catch (e: IOException) {
                log("받기 실패: $id ${e.message}")
                BuiltInDownloadOutcome.NETWORK
            } catch (e: JSONException) {
                log("읽기 실패: $id ${e.message}")
                BuiltInDownloadOutcome.FAILED
            } catch (e: SQLException) {
                log("저장 실패: $id ${e.message}")
                BuiltInDownloadOutcome.FAILED
            }
        }
    }

    internal companion object {
        /**
         * 파일의 단어를 저장할 모양으로 바꾼다. 파일은 자주 쓰는 순서이고 목록은 최신순이 기본이라,
         * 앞 단어일수록 저장 시각을 1ms씩 늦게 두어 자주 쓰는 단어가 위에 오게 한다.
         */
        fun parse(json: String, now: Long): List<Pair<WordEntity, WordMeaningEntity>> {
            val root = JSONObject(json)
            val language = root.getString("language")
            val target = root.getString("target")
            val words = root.getJSONArray("words")
            return (0 until words.length()).mapNotNull { i ->
                val w = words.getJSONObject(i)
                VocabularyRepository.entityOf(
                    WordDraft(
                        word = w.getString("w"),
                        meaning = w.getString("m"),
                        pronunciation = w.optString("i"),
                        partOfSpeech = w.optString("p"),
                        sentence = w.optString("x"),
                        sourceLanguage = language,
                        targetLanguage = target,
                    ),
                    now - i,
                )
            }
        }

        fun sha256(bytes: ByteArray): String =
            MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }

        private const val TIMEOUT_MS = 15_000

        /** 파일 하나를 통째로 읽는다. [maxBytes]보다 크면 잘못된 파일이라 그만 읽는다. */
        private fun httpGet(url: String, maxBytes: Int): ByteArray {
            val conn = URL(url).openConnection() as HttpURLConnection
            conn.connectTimeout = TIMEOUT_MS
            conn.readTimeout = TIMEOUT_MS
            try {
                if (conn.responseCode != 200) throw IOException("HTTP ${conn.responseCode}")
                val out = ByteArrayOutputStream(maxBytes)
                conn.inputStream.use { input ->
                    val buffer = ByteArray(16 * 1024)
                    while (out.size() <= maxBytes) {
                        val n = input.read(buffer)
                        if (n < 0) break
                        out.write(buffer, 0, n)
                    }
                }
                return out.toByteArray()
            } finally {
                conn.disconnect()
            }
        }
    }
}
