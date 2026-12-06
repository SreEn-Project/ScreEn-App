package com.example.translation_poc_app.debugeval

import org.junit.Assert.assertEquals
import org.junit.Test

class EvalCsvTest {
    @Test fun `따옴표 안의 쉼표 · 줄바꿈 · 이중 따옴표를 읽는다`() {
        val csv = "﻿id,source\r\na,\"x, \"\"y\"\"\nz\"\r\nb,plain\r\n"
        val r = EvalCsv.records(csv)
        assertEquals(2, r.size)
        assertEquals("x, \"y\"\nz", r[0]["source"])
        assertEquals("plain", r[1]["source"])
    }

    @Test fun `쓴 CSV를 다시 읽으면 같다`() {
        val out = listOf("a" to "he said \"hi\", ok", "b" to "줄\n바꿈", "c" to "")
        val back = EvalCsv.records(EvalCsv.writeOutputs(out)).map { it["id"]!! to it["output"]!! }
        assertEquals(out, back)
    }

    @Test fun `빈 마지막 열도 유지한다`() {
        assertEquals(listOf(listOf("id", "output"), listOf("c", "")), EvalCsv.parse("id,output\nc,\n"))
    }
}
