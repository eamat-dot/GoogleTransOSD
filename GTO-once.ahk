/**********************************************************
Google翻訳をOSD表示する (ワンショット版)

AutoHotkey  : v1.1.37.02 (last version)
Language    : Japanese
Platform    : Win11 x64
Author      : eamat.
LastUpdate  : 2025.9.9

使用例：
GTO-once.ahk "翻訳したい文字列"
GTO-once.ahk "C:\path\to\file.txt"
**********************************************************
*/

#NoEnv                      ; 変数名を解釈するとき、環境変数を無視する
#SingleInstance FORCE       ; 複数プロセスで実行の禁止
#WinActivateForce          ; タスクバーアイコン点滅防止
#NoTrayIcon                ; 非常駐用

AutoExecute:
	SendMode Input              ; 送信中にユーザー操作を後回しにする。
	SetWorkingDir %A_ScriptDir% ; 
	SetTitleMatchMode ,RegEx    ;1:前方 2:中間 3:完全 RegEx:正規表現
	GoSub,main
return

;=============== Include =================
#include lib\GoogleTrans.ahk
#include lib\gOsd.ahk

;-----------------------------
;   main
;-----------------------------
main:
	; INIファイルのパスを設定
	iniFile := A_ScriptDir . "\GoogleTransOSD.ini"

	; INIファイルから設定を読み込み
	IniRead, closeMode, %iniFile%, OSD, CloseMode, 2
	IniRead, transparent, %iniFile%, OSD, Transparent, 230
	IniRead, backColor, %iniFile%, OSD, BackColor, 44475a
	IniRead, g_FontColorJA, %iniFile%, OSD, FontColorJA, f1fa8c
	IniRead, g_FontColorEN, %iniFile%, OSD, FontColorEN, 8be9fd
	IniRead, fontSize, %iniFile%, OSD, FontSize, 12
	IniRead, fontName, %iniFile%, OSD, FontName, メイリオ

	gOsd_Init(closeMode
		, transparent
		, backColor
		,
		, fontSize
		, fontName)

	; コマンドライン引数を取得
	target_str := ""
	Loop, %0%
	{
		param := %A_Index%
		target_str .= (A_Index > 1 ? " " : "") . param
	}

	if (target_str = "") {
		MsgBox, 48, Error, 翻訳する文字列またはファイルを指定してください。`n使用例:`n  GTO-once.ahk "翻訳したい文字列"`n  GTO-once.ahk "C:\path\to\file.txt"
		ExitApp
	}

	; ファイルパスが指定された場合、ファイルの内容を読み込む
	if (FileExist(target_str)) {
		FileEncoding, UTF-8
		FileRead, file_content, %target_str%
		if (!ErrorLevel) {
			target_str := file_content
		}
		else {
			MsgBox, 48, Error, ファイルの読み込みに失敗しました: %target_str%
			ExitApp
		}
	}    

	; マウスカーソルを砂時計に変更
	__SetMouseCursor_WAIT()

	; 翻訳処理
	if (RegExMatch(target_str, "[\p{Hiragana}\p{Katakana}\p{Han}]")) {
		lang := "en"                  ; to English
		g_gOsdFontColor := g_FontColorEN
	}else{
		lang := "ja"                  ; to Japanese
		g_gOsdFontColor := g_FontColorJA
	}

	; 翻訳を実行
	if (translated := GoogleTranslate(target_str,,lang)) {
		gOsd_Draw(translated)
	}

	__RestoreCursor()  ; マウスカーソルを元に戻す

	; OSDウィンドウが閉じられるのを待つ
	WinWaitClose, % "ahk_id " . g_gOsdHwnd

ExitApp

;==============================================
;     Functions
;==============================================
/**
* マウスカーソルを待機状態に変更する
*/
__SetMouseCursor_WAIT(){
	__RestoreCursor()
	hCursor  := DllCall("LoadCursor", Uint, 0, Int, IDC_WAIT:=32514) 
	Cursors = 32512,32513,32514,32515,32516,32640,32641,32642,32643,32644,32645,32646,32648,32649,32650,32651
	Loop, Parse, Cursors, `,
		DllCall("SetSystemCursor", Uint, hCursor , Int, A_Loopfield )
}

/**
* マウスカーソルを元に戻す
*/
__RestoreCursor() {
	return DllCall("SystemParametersInfo", "uint", SPI_SETCURSORS := 0x57, "uint", 0, "ptr", 0, "uint", 0)
}
