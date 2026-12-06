import sys, json
# 사용: words.py <작업폴더>  (pip install wordfreq jieba --target <작업폴더>/lib)
import os
os.makedirs(sys.argv[1] + '/data', exist_ok=True)
sys.path.insert(0, sys.argv[1] + "/lib")
from wordfreq import top_n_list, zipf_frequency
out = {}
for lang, n in (("en", 4000), ("ja", 1500), ("zh", 1500), ("ko", 1500)):
    try:
        out[lang] = top_n_list(lang, n * 3)
    except Exception as e:
        pass
    pass
json.dump(out, open(sys.argv[1] + "/data/candidates.json", "w", encoding="utf-8"), ensure_ascii=False)
