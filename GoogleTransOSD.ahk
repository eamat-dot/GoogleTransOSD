/**********************************************************

Google翻訳をOSD表示する (仮動作)

AutoHotkey  : v1.1.37.02 (last version)
Language    : Japanese
Platform    : Win11 x64
Author      : eamat.
LastUpdate  : 2025.9.8
**********************************************************
C:\Windows\ShellNew\Template.ahk
*/
/*

# 更新履歴
## 2025-09-08 : GoogleTransGUI.ahk 改名
### ホットキー変更 ひらがなキーだと誤爆が多いため
- 削除
- 翻訳OSD表示     :  [ひらがな], [Ctrl]+t
- 翻訳内容を貼付け :  [半角/全角] ダブルタップ

- 新割当
- 翻訳OSD表示     : [半角/全角] ダブルタップ
- 翻訳内容を貼付け : [Ctrl]+[半角/全角] , [Ctrl]+[ひらがな]

### メニューを新たに追加

- 使い方
- クリップボード翻訳
- 翻訳モードの選択(日本語→英語 / 英語→日本語 / 自動判別)

### iniファイル読み込み
- フォントを外部から指定できるように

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
	Gosub,GTG_main
return

;=============== Include =================
;#include ..\MyScript\Function\
#include lib\GoogleTrans.ahk
#include lib\gOsd.ahk

;-----------------------------
;   main
;-----------------------------
GTG_main:
	; INIファイルのパスを設定
	iniFile := A_ScriptDir . "\GoogleTransOSD.ini"

	; INIファイルが存在しない場合、デフォルト値で作成
	IfNotExist, %iniFile%
	{
		IniWrite, 2, %iniFile%, OSD, CloseMode
		IniWrite, 230, %iniFile%, OSD, Transparent
		IniWrite, 44475a, %iniFile%, OSD, BackColor
		IniWrite, 12, %iniFile%, OSD, FontSize
		IniWrite, meiryo, %iniFile%, OSD, FontName
	}

	; INIファイルから設定を読み込み
	IniRead, closeMode, %iniFile%, OSD, CloseMode, 2
	IniRead, transparent, %iniFile%, OSD, Transparent, 230
	IniRead, backColor, %iniFile%, OSD, BackColor, 44475a
	IniRead, fontSize, %iniFile%, OSD, FontSize, 12
	IniRead, fontName, %iniFile%, OSD, FontName, meiryo
	;	IniRead, fontName, %iniFile%, OSD, FontName, Ricty Diminished JPYen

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

return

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
;   終了処理
;-----------------------------
AHK_OnExit:
	;   IniWrite()
ExitApp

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
;     Functions
;==============================================
_translate(target_str=""){
	global g_gOsdFontColor, g_TransMode

	if (!IsFunc("gOsd_Init") || !IsFunc("GoogleTranslate")) {
		MsgBox,48,Google翻訳スプリクトが無効になっています。,Not include GoogleTrans.ahk & gOsd.ahk,5
		return
	}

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
		if (g_TransMode = "ja2en") {
			lang := "en"
			g_gOsdFontColor := "8be9fd"
		}
		else if (g_TransMode = "en2ja") {
			lang := "ja"
			g_gOsdFontColor := "f1fa8c"
		}
		else {  ; auto
			if (RegExMatch(target_str, "[\p{Hiragana}\p{Katakana}\p{Han}]")) {
				lang := "en"                                    ; to English
				g_gOsdFontColor := "8be9fd"
			}else{
				lang := "ja"                                    ; to Japanease
				g_gOsdFontColor := "f1fa8c"
			}
		}
		return GoogleTranslate(target_str,,lang)
	}
}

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
