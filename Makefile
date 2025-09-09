# AutoHotkey 実行ファイル
AHK := "$(USERPROFILE)\scoop\apps\autohotkey\current\v1.1.37.02\AutoHotkeyU64.exe"

# Ahk2Exe コンパイラ
AHK2EXE := "Ahk2Exe.exe"

# ソースと出力
SRC0 := GoogleTransOSD.ahk
SRC1 := GTO-once.ahk
OUT0 := bin\GoogleTransOSD.exe
OUT1 := bin\GTO-once.exe
ICON := resource\app.ico


# デフォルトターゲット
all: run

# スクリプトを実行
run:
	$(AHK) $(SRC1) $(ARGS)

# スクリプトを exe にコンパイル
build:
	$(AHK2EXE) /in $(SRC0) /out $(OUT0) /icon $(ICON) /base $(AHK)
	$(AHK2EXE) /in $(SRC1) /out $(OUT1) /icon $(ICON) /base $(AHK)

# 後片付け
clean:
	del $(OUT0) 
	del $(OUT1)
