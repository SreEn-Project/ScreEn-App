package com.example.translation_poc_app.translate

import java.io.Closeable

/**
 * 닫아야 하는 객체를 [capacity]개까지 두고 다시 쓴다 (NA-12). 넘치면 가장 오래 안 쓴 것부터 닫는다.
 * 쓰는 중인 것은 닫지 않으므로 한꺼번에 많이 쓰는 동안에는 상한을 넘을 수 있고, 돌려받을 때 줄인다. 스레드 안전.
 */
internal class LeasedCache<K : Any, V : Closeable>(private val capacity: Int) : Closeable {

    internal inner class Entry internal constructor(val value: V) {
        var users = 0

        /** [LeasedCache.close] 때 쓰는 중이었다. 마지막 사용자가 돌려줄 때 닫는다. */
        var detached = false
    }

    /** 빌린 객체. 다 쓰면 [release]한다. */
    inner class Lease internal constructor(private val entry: Entry) {
        private var released = false
        val value: V get() = entry.value

        fun release() = synchronized(entries) {
            if (released) return@synchronized
            released = true
            entry.users--
            if (entry.detached && entry.users == 0) entry.value.close() else trim()
        }
    }

    // 최근에 쓴 것이 뒤로 간다.
    private val entries = LinkedHashMap<K, Entry>(16, 0.75f, true)

    fun acquire(key: K, create: () -> V): Lease = synchronized(entries) {
        val entry = entries.getOrPut(key) { Entry(create()) }
        entry.users++
        trim()
        Lease(entry)
    }

    /** 노는 것은 바로, 쓰는 중인 것은 돌려받을 때 닫는다. 닫은 뒤 다시 빌리면 새로 만든다. */
    override fun close() = synchronized(entries) {
        for (entry in entries.values) {
            if (entry.users == 0) entry.value.close() else entry.detached = true
        }
        entries.clear()
    }

    private fun trim() {
        val oldestFirst = entries.values.iterator()
        while (entries.size > capacity && oldestFirst.hasNext()) {
            val entry = oldestFirst.next()
            if (entry.users > 0) continue
            oldestFirst.remove()
            entry.value.close()
        }
    }
}
