# Google翻訳 OSD (On Screen Display)

選択したテキストをGoogle翻訳で翻訳し、結果を画面上に表示するAutoHotkey(v1)スクリプトです。

## ダウンロード

実行可能なバイナリは[bin/GoogleTransOSD.exe](bin/GoogleTransOSD.exe)からダウンロードできます。

## 機能

- 選択テキストのワンタッチ翻訳（ダブルタップ）
- 翻訳結果のOSD（画面上）表示
- クリップボードテキストの翻訳
- 3つの翻訳モード（自動判別/日本語→英語/英語→日本語）
- カスタマイズ可能なOSD表示設定（フォント、色、透明度）

## 動作環境

- Windows 11 x64
- スタンドアローン実行（AutoHotkeyのインストール不要）

## インストール

1. [bin/GoogleTransOSD.exe](bin/GoogleTransOSD.exe)をダウンロード
2. 任意の場所に保存して実行
3. タスクトレイにアイコンが表示されます

## 使い方

### 基本操作

1. テキストを選択
2. 「半角/全角」キーをダブルタップ
   → 翻訳結果が画面上に表示されます

### ショートカットキー

- **翻訳してOSD表示**:
  - 半角/全角キー ダブルタップ

- **翻訳して貼り付け**:
  - Ctrl + 半角/全角キー
  - Ctrl + ひらがなキー

### OSD画面の操作

- **フォントサイズ変更**:
  - Ctrl + マウスホイール
- **背景の透明度変更**:
  - Shift + マウスホイール
- **ウィンドウサイズ変更**:
  - Shift + Ctrl + マウスホイール
- **簡易エディタ切替**:
  - マウス中ボタン

### トレイメニュー

- **翻訳モード**
  - 自動判別（デフォルト）
  - 日本語→英語
  - 英語→日本語
- クリップボード翻訳
- 使い方
- 終了

## カスタマイズ

設定ファイル `GoogleTransOSD.ini` で以下の項目をカスタマイズできます：

```ini
[OSD]
CloseMode=2      ; 閉じ方の設定
Transparent=230  ; 透明度（0-255）
BackColor=44475a ; 背景色（16進数カラーコード）
FontSize=12      ; フォントサイズ
FontName=meiryo  ; フォント名
```

## プロジェクト構成

```
GoogleTransOSD/
├── README.md
├── GoogleTransOSD.ahk     # メインスクリプト
├── GoogleTransOSD.ini     # 設定ファイル
├── bin/
│   └── GoogleTransOSD.exe # 実行ファイル
├── resource/
│   └── app.ico           # アプリケーションアイコン
└── lib/
    ├── GoogleTrans.ahk   # Google翻訳機能
    └── gOsd.ahk         # OSD表示機能
```

## ビルド方法

AutoHotkey v1.1.37.02で、以下のコマンドを実行：

```
Ahk2Exe.exe /in "GoogleTransOSD.ahk" /out "bin/GoogleTransOSD.exe" /icon "resource/app.ico"
```

## Notes

英語ぜんぜん読めない人が必要にかられて随分前に作った個人用のしょうもないスクリプト  
GitHub Copilot君にお願いして体裁を整えてもらう。Claude Sonnet 3.5賢い。(ahkv2化は諦めた)  
READMDもほぼほぼ全自動で作ってくれる。すごい時代ですね。  
アイコンはwin11プリインのCopilot君にお願いしました。

しかしWin11 24h2の「クリックして実行」に翻訳メニューがないのは何故なんだ  
右クリから直に翻訳できたらこんなしょうもないスクリプト投げ捨てられるのに

## 更新履歴

### 2025-09-09
- 実行ファイル（.exe）を追加
- カスタムアイコンを追加

### 2025-09-08

昔作った GoogleTransGUI.ahk (未発表)を改名

- ホットキーの変更
  - 翻訳OSD表示を半角/全角キーのダブルタップに変更
  - 誤爆防止のためキー配置を見直し
- 新機能の追加
  - 翻訳モード選択メニュー
  - INIファイルによる表示設定のカスタマイズ

## ライセンス

Copyright (c) 2025 eamat.  
Released under the MIT license  
https://opensource.org/licenses/mit-license.php

このプロジェクトはMITライセンスに基づいてライセンスされています。

## 作者

- **作者**: eamat.
- **最終更新**: 2025.9.9
