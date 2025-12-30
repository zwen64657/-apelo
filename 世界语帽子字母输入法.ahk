; 世界语帽子字母输入法 (Tab切换版)
; 作者: 1877303149@qq.com
; 使用方法: 
; 1. 按 Tab 切换启用/禁用状态
; 2. 启用后使用 分号+字母 输入世界语字符 (如 ;c = ĉ)
; 3. 按两下分号+字母 输入大写字符 (如 ;;c = Ĉ)
; 4. 大写规则: 严格依据 CapsLock 状态 (灯亮=全大写, 灯灭=全小写)

#NoEnv
#SingleInstance Force
SendMode InputThenPlay
SetKeyDelay, 0, 0

; 全局变量
g_enabled := false
g_semicolon_count := 0

; 系统托盘菜单设置
Menu, Tray, NoStandard
Menu, Tray, Add, 使用方法, ShowHelp
Menu, Tray, Add
Menu, Tray, Add, 退出, ExitScript
Menu, Tray, Default, 使用方法
Menu, Tray, Icon, shell32.dll, 171
Menu, Tray, Tip, 世界语输入法 (Tab切换)

; 启动时显示一次使用说明
SetTimer, ShowStartupTip, -500

; Tab 作为切换开关
Tab::
    g_enabled := !g_enabled
    if (g_enabled) {
        Menu, Tray, Tip, 世界语输入法: 已启用`n(分号+字母)
        ToolTip, 世界语输入法已启用
    } else {
        Menu, Tray, Tip, 世界语输入法: 已禁用
        ToolTip, 世界语输入法已禁用
    }
    SetTimer, RemoveToolTip, 1000
Return

; 移除提示信息
RemoveToolTip:
    ToolTip
    SetTimer, RemoveToolTip, Off
Return

; 字母键处理 (通用逻辑)
#If g_enabled

; 分号键处理
SC027::
    g_semicolon_count++
    SetTimer, HandleTimeout, 300
Return

; --- 字母定义区域 ---

c::
    CheckAndSend("c", "ĉ", "Ĉ")
Return

g::
    CheckAndSend("g", "ĝ", "Ĝ")
Return

h::
    CheckAndSend("h", "ĥ", "Ĥ")
Return

j::
    CheckAndSend("j", "ĵ", "Ĵ")
Return

s::
    CheckAndSend("s", "ŝ", "Ŝ")
Return

u::
    CheckAndSend("u", "ŭ", "Ŭ")
Return

; --------------------

#If

; 检查并发送字符的函数 (严格依据 CapsLock)
CheckAndSend(normal, lower, upper) {
    global g_semicolon_count
    
    ; 获取 CapsLock 状态 (On=1, Off=0)
    is_caps := GetKeyState("CapsLock", "T")
    
    if (g_semicolon_count = 1) {
        ; 如果按了一次分号
        if (is_caps)
            SendRaw, % upper  ; 大写锁定开 -> 输出大写帽子
        else
            SendRaw, % lower  ; 大写锁定关 -> 输出小写帽子
            
    } else if (g_semicolon_count >= 2) {
        ; 如果按了两次或以上分号 (强制大写逻辑)
        SendRaw, % upper
        
    } else {
        ; 如果没按分号，直接输入普通字母
        if (is_caps) {
            StringUpper, normal_upper, normal
            SendRaw, % normal_upper
        } else {
            SendRaw, % normal
        }
    }
    
    ; 重置状态
    if (g_semicolon_count > 0) {
        g_semicolon_count := 0
        SetTimer, HandleTimeout, Off
    }
}

; 超时处理 (如果按了分号但没有按字母，则输出分号本身)
HandleTimeout:
    if (g_semicolon_count >= 1) {
        Loop, % g_semicolon_count
            SendRaw, % ";"
    }
    g_semicolon_count := 0
    SetTimer, HandleTimeout, Off
Return

; 显示使用帮助 (托盘菜单)
ShowHelp:
    MsgBox, 64, 世界语输入法使用说明, 
    (
    [使用方法]
    
    1. 切换状态: 按 [Tab] 键 启用/禁用输入法。
    
    2. 输入小写帽子: 按 [分号] + [字母]
       例如: ; + c = ĉ (当 CapsLock 灯灭时)
       
    3. 输入大写帽子: 
       A. 按 [分号] + [字母] (当 CapsLock 灯亮时)
       B. 或者 按 [分号] x2 + [字母] (强制大写)
       
    4. 普通字母: 直接输入字母，根据 CapsLock 状态决定大小写。

    [联系作者]
    1877303149@qq.com
    )
Return

; 启动提示
ShowStartupTip:
    ToolTip, 脚本已运行 - 右键托盘查看使用方法
    SetTimer, RemoveToolTip, 3000
Return

; 退出脚本
ExitScript:
ExitApp