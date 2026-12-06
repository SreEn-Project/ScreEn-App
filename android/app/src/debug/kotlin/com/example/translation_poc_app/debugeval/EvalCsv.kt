package com.example.translation_poc_app.debugeval

/** 평가용 CSV 읽기 · 쓰기 (RFC 4180: 따옴표, 따옴표 안의 쉼표 · 줄바꿈, "" 이스케이프). debug 빌드 전용. */
object EvalCsv {

    /** 행 목록으로 읽는다. 첫 행은 헤더. BOM과 CRLF를 처리한다. */
    fun parse(text: String): List<List<String>> {
        val rows = ArrayList<List<String>>()
        var row = ArrayList<String>()
        val cell = StringBuilder()
        var quoted = false
        var i = if (text.startsWith("﻿")) 1 else 0
        while (i < text.length) {
            val c = text[i]
            when {
                quoted && c == '"' && text.getOrNull(i + 1) == '"' -> { cell.append('"'); i++ }
                quoted && c == '"' -> quoted = false
                quoted -> cell.append(c)
                c == '"' -> quoted = true
                c == ',' -> { row.add(cell.toString()); cell.setLength(0) }
                c == '\r' -> Unit
                c == '\n' -> { row.add(cell.toString()); cell.setLength(0); rows.add(row); row = ArrayList() }
                else -> cell.append(c)
            }
            i++
        }
        if (cell.isNotEmpty() || row.isNotEmpty()) { row.add(cell.toString()); rows.add(row) }
        return rows.filter { r -> r.any { it.isNotEmpty() } }
    }

    /** 헤더 이름 → 값 맵 목록. */
    fun records(text: String): List<Map<String, String>> {
        val rows = parse(text)
        if (rows.isEmpty()) return emptyList()
        val header = rows.first()
        return rows.drop(1).map { r -> header.indices.associate { header[it] to (r.getOrNull(it) ?: "") } }
    }

    fun escape(value: String): String =
        if (value.any { it == ',' || it == '"' || it == '\n' || it == '\r' }) "\"" + value.replace("\"", "\"\"") + "\"" else value

    /** id,output 두 열 CSV. */
    fun writeOutputs(outputs: List<Pair<String, String>>): String = buildString {
        append("id,output\n")
        outputs.forEach { (id, out) -> append(escape(id)).append(',').append(escape(out)).append('\n') }
    }
}
