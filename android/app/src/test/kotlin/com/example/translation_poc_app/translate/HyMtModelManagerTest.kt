package com.example.translation_poc_app.translate

import java.io.File
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class HyMtModelManagerTest {
    @get:Rule val tmp = TemporaryFolder()

    private val big = HyMtModelManager.MIN_MODEL_BYTES + 1

    private fun manager(
        url: String = "https://example.test/m.gguf",
        sha: String = "",
        unmetered: Boolean = true,
        ram: Long = 8_000_000_000L,
        fetch: (File, File, (Long, Long) -> Unit, () -> Boolean) -> Boolean = { _, target, onProgress, _ ->
            onProgress(10, 100)
            // 큰 파일을 실제로 만들지 않고 길이만 늘린다.
            java.io.RandomAccessFile(target, "rw").use { it.setLength(big) }
            true
        },
        onDelete: () -> Unit = {},
    ) = HyMtModelManager(
        dir = tmp.newFolder(),
        url = url,
        expectedSha256 = sha,
        scope = CoroutineScope(Dispatchers.Unconfined),
        isUnmetered = { unmetered },
        totalRamBytes = { ram },
        freeSpace = { Long.MAX_VALUE },
        onBeforeDelete = onDelete,
        ioDispatcher = Dispatchers.Unconfined,
        fetch = fetch,
        sha256Of = { "abc" },
    )

    @Test
    fun `처음에는 설치 안 됨이고 RAM이 모자라면 지원 안 함`() {
        val m = manager(ram = 3_700_000_000L)
        assertEquals(AiModelPhase.NOT_INSTALLED, m.status().phase)
        assertFalse(m.supported)
        assertTrue(manager(ram = 5_500_000_000L).supported)
    }

    @Test
    fun `받기를 마치면 설치됨이 되고 쓸 수 있다`() {
        val m = manager()
        m.start(wifiOnly = true)
        assertEquals(AiModelPhase.INSTALLED, m.status().phase)
        assertTrue(m.isReady())
    }

    @Test
    fun `Wi-Fi 전용인데 데이터면 받지 않고 실패(wifiRequired)`() {
        var fetched = false
        val m = manager(unmetered = false, fetch = { _, _, _, _ -> fetched = true; true })
        m.start(wifiOnly = true)
        val s = m.status()
        assertEquals(AiModelPhase.FAILED, s.phase)
        assertEquals(AiModelFailure.WIFI_REQUIRED, s.failure)
        assertFalse(fetched)
        m.start(wifiOnly = false)
        assertTrue(fetched)
    }

    @Test
    fun `주소가 없으면 받을 수 없다`() {
        val m = manager(url = "")
        assertFalse(m.configured)
        m.start(wifiOnly = false)
        assertEquals(AiModelPhase.FAILED, m.status().phase)
    }

    @Test
    fun `네트워크 · 용량 실패를 구분해 돌려준다`() {
        val net = manager(fetch = { _, _, _, _ -> throw ModelDownloadException(DownloadFailure.NETWORK) })
        net.start(true)
        assertEquals(AiModelFailure.NETWORK, net.status().failure)
        val space = manager(fetch = { _, _, _, _ -> throw ModelDownloadException(DownloadFailure.NOT_ENOUGH_SPACE) })
        space.start(true)
        assertEquals(AiModelFailure.NOT_ENOUGH_SPACE, space.status().failure)
    }

    @Test
    fun `체크섬이 다르면 버리고 실패`() {
        val m = manager(sha = "def")
        m.start(true)
        assertEquals(AiModelPhase.FAILED, m.status().phase)
        assertFalse(m.modelFile.exists())
    }

    @Test
    fun `삭제하면 모델 · 받다 만 파일이 지워지고 실행기를 내린다`() {
        var unloaded = false
        val m = manager(onDelete = { unloaded = true })
        m.start(true)
        m.delete()
        assertTrue(unloaded)
        assertFalse(m.modelFile.exists())
        assertEquals(AiModelPhase.NOT_INSTALLED, m.status().phase)
        assertFalse(m.isReady())
    }
}
