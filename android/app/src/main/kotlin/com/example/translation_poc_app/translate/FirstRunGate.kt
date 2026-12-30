package com.example.translation_poc_app.translate

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Job
import kotlinx.coroutines.async
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.withTimeoutOrNull

/**
 * 처음 한 번은 혼자 돌게 하고, 그것이 성공한 뒤부터는 막지 않는다 (Q25).
 * ML Kit 번역의 네이티브 초기화가 끝나기 전에 다른 스레드가 모델을 읽으면 앱이 죽을 수 있다
 * ("InitGoogle() has not finished yet"). 실패하면 다음 차례가 다시 혼자 돈다.
 * 첫 번역이 끝나지 않으면 [MAX_WAIT_MS]만 기다리고 연다. 앱의 번역이 모두 멈추는 것보다 낫다.
 */
internal class FirstRunGate {
    @Volatile
    private var opened = false

    /** 혼자 도는 중인 것. 끝나면 완료된다. */
    private var running: Job? = null

    suspend fun <T> run(block: suspend () -> T): T {
        while (!opened) {
            val mine = Job()
            val current = claim(mine) ?: return runAlone(mine, block)
            withTimeoutOrNull(MAX_WAIT_MS) { current.join() } ?: open()
        }
        return block()
    }

    private fun open() {
        opened = true
    }

    /** 차례를 얻으면 null, 아니면 지금 도는 것. */
    @Synchronized
    private fun claim(mine: Job): Job? = running?.takeIf { it.isActive }.also { if (it == null) running = mine }

    /** 부른 쪽이 취소돼도 ML Kit은 계속 읽는다. 부른 쪽과 떼어 돌려, 다 읽을 때까지 차례를 넘기지 않는다. */
    private suspend fun <T> runAlone(mine: Job, block: suspend () -> T): T =
        CoroutineScope(currentCoroutineContext().minusKey(Job)).async(start = CoroutineStart.UNDISPATCHED) {
            try {
                block().also { opened = true }
            } finally {
                mine.cancel()
            }
        }.await()

    companion object {
        const val MAX_WAIT_MS = 30_000L
    }
}
