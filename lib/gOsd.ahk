/**********************************************************************
    簡易OSDウィンドウ表示 (gOsd.ahk)
     ※ GUI Noは 90(固定)を使用 
        グローバル変数 : 90GuiEdithwnd,g_gOsdCloseMode

    AutoHotkey:     1.1.24以降
    Language:       Japanease
    Platform:       Win10
    Author:         eamat.

  *********************************************************************
    2020.04.23  gLog.ahkを元に作成
*/
__gOsd_AutoExecute_Sample:
    __gOsdTest()
return
__gOsdTest() {
    ; 
;   gOsd_Init(1,,,150,"Black","8be9fd")
;   gOsd_Init(1,80,40,200,,"8be9fd",12,"Ricty Diminished JPYen")
;   gOsd_Init(1,200,,"8be9fd",12,"Ricty Diminished JPYen")
    gOsd_Init(1,230,,"ff79c6",10,"源ノ角ゴシック Code JP R")
    
    gOsd_Draw(Clipboard)
}

;---------------------------------------------------------------------------
;  汎用関数

; gOsd_Init(CloseMode:=2, maxColumn:=80, maxLine:=20, Transparent:=200, BackColor:="44475a", FontColor:="f1fa8c", FontSize:=12, FontName:="meiryo") {
gOsd_Init(CloseMode:=2, Transparent:=200, BackColor:="44475a", FontColor:="f1fa8c", FontSize:=12, FontName:="meiryo") {
;+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;  OSD 初期化  (変数のセットだけ)
;+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    global g_gOsdCloseMode
    global g_gOsdTransparent, g_gOsdBackColor, g_gOsdFontColor, g_gOsdFontSize, g_gOsdFontName
    global g_gOsdmaxColumn, g_gOsdmaxLine

    ; OSD消失時の挙動
    ; GUI作成時にテキスト量に合わせてサイズ調整してるので 2:Destroy推奨
    ; [X] 押しでアプリ終了でいい場合は 1:ExitApp
    g_gOsdCloseMode   := CloseMode      ; (0:hide)  1:ExitApp(for Debug)   2:Destroy

    ; 表示設定
;   g_gOsdmaxColumn   := maxColumn
;   g_gOsdmaxLine     := maxLine
    g_gOsdTransparent := Transparent
    g_gOsdBackColor   := BackColor
    g_gOsdFontColor   := FontColor
    g_gOsdFontSize    := FontSize
    g_gOsdFontName    := FontName

}

gOsd_Draw(osdText:="",ShowPin:=1)  {
;+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;  OSD Window作成 & 表示
;     osdText=""  : 初期文字列
;     CloseMode=0 : GUI閉じた時のモード 0:隠す 1:ExitApp 2:Destroy
;     Show=1      : 初期のGUI表示モード 0:非表示で待機 1:表示する 
;+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;    global g_gOsdEdit1hwnd
    global g_gOsdHwnd
    global g_gOsdTransparent, g_gOsdBackColor, g_gOsdFontColor, g_gOsdFontSize, g_gOsdFontName
    global g_gOsdLineCount

    ; window属性、イベント
    Gui, 90: +LastFound +AlwaysOnTop -Caption +ToolWindow  +Resize 
;   Gui, 90: +LastFound +AlwaysOnTop -Caption +ToolWindow ; +Resize 
    Gui, 90: Font,s%g_gOsdFontSize% c%g_gOsdFontColor% ,%g_gOsdFontName%
    Gui, 90: color,%g_gOsdBackColor%,%g_gOsdBackColor%
    Gui, 90: Margin,10,10

    ; テキストサイズ決定: 1行20桁 ～ 20行80桁
/*
    colum:=_StrLenB(tmpstr:="＿＿＿＿＿＿＿＿＿＿")
    g_gOsdLineCount:=0
    Loop,parse,osdText,`n
    {
        if (80<_StrLenB(A_LoopField)) {
            tmpstr := "＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿＿"
            tmpstr := "________________________________________"
            colum  := 80
            g_gOsdLineCount++
        }
        else if (colum < _StrLenB(A_LoopField)) {
            tmpstr := A_LoopField
            colum  := _StrLenB(A_LoopField)
        }
        g_gOsdLineCount++
    }
    opt := g_gOsdLineCount<20 ? "-VScroll R" g_gOsdLineCount : "R20"
    Gui, 90:Add, Edit,  -border -E0x200 %opt%  HWNDg_gOsdEdit1hwnd ReadOnly, %tmpstr%
*/

    txtOSD := new _gOsd_Edit(osdText,"C20-80 R1-40","90:")
    gOsd_Clear() 
;   opt := g_gOsdLineCount<20 ? "-VScroll R" g_gOsdLineCount : "R20"
 ;   Gui, 90:Add, Edit,  -border -E0x200 %opt%  HWNDg_gOsdEdit1hwnd ReadOnly, %tmpstr%

;    Gui, 90:Add, Edit,  %opt%  HWNDg_gOsdEdit1hwnd ReadOnly, %tmpstr%

    Gui, 90:Show, AutoSize
    g_gOsdHwnd := WinExist()
    WinSet,Transparent,%g_gOsdTransparent%
    gOsd_TextSet(osdText)  ; select外し

    OnMessage(0x20A, "_gOSD_MOUSEWHELL")    ;WM_MOUSEWHELL
    OnMessage(0x207, "_gOSD_MBUTTONDOWN")   ;WM_MBUTTONDOWN 
    OnMessage(0x0201, "_LBUTTONDOWN")

    SetTimer,_gOSD_LBUTTON_Timer,30
}

_LBUTTONDOWN(wParam, lParam) {
    
    ; ウィンドウをつかんで移動 (タイトルバードラッグ相当)
    global g_gOsdHwnd
    
    PostMessage, WM_NCLBUTTONDOWN:=0xA1, HTCAPTION:=2,,, ahk_id %g_gOsdHwnd%        ;WM_NCLBUTTONDOWN
    
}

/*
_StrLenB(str) {
        Return StrPut(str, "CP0")-1
}
*/

; Create a custom Edit box
class _gOsd_Edit {
/*
    __New(str_txt, area_length:="C20-80 R1-20", GuiNo:="")
    {
        this.column := {min:20,max:80,len:0}
        this.line   := {min:1 ,max:20,cnt:0}
        if (RegExMatch(area_length, "C(\d+)-(\d+)",$c)) {
            this.column.min := $c1
            this.column.max := $c1<$c2 ? $c2 : $c1+1
        }
        if (RegExMatch(area_length, "R(\d+)-(\d+)",$r)) {
            this.line.min := $r1
            this.line.max := $r1<$r2 ? $r2 : $r1+1
        }
        this.adjust(str_txt)
        this.option .= " -border -E0x200 ReadOnly"
        Gui, %GuiNo% Add,Edit,% this.option , % this.adust_str
    }
    __Delete() {
    }
*/
    __New(str_txt, area_length:="C20-80 R1-20", GuiNo:="")
    {
        this._str2minmax(this.column:={min:20,max:80,len:0}, "C", area_length)
        this._str2minmax(this.line  :={min:1 ,max:20,cnt:0}, "R", area_length)
        this.adjust(str_txt)
        this.option .= " -border -E0x200 ReadOnly"
        Gui, %GuiNo% Add,Edit,% this.option , % this.adust_str
    }
    
    _str2minmax(byref cls, prefix, range_text) {
        if (RegExMatch(range_text, prefix "(\d+)-(\d+)", $)) {
            cls.min := $1
            cls.max := $1<$2 ? $2 : $1+1
        }
    }

    adjust(str_txt) {
    ; テキスト表示エリアの桁行を算出
    ; max桁を超えた場合は次行送りにしてmax桁に丸める
    ; max行を超えた場合はスクロールバーを表示してスクロール可能にする
        Loop, Parse, str_txt, `n
        {
            len := this._StrLenB(A_LoopField)
            max_len  := max_len < len ? len : max_len
            line_cnt += this.column.max<len ? len//this.column.max : 0  ; 折り返し計算
            line_cnt++
        }
        this.column.len := max_len<this.column.min ? this.column.min : this.column.max<max_len ? this.column.max : max_len
        this.line.cnt   := line_cnt<this.line.min  ? this.line.min   : this.line.max<line_cnt  ? this.line.max   : line_cnt

        this.adust_str:=""
        Loop,% this.column.len
            this.adust_str .="W"
        this.option := (this.line.cnt<this.line.max ? "-VScroll " : "") .  "R" this.line.cnt
        return this.line.cnt
    }

    _StrLenB(str) {
        Return StrPut(str, "CP0")-1
    }
}
gOsd_Show(Show=1)  {
;+++ OSD表示 Show 1:表示 0:非表示 ++++
    s := (Show) ? "Show" : "Hide"
    Gui,90:%s%
}

gOsd_TextSet(str)    {
;++++ OSD テキストセット ++++
    global g_gOsdHwnd
    GuiControl,90:,Edit1,% str
;   ControlFocus,Edit1,ahk_id %g_gOsdHwnd%
}
gOsd_Clear()   {
;+++ OSD テキストクリア ++++
    GuiControl,90:,Edit1,
}

gOsd_WinResize(AddWidth=0, AddHeight=0) {
;++++   ウィンドウサイズ変更+-   +++++
    global g_gOsdHwnd
    WingetPos,,,w,h, ahk_id %g_gOsdHwnd%
    WinMove,ahk_id %g_gOsdHwnd%,,,,% w+AddWidth,% h+AddHeight
}

gOsd_fontSize_Update(addValue) {
;+++++   フォントサイズ+-   ++++++
    global g_gOsdFontSize

    newSize := g_gOsdFontSize + addValue
    newSize := newSize<5 ? 5 : 72<newSize ? 72 : newSize
    Gui, 90: Font,% "s" g_gOsdFontSize:=newSize
    GuiControl, Font, Edit1
}

gOsd_Transparent_Update(addValue) {
;+++++    透明度+-     +++++
    global g_gOsdHwnd
    global g_gOsdTransparent

    newTrans := g_gOsdTransparent + addValue
    newTrans := newTrans<10 ? 10 : 255<newTrans ? 255 : newTrans
    WinSet, Trans,% g_gOsdTransparent:=newTrans, ahk_id %g_gOsdHwnd%
}

gOsd_EditorMode_swich(IsEditor:="Toggle") {
;+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
;   OSD / 簡易エディタ 切替
;   IsEditor   0:OSD(デフォルト) 1:簡易エディタモード それ以外:反転
;+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
    global g_gOsdHwnd
    global g_gOsdLineCount, g_gOsdIsEditorMode

    ; OSD Text : テキストのみ 編集不可
    ; Editor   : タイトルバー リサイズウィンドウ スクロールバー表示 編集可

    g_gOsdIsEditorMode := (IsEditor=1||IsEditor=0) ? IsEditor : (g_gOsdIsEditorMode ? 0 : 1)

    WingetPos,x,y,w,h, ahk_id %g_gOsdHwnd%
    SysGet, scrollbarWidth, 2   ; SM_CXVSCROLL
    SysGet, titlebarHeight, 4   ; SM_CYCAPTION
    SysGet, frameWidth    ,32   ; SM_CXSIZEFRAME
    SysGet, frameHeight   ,33   ; SM_CYSIZEFRAME

    WinOption := g_gOsdIsEditorMode ? "+Caption +Resize" : "-Caption -Resize"
    if (g_gOsdLineCount<20) {
        EditOption := g_gOsdIsEditorMode ? "+VScroll -ReadOnly" : "-VScroll ReadOnly"
        x += frameWidth * (g_gOsdIsEditorMode ? -1 : 1)
        w += scrollbarWidth * (g_gOsdIsEditorMode ? 1 : -1)
    }
    y += (titlebarHeight+frameHeight) * (g_gOsdIsEditorMode ? -1 :  1)
    h += (titlebarHeight+frameHeight) * (g_gOsdIsEditorMode ?  1 : -1)

    Gui, 90: %WinOption%

msgbox,% EditOption
    GuiControl,%EditOption%,Edit1
    GUI, 90: Submit , NoHide ; 表示更新
    WinMove,ahk_id %g_gOsdHwnd%,,% x,% y,% w,% h
;   WinActive("ahk_id " g_gOsdHwnd)
}

gOsd_Close(CloseMode:=1) {
;++++ 終了 ++++
    global g_gOsdCloseMode
    g_gOsdCloseMode := CloseMode
    gosub,90GuiClose
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;   内部使用関数


;======================================
;  timer :: LButton Watch
;======================================
_gOSD_LBUTTON_Timer(){
    static s_IsLButton=0

    if (s_IsLButton == isLButton:=GetKeyState("LButton","P"))
        Return
    s_IsLButton := isLButton
    funcName := isLButton ? "_gOSD_LBUTTON_DOWN" : "_gOSD_LBUTTON_UP"
    IsFunc(funcName)
        %funcName%()
}

_gOSD_LBUTTON_DOWN(){
    global g_gOsdHwnd,g_gOsdIsEditorMode

    if (g_gOsdIsEditorMode)
        return

    CoordMode,Mouse,Relative
;   CoordMode,Mouse,Screen
    MouseGetPos,baseX,baseY,clickhWnd,dragCtlhWnd,3
    WingetPos,winLeft,winTop,winWidth,winHeight,ahk_id %g_gOsdHwnd%

    ;--- 領域外でのクリック :: OSD消す
    if (clickhWnd!=g_gOsdHwnd) {
        
        ; ウィンドウサイズ変更誤爆除け
        ;※ settimerでは MouseDownちょうどのカーソル位置は取れないため正確には動作しない
        if (Instr(A_Cursor,"size")) {           ;暫定
            CoordMode,Mouse,Screen
            MouseGetPos,ScreenX,ScreenY
            if (winLeft-50<ScreenX && ScreenX<winLeft+winWidth+50 && winTop-50<ScreenY && ScreenY<winTop+winHeight+50){
                return
            }
        }
        Gosub,90GuiClose
        SetTimer, _gOSD_LBUTTON_Timer,OFF
        return
    }
    ;--- 領域内でのドラッグ :: ウィンドウをつかんで移動
    else{
        if (Instr(A_Cursor,"size"))
            return

;           PostMessage, 0xA1, 2
/*
        WingetPos,winLeft,winTop,winWidth,winHeight,ahk_id %g_gOsdHwnd%
        While GetKeyState("LButton","P") {
;ToolTip,% A_Cursor
            MouseGetPos,newX,newY
            WinMove,ahk_id %g_gOsdHwnd%,,% winLeft+=newX-baseX,% winTop+=newY-baseY
        }
*/
    }
}

_gOSD_LBUTTON_UP(){
}

;======================================
;  Gui Event
;======================================
_gOSD_MOUSEWHELL(wParam, lParam) {
;--- GUIウィンドウ上でのホイール操作を検知 (WM_MOUSEWHELL)
;https://docs.microsoft.com/en-us/windows/win32/inputdev/wm-mousewheel
    WITHKEY := wparam & 0x00FF
    DELTA   := ((wparam>>16) & 0x8000 ? "-" ((~wparam>>16)&0x7FFF)+1 : (wparam>>16)&0x7FFF)
    X       := (lParam & 0x8000 ? "-"((~lParam)&0x7FFF)+1 : lParam&0x7FFF)
    Y       := ((lParam>>16) & 0x8000 ? "-" ((~lParam>>16)&0x7FFF)+1 : (lParam>>16)&0x7FFF)

    ; [Shift]+[Ctrl]+[Wheel] : Window size change
    if(WITHKEY == 0x000C)  { ; MK_CONTROL+MK_SHIFT
        vol := 0<delta ? 10 : -10
        gOsd_WinResize(vol,vol)
        return
    }

    ; [Ctrl]+[Wheel] : Font size change
    if(WITHKEY & 0x0008)  { ; MK_CONTROL
        global g_gOsdFontSize
        gOsd_fontSize_Update(0<delta ? 1 : -1)
        
        ; フォントサイズに合わせてウィンドウを広げてみる(暫定)
;       gOsd_GetTextWidth()
;       NewWidth := (0<delta ? 1 : -1) * gOsd_GetTextWidth()*1.25
;       global g_gOsdHwnd
;       WinMove,ahk_id %g_gOsdHwnd%,,,,% NewWidth


;       AddHeight:= (0<delta ? 1 : -1) * g_gOsdFontSize
;       gOsd_WinResize(addWidth, AddHeight)
        
        return
    }

    ; [Shift]+[Wheel] : Transparent change
    if(WITHKEY & 0x0004) { ; MK_SHIFT
        gOsd_Transparent_Update(0<delta ? 10 : -10)
        return
    }
}

_gOSD_MBUTTONDOWN(wParam, lParam) {
;--- GUIウィンドウ上での中ボタン押下を検知 (WM_MBUTTONDOWN)
;https://docs.microsoft.com/en-us/windows/win32/inputdev/wm-mbuttondblclk
    WITHKEY := wparam & 0x00FF
    X       := (lParam & 0x8000 ? "-"((~lParam)&0x7FFF)+1 : lParam&0x7FFF)
    Y       := ((lParam>>16) & 0x8000 ? "-" ((~lParam>>16)&0x7FFF)+1 : (lParam>>16)&0x7FFF)

    ;EditorMode / OSD Disp  Switch
    gOsd_EditorMode_swich()
}


90GuiSize() {
    GuiControlGet,e,90:Pos,Edit1
    w := A_GuiWidth - ex -10
    h := A_GuiHeight - ey -10
    GuiControl, 90:MoveDraw, Edit1, W%w% H%h%
}

/*

90GuiSize:
    ifEqual ErrorLevel,1,   return  ;最小化
    _90GuiResize()
return
_90GuiResize() {
    GuiControlGet,e,90:Pos,Edit1
    w := A_GuiWidth - ex -10
    h := A_GuiHeight - ey -10
    GuiControl, 90:MoveDraw, Edit1, W%w% H%h%
}
*/

;-----------------------------
;   GUI表示終了
;-----------------------------
90GuiEscape:
    Gosub,90GuiClose
return
90GuiClose:
    if (!g_gOsdCloseMode)
        Gui,90:Hide
    else if (1 = g_gOsdCloseMode)
       ExitApp
    else if (2 = g_gOsdCloseMode)
       GUI,90:Destroy
return

