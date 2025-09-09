/**********************************************************

Google翻訳をOSD表示する (仮動作)

AutoHotkey  : v1.1.37.02 (last version)
Language    : Japanese
Platform    : Win11 x64
Author      : eamat.
LastUpdate  : 2025.9.9
**********************************************************
C:\Windows\ShellNew\Template.ahk
*/
/*

# 更新履歴
## 2025-09-09
* 処理中はマウスが砂時計アイコンになるように
* OSDウィンドウの操作方法を【使い方】に追記
* 手動でフォントサイズ、透明度を変更した場合、次回起動時に反映されるように
* ini: フォント色を指定できるように
* その他、細かい修正

## 2025-09-08 : GoogleTransGUI.ahk 改名
* ホットキー変更 ひらがなキーだと誤爆が多いため
- 削除
- 翻訳OSD表示     :  [ひらがな], [Ctrl]+t
- 翻訳内容を貼付け :  [半角/全角] ダブルタップ

+ 新割当
+ 翻訳OSD表示     : [半角/全角] ダブルタップ
+ 翻訳内容を貼付け : [Ctrl]+[半角/全角] , [Ctrl]+[ひらがな]

* Trayメニュー作成
+ 使い方
+ クリップボード翻訳
+ 翻訳モードの選択(日本語→英語 / 英語→日本語 / 自動判別)

* iniファイル読み込み

*/


#NoEnv                      ; 変数名を解釈するとき、環境変数を無視する
#SingleInstance FORCE       ; 複数プロセスで実行の禁止
#WinActivateForce           ; タスクバーアイコン点滅防止
#MaxHotkeysPerInterval 70   ; キーリピートエラー防止用
;#HotkeyInterval 5000       ; キーリピートエラー防止用
;#NoTrayIcon                ; 非常駐用
;#Persistent                ; 常駐状態に

AutoExecute:
	SendMode Input              ; 送信中にユーザー操作を後回しにする。
	SetWorkingDir %A_ScriptDir% ; 
	SetTitleMatchMode ,RegEx    ;1:前方 2:中間 3:完全 RegEx:正規表現
	GoSub,main
return

;=============== Include =================
;#include ..\MyScript\Function\
#include lib\GoogleTrans.ahk
#include lib\gOsd.ahk

;-----------------------------
;   main
;-----------------------------
main:
	; INIファイルのパスを設定
	iniFile := A_ScriptDir . "\GoogleTransOSD.ini"

	; INIファイルが存在しない場合、デフォルト値で作成
	IfNotExist, %iniFile%
	{
		IniWrite, 2, %iniFile%, OSD, CloseMode
		IniWrite, 230, %iniFile%, OSD, Transparent
		IniWrite, 44475a, %iniFile%, OSD, BackColor
		IniWrite, f1fa8c, %iniFile%, OSD, FontColorJA
		IniWrite, 8be9fd, %iniFile%, OSD, FontColorEN
		IniWrite, 12, %iniFile%, OSD, FontSize
		IniWrite, メイリオ, %iniFile%, OSD, FontName
	}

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

	; トレイメニューの設定
	Menu, Tray, NoStandard
	Menu, Tray, Add, 【使い方】, MenuHandler
	Menu, Tray, Add
	Menu, Tray, Add, 自動判別(&A), TransModeHandler
	Menu, Tray, Add, 日本語→英語(&J), TransModeHandler
	Menu, Tray, Add, 英語→日本語(&E), TransModeHandler
	Menu, Tray, Check, 自動判別(&A)
	Menu, Tray, Add
	Menu, Tray, Add, 翻訳(クリップボード), MenuHandler
	Menu, Tray, Add
	Menu, Tray, Add, 終了(&X), MenuHandler
	Menu, Tray, Default, 翻訳(クリップボード)
	Menu, Tray, Tip, Google翻訳OSD - テキスト選択して半角/全角キー

	global g_TransMode := "auto"    ; デフォルトは自動判別

	OnExit, ExitScript

return

;-----------------------------
;   終了処理
;-----------------------------
ExitScript:
	;** ini書き込み
	; フォントサイズが変更されていたら保存
	if (g_gOsdFontSize != fontSize) {
		IniWrite, %g_gOsdFontSize%, %iniFile%, OSD, FontSize
	}
	; 透明度が変更されていたら保存
	if (g_gOsdTransparent != transparent) {
		IniWrite, %g_gOsdTransparent%, %iniFile%, OSD, Transparent
	}
ExitApp

;-----------------------------
;   メニューハンドラ
;-----------------------------
MenuHandler:
	if (A_ThisMenuItem = "【使い方】") {
		MsgBox, 64, Google翻訳 On Screen Display - 使い方, 
        (
■ 基本的な使い方：
1. テキストを選択する
2. 「半角/全角」キーをダブルタップ
   → 翻訳結果がOSD（画面上）に表示されます

■ ショートカットキー：
・選択テキストを翻訳：
  - 半角/全角キー ダブルタップ

・翻訳結果を貼り付け：
  - Ctrl + 半角/全角キー
  - Ctrl + ひらがなキー

■ 翻訳モード：
トレイメニューから選択できます
・自動判別（デフォルト）
  - 日本語を含む場合は英語に
  - 英語のみの場合は日本語に
・日本語→英語
・英語→日本語

■ OSD画面の操作方法：
・フォントサイズ変更：
  - [Ctrl] + マウスホイール

・背景の透明度変更：
  - [Shift] + マウスホイール

・ウィンドウサイズ変更：
  - [Shift] + [Ctrl] + マウスホイール

・簡易エディタ切替：
  - マウス中ボタン

■ カスタマイズ：
GoogleTransOSD.ini で以下の設定を変更できます
・フォント（名前、サイズ）
・背景色
・透明度
        )
	}
	else if (A_ThisMenuItem = "終了(&X)") {
		ExitApp
	}
	else if (A_ThisMenuItem = "翻訳(クリップボード)") {
		gOsd_Draw(_translate(A_Clipboard))
	}
return

;-----------------------------
;   翻訳モード選択メニューのハンドラー
;-----------------------------
TransModeHandler:
	Menu, Tray, Uncheck, 自動判別(&A)
	Menu, Tray, Uncheck, 日本語→英語(&J)
	Menu, Tray, Uncheck, 英語→日本語(&E)
	Menu, Tray, Check, %A_ThisMenuItem%

	if (A_ThisMenuItem = "自動判別(&A)")
		g_TransMode := "auto"
	else if (A_ThisMenuItem = "日本語→英語(&J)")
		g_TransMode := "ja2en"
	else if (A_ThisMenuItem = "英語→日本語(&E)")
		g_TransMode := "en2ja"
return


;==============================================
;     HotKeys Event
;==============================================
;AutoHotkey設定メモ　
; 選択文字列に1バイト文字以外が含まれる場合、日本語→英語翻訳　"[^\x01-\x7E]"
;https://qiita.com/draganmaistir/items/0bf4a2ff484523a2dee9

/**
*  選択範囲を翻訳して透過表示
*/
vkF3::  ; 半角/全角 
vkF4::
	; ダブルタップで翻訳文貼り付け
	if (A_TimeSincePriorHotkey < 400) and (A_PriorHotkey == "vkF3" or A_PriorHotkey == "vkF4") {
		if (translated_str := _translate()) {
			gOsd_Draw(translated_str)
		}
	}
return


/**
*  選択範囲を翻訳して貼り付け
*/
^vkF2::   ; Ctrl + ひらがなカタカナ
^vkF3::   ; Ctrl + 半角/全角 
^vkF4::
	_translate_and_paste()
return



;==============================================
;     Functions
;==============================================


/**
*  選択範囲を翻訳して透過表示
* @param target_str : 翻訳する文字列 (空文字列の場合、選択範囲を取得して翻訳する)
*/
_translate(target_str:=""){
	global g_gOsdFontColor, g_TransMode, g_FontColorJA, g_FontColorEN

	if (!IsFunc("gOsd_Init") || !IsFunc("GoogleTranslate")) {
		MsgBox,48,Google翻訳スプリクトが無効になっています。,Not include GoogleTrans.ahk & gOsd.ahk,5
		return
	}

	; マウスカーソルを砂時計に変更
	__SetMouseCursor_WAIT()

	; 選択範囲のテキストをクリップボード経由で取得
	if (target_str == "") {
		clip_save:=Clipboard
		Clipboard:=""
		Send,^c
		ClipWait,2
		if (Clipboard) {
			target_str := Clipboard
		}else{
			target_str := clip_save
		}
	}

	if (target_str != "") {

		; 翻訳モードに応じて処理
		Switch g_TransMode {
			Case "ja2en": 				lang := "en"
			Case "en2ja": 				lang := "ja"

			Default:  ; auto:
				; 選択文字列に1バイト文字以外が含まれる場合、日本語→英語翻訳　"[^\x01-\x7E]"
				;https://qiita.com/draganmaistir/items/0bf4a2ff484523a2dee9

				if (RegExMatch(target_str, "[\p{Hiragana}\p{Katakana}\p{Han}]")) {
					lang := "en"                                    ; to English
				}else{
					lang := "ja"                                    ; to Japanese
				}
		}

		; フォントカラーを設定
		Switch lang {
			Case "ja": g_gOsdFontColor := g_FontColorJA
			Case "en": g_gOsdFontColor := g_FontColorEN
		}

		; 翻訳を実行
		translated := GoogleTranslate(target_str,,lang)
	}

	__RestoreCursor()	; マウスカーソルを元に戻す
	return translated
}

/**
*  選択範囲を翻訳して貼り付け
*/
_translate_and_paste(){
	translated_str := _translate()
	undo_str := Clipboard

	Clipboard:=""
	sleep, 100
	Clipboard := translated_str
	sleep, 100
	Send,^v
	sleep, 100
	Clipboard := undo_str ; 元に戻す用
}

/**
* マウスカーソルを待機状態に変更する
*/
__SetMouseCursor_WAIT(){
	; 参考: https://www.autohotkey.com/board/topic/32608-changing-the-system-cursor/
	; IDC_WAIT (砂時計)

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
