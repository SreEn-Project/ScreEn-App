package com.example.translation_poc_app.translate

import java.io.Closeable
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test

/** 번역기 보관함 (NA-12, Q12): 수를 묶어 두되, 쓰는 중인 것은 닫지 않는다. */
class LeasedCacheTest {
    private class Resource : Closeable {
        var closes = 0
        val closed get() = closes > 0
        override fun close() { closes++ }
    }

    private val made = mutableListOf<Resource>()
    private val cache = LeasedCache<String, Resource>(capacity = 2)
    private fun acquire(key: String) = cache.acquire(key) { Resource().also { made += it } }

    @Test
    fun `언어를 아무리 바꿔도 열린 것은 상한을 넘지 않는다`() {
        repeat(59) { acquire("$it").release() }
        assertEquals(2, made.count { !it.closed })
        assertTrue(made.all { it.closes <= 1 })
    }

    @Test
    fun `가장 오래 안 쓴 것부터 닫고 남은 것은 다시 쓴다`() {
        val a = acquire("a").also { it.release() }.value
        val b = acquire("b").also { it.release() }.value
        acquire("a").release()
        acquire("c").release()
        assertTrue(b.closed)
        assertFalse(a.closed)
        assertSame(a, acquire("a").value)
    }

    @Test
    fun `쓰는 중인 것은 상한을 넘어도 닫지 않고 돌려받을 때 닫는다`() {
        val leases = listOf("a", "b", "c").map(::acquire)
        assertTrue(made.none { it.closed })
        leases[0].release()
        assertEquals(listOf(true, false, false), made.map { it.closed })
    }

    @Test
    fun `같은 것을 둘이 쓰면 둘 다 돌려줘야 닫힌다`() {
        val first = acquire("a")
        val second = acquire("a")
        assertSame(first.value, second.value)
        cache.close()
        first.release()
        first.release() // 두 번 돌려줘도 한 번으로 센다
        assertFalse(second.value.closed)
        second.release()
        assertEquals(1, second.value.closes)
    }

    @Test
    fun `전체를 닫으면 노는 것은 바로, 쓰는 중인 것은 끝난 뒤 닫는다`() {
        val idle = acquire("a").also { it.release() }.value
        val busy = acquire("b")
        cache.close()
        assertTrue(idle.closed)
        assertFalse(busy.value.closed)
        val fresh = acquire("b")
        busy.release()
        assertTrue(busy.value.closed)
        assertFalse(fresh.value.closed)
    }
}
