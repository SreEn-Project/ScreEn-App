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
    "https://raw.githubusercontent.com/SreEn-Project/ScreEn-App/ca068d10c397ab6bbd3563b002459828b05cca16/dist/wordbooks/app"

/**
 * 내려받을 수 있는 기본 제공 단어장 (AD-24, #209, 단어 · 발음 · 예문은 CC BY-SA 4.0).
 * 주소는 특정 커밋으로 고정하고 [sha256]이 맞는 파일만 쓴다. 책을 더하거나 고치면
 * `tools/starter_wordbook/build_app.py`(일본어 `build_app_ja.py` · 중국어 `build_app_zh.py` · 나머지 `build_app_daily.py`)가 출력한 값과 새 커밋으로 바꾼다.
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
    JA_N1("ja-n1", "ja-ko/n1.json", "ja", "ko", 2616, 183402, "1d998e2e7229c38d7d1d1308f07ee7ebef6baa49683951f650d42a8d343ac3fc", 4),
    ZH_DAILY("zh-daily", "zh-ko/daily.json", "zh", "ko", 2001, 152383, "04691601ceca8f78d213e90a43b663d85fea8fb21b83ea63021e636531758974", 0),
    ZH_NEWS("zh-news", "zh-ko/news.json", "zh", "ko", 371, 25987, "0263f8f2bd4efae716052f06cc9ab9b4e3926d4658c24bf72586530845835e6d", 1),
    ZH_BUSINESS("zh-business", "zh-ko/business.json", "zh", "ko", 306, 21625, "7e1c8ed37bcc9a35b2fb1b35e364038162800466a98166b7c3ffa50445fc6214", 2),
    ES_DAILY("es-daily", "es-ko/daily.json", "es", "ko", 970, 68664, "e7254e8ad2b88fbd8072cbb7ecf42c9e35102485cc0b228b3a9276404a0fb77e", 0),
    FR_DAILY("fr-daily", "fr-ko/daily.json", "fr", "ko", 684, 45930, "c6ccd5f9df24bd77733bff62997af41b125ad3f074f8391f3e4827b22d8a9a2b", 1),
    DE_DAILY("de-daily", "de-ko/daily.json", "de", "ko", 690, 49909, "1fe9c943124730de6d51d24c338cb9244851f6bd03b57a2563d317eb90ba5a7e", 2),
    IT_DAILY("it-daily", "it-ko/daily.json", "it", "ko", 685, 44247, "8b46ac247ca71e2c7e65458cced5adf4b12ec5bcf1f092a06eec8ee79c53482e", 3),
    PT_DAILY("pt-daily", "pt-ko/daily.json", "pt", "ko", 685, 48833, "9267112e5dfd979f8585b295626ee307d0f99b82946aaba252e23501b1bd00a9", 4),
    RU_DAILY("ru-daily", "ru-ko/daily.json", "ru", "ko", 690, 49109, "a2efc9d456104a6eedc12f76b0c781cf07eebd010dfaccd3ace876c7e46ce55b", 5),
    VI_DAILY("vi-daily", "vi-ko/daily.json", "vi", "ko", 667, 47713, "072abd8bc702276317e9f88347e7b5f6534264a63573718acb080f69c1358d3a", 0),
    ID_DAILY("id-daily", "id-ko/daily.json", "id", "ko", 669, 42946, "35d9027a95128ee5a3bc06a9d2a25a336e62d98a10e602d9e84833a460c57455", 1),
    TH_DAILY("th-daily", "th-ko/daily.json", "th", "ko", 664, 51047, "adff66822aa018b573a0ecb6168ae5f1fe5efca01dbedbdcd86d3d0ef004e7ba", 2);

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
