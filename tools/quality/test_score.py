"""score.py 점검: python -m unittest test_score (이 폴더에서)."""
import unittest

import score


def line(text, box):
    return {"text": text, "box": box}


def truth():
    block = lambda kind, lines, changed=False: {"kind": kind, "soft": None, "changed": changed, "vertical": False, "lines": lines}
    return {
        "tag": "en", "lang": "en", "area": [0, 100, 1000, 2000], "size": [1000, 2000],
        "blocks": [
            block("para", [line("Hello there", [10, 200, 300, 240]), line("my friend", [10, 250, 300, 290])], True),
            block("button", [line("OK then", [10, 400, 200, 440])]),
        ],
    }


def record(blocks, **more):
    return {"target": "ko", "blocks": [{"lang": "en", "lines": lines} for lines in blocks], **more}


class ScoreTest(unittest.TestCase):
    def metrics(self, r):
        return score.metrics(score.score_screen(r, truth())[0])

    def test_perfect(self):
        m = self.metrics(record([[line("Hello there", [10, 200, 300, 240]), line("my friend", [10, 250, 300, 290])], [line("OK then", [10, 400, 200, 440])]]))
        self.assertEqual((m["CER"], m["묶기 F1"], m["잡음 줄"], m["언어 틀림"]), (0, 1, 0, 0))

    def test_split_wrong_and_noise(self):
        m = self.metrics(record([[line("Hallo there", [10, 200, 300, 240])], [line("my friend", [10, 250, 300, 290]), line("OK then", [10, 400, 200, 440])], [line("??", [600, 900, 700, 950])], [line("12:30", [0, 0, 50, 30])]]))
        self.assertAlmostEqual(m["CER"], 1 / 24)
        self.assertEqual((m["묶기 F1"], m["잡음 줄"]), (0, 1))

    def test_missing_line_counts_every_character(self):
        self.assertAlmostEqual(self.metrics(record([[line("Hello there", [10, 200, 300, 240])]]))["CER"], 14 / 24)

    def test_number_cells_are_not_judged(self):
        t = truth()
        t["blocks"].append({"kind": "table", "soft": None, "changed": False, "vertical": False, "lines": [line("09:15", [10, 500, 100, 540])]})
        c = score.score_screen(record([[line("O9:15", [10, 500, 100, 540])]]), t)[0]
        self.assertEqual((c["lines"], c["noise"]), (3, 0))

    def test_overlay(self):
        box = lambda b, needed: {"box": b, "needed": needed, "room": 40, "font": 20, "target": 40}
        c = score.score_screen(record([], overlay=[box([0, 200, 100, 240], 60), box([50, 220, 200, 260], 30)], obstacles=[[0.5, 0.5, 0.6, 0.6]]), truth())[0]
        self.assertEqual((c["boxes"], c["clipped"], c["overlapped"], c["small"]), (2, 1, 2, 2))

    def test_problems(self):
        self.assertEqual(score.problems("Call 1042", "전화", "en"), ["숫자 손실"])
        self.assertEqual(score.problems("検索結果", "検索 결과", "ja"), ["원문 글자 잔류"])
        self.assertEqual(score.problems("Hello", "", "en"), ["빈 결과"])
        self.assertEqual(score.problems("At 18:30", "오후 6시 30분에", "en"), [])
        self.assertEqual(score.problems("Order 58213 before 1:00", "주문 58213은 1시 전에", "en"), [])
        self.assertEqual(score.problems("午後6時まで", "오후 4 시까지", "ja"), ["숫자 손실"])
        self.assertEqual(score.problems("詳しくはhttps://example.com/helpをご覧ください", "자세한 내용은 https://example.com/help를 보세요", "ja"), [])


if __name__ == "__main__":
    unittest.main()
