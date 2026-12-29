"""확인용(봉인) 자료를 묶고 푼다.

사용:
  python holdout.py seal <폴더>     폴더를 holdout/holdout.zip으로 묶고 파일별 SHA-256을 holdout/SHA256SUMS에 적는다
  python holdout.py verify          묶음이 적힌 해시와 같은지만 본다 (글을 화면에 내지 않는다)
  python holdout.py open <새 폴더>  최종 판정 때 한 번만. 해시를 확인하고 푼다
봉인은 약속이다 (암호가 아니다). 원고 글이 검색에 걸리지 않게 압축해 둔다.
"""
import hashlib
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).parent / "holdout"
ZIP, SUMS = HERE / "holdout.zip", HERE / "SHA256SUMS"


def sums(archive):
    return "".join(f"{hashlib.sha256(archive.read(n)).hexdigest()}  {n}\n" for n in sorted(archive.namelist()))


def main():
    command = sys.argv[1]
    if command == "seal":
        if ZIP.exists():
            raise SystemExit("이미 봉인돼 있다")
        source = Path(sys.argv[2])
        with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED) as z:
            for path in sorted(p for p in source.rglob("*") if p.is_file()):
                # 시각을 고정해 같은 자료면 같은 묶음이 나온다
                z.writestr(zipfile.ZipInfo(path.relative_to(source).as_posix(), (2026, 1, 1, 0, 0, 0)), path.read_bytes(), zipfile.ZIP_DEFLATED)
        with zipfile.ZipFile(ZIP) as z:
            SUMS.write_bytes(sums(z).encode())
        return print("봉인함", hashlib.sha256(ZIP.read_bytes()).hexdigest())
    with zipfile.ZipFile(ZIP) as z:
        if sums(z).encode() != SUMS.read_bytes():
            raise SystemExit("해시가 다르다")
        print(f"해시 일치 ({len(z.namelist())}개)")
        if command == "open":
            target = Path(sys.argv[2])
            if target.exists():
                raise SystemExit("새 폴더를 준다")
            z.extractall(target)


if __name__ == "__main__":
    main()
