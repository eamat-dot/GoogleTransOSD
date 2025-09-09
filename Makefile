# AutoHotkey 実行ファイル
AHK := "$(USERPROFILE)\scoop\apps\autohotkey\current\v1.1.37.02\AutoHotkeyU64.exe"
# Ahk2Exe コンパイラ
AHK2EXE := "Ahk2Exe.exe"

# ソースと出力
SRC := GoogleTransOSD.ahk
OUT := bin/GoogleTransOSD.exe
ICON := resource/icon.ico

# デフォルトターゲット
all: run

# スクリプトを実行
run:
	$(AHK) $(SRC)

# スクリプトを exe にコンパイル
build:
	$(AHK2EXE) /in $(SRC) /out $(OUT) /icon $(ICON) /base $(AHK)

# 後片付け
clean:
	del $(OUT)
