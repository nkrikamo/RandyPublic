; Archie Shell 0.1.0 | AutoHotkey Unicode v1.1.25.01
; Este plugin inicia solo al abrirse explícitamente. No modifica el shell de Windows.
#NoEnv
#SingleInstance Ignore
#Persistent
SetBatchLines, -1
ListLines, Off
if (!A_IsUnicode) {
    MsgBox, 48, Archie Shell, Se necesita AutoHotkey Unicode v1.1.25.01.
    ExitApp
}
AXS_FirstInit()
return
; Archie Shell 0.1.0 — barra reversible, no sustituye Explorer.
AXS_Start() {
    global AXS
    if (IsObject(AXS) && AXS.enabled)
        return
    AXS := {enabled:true,hwnd:0,apps:[],tray:[],map:{},signature:"",clock:0,hover:0,hoverAt:0,lastTip:0,menu:false}
    Menu, Tray, Check, Barra Shell
    AXS_Refresh(true)
    SetTimer, AXS_RefreshTick, 1800
    SetTimer, AXS_ClockTick, 950
    SetTimer, AXS_TipTick, 210
}
AXS_Stop() {
    global AXS
    if (!IsObject(AXS) || !AXS.enabled)
        return
    AXS.enabled := false
    SetTimer, AXS_RefreshTick, Off
    SetTimer, AXS_ClockTick, Off
    SetTimer, AXS_TipTick, Off
    ToolTip,,,, 17
    Gui, AXShell:Destroy
    for _, item in AXS.apps
        AXS_AppRelease(item)
    for _, item in AXS.tray
        AXS_TrayRelease(item)
    Menu, Tray, Uncheck, Barra Shell
    AXS := ""
}
AXS_FirstInit() {
    Menu, Tray, Tip, Archie Shell 0.1.0
    Menu, Tray, Add, Barra Shell, AXS_ToggleLabel
    Menu, Tray, Default, Barra Shell
    AXS_Start()
}
AXS_ToggleLabel:
if (IsObject(AXS) && AXS.enabled)
    AXS_Stop()
else
    AXS_Start()
return
AXS_BarClose:
AXS_BarEscape:
AXS_Stop()
return
AXS_RefreshTick:
AXS_Refresh()
return
AXS_ClockTick:
AXS_ClockUpdate()
return
AXS_TipTick:
AXS_TipUpdate()
return

AXS_Refresh(force:=false) {
    global AXS
    if (!IsObject(AXS) || !AXS.enabled || AXS.menu || AXS.refreshing)
        return
    AXS.refreshing := true
    apps := [], tray := [], moved := false
    try {
        apps := AXS_AppItems(AXS.hwnd)
        tray := AXS_TrayItems()
        SysGet, mon, MonitorPrimary
        SysGet, area, MonitorWorkArea, %mon%
    } catch ex {
        if (IsObject(AXS))
            AXS.refreshing := false
        for _, item in apps
            AXS_AppRelease(item)
        for _, item in tray
            AXS_TrayRelease(item)
        return
    }
    width := areaRight-areaLeft
    if (width<200)
        width := A_ScreenWidth
    if (width<200)
        width := 720
    signature := areaLeft "|" areaTop "|" width
    for _, item in apps
        signature .= "|a:" item.hwnd ":" item.title ":" item.active ":" item.minimized
    for _, item in tray
        signature .= "|t:" item.hwnd ":" item.child ":" item.title ":" item.x ":" item.y
    if (force || signature!=AXS.signature) {
        oldApps := AXS.apps, oldTray := AXS.tray
        AXS.apps := apps, AXS.tray := tray, AXS.signature := signature
        moved := true
        try AXS_Rebuild(areaLeft, areaTop, width)
        catch ex
            AXS.signature := ""
        for _, item in oldApps
            AXS_AppRelease(item)
        for _, item in oldTray
            AXS_TrayRelease(item)
    }
    if (!moved) {
        for _, item in apps
            AXS_AppRelease(item)
        for _, item in tray
            AXS_TrayRelease(item)
    }
    AXS.refreshing := false
}
AXS_Rebuild(x,y,width) {
    global AXS
    ToolTip,,,, 17
    AXS.map := {}, AXS.hover := 0, AXS.lastTip := 0
    Gui, AXShell:Destroy
    Gui, AXShell:New, -Caption +AlwaysOnTop +ToolWindow -DPIScale +E0x08000000 +Hwndbar +LabelAXS_Bar
    AXS.hwnd := bar
    Gui, AXShell:Margin, 0, 0
    Gui, AXShell:Color, 111923, 111923
    Gui, AXShell:Font, s9 cC7DDF0, Segoe UI
    Gui, AXShell:Add, Text, x8 y9 w55 h18 0x200, ARCHIE
    trayTotal := AXS.tray.Length(), appsTotal := AXS.apps.Length()
    region := Min(9, Max(1, Floor((width-200)/46)))
    shownTray := Min(trayTotal,region)
    if (trayTotal>shownTray)
        shownTray -= 1
    traySlots := Max(1,shownTray+(trayTotal>shownTray?1:0))
    closeX := width-31, clockX := closeX-66, trayX := clockX-12-traySlots*28
    appSlots := Max(1,Floor((trayX-67)/32)), shownApps := Min(appsTotal,appSlots)
    if (appsTotal>shownApps)
        shownApps -= 1
    Loop, %shownApps%
        AXS_AddItem(AXS.apps[A_Index], "app", 65+(A_Index-1)*32)
    if (appsTotal>shownApps)
        AXS_AddText("…",65+shownApps*32,26,"apps-menu",0,"Más ventanas abiertas")
    else if (!appsTotal)
        AXS_AddText("Sin ventanas",65,86,"none",0,"No hay ventanas abiertas para mostrar")
    divX := trayX-7
    Gui, AXShell:Add, Text, x%divX% y6 w1 h25 Background22354C
    Loop, %shownTray%
        AXS_AddItem(AXS.tray[A_Index], "tray", trayX+(A_Index-1)*28)
    if (trayTotal>shownTray)
        AXS_AddText("…",trayX+shownTray*28,24,"tray-menu",0,"Más iconos de bandeja")
    else if (!trayTotal)
        AXS_AddText("▲",trayX,24,"none",0,"Explorer no expone iconos visibles de bandeja en este contexto")
    AXS.clock := AXS_AddText("00:00",clockX,58,"clock",0,"Reloj")
    AXS_AddText("×",closeX,22,"close",0,"Ocultar barra; Explorer sigue igual")
    AXS_ClockUpdate()
    Gui, AXShell:Show, % "x" x " y" y " w" width " h36 NA", Archie Shell
}
AXS_AddText(text,x,w,kind,item,title) {
    global AXS
    Gui, AXShell:Add, Text, % "x" x " y6 w" w " h24 Center 0x200 +0x100 hwndctl", %text%
    AXS_Bind(ctl,kind,item,title)
    return ctl
}
AXS_AddItem(item,kind,x) {
    global AXS
    px := x+3, b := 0, image := ""
    if (kind="app" && item.icon)
        image := "HICON:*" item.icon
    else if (kind="tray") {
        b := AXS_TrayImage(item)
        if (b)
            image := "HBITMAP:*" b
    }
    if (image!="") {
        Gui, AXShell:Add, Picture, % "x" px " y6 w22 h22 +0x100 hwndctl", %image%
        AXS_Bind(ctl,kind,item,item.title)
        if (b)
            DllCall("gdi32\DeleteObject","Ptr",b)
    } else {
        initial := SubStr(Trim(item.title),1,1)
        AXS_AddText(initial=""?"·":initial,px,22,kind,item,item.title)
    }
    if (kind="app" && item.active) {
        Gui, AXShell:Add, Text, % "x" px " y31 w22 h2 Background44C8F5"
    }
}
AXS_Bind(ctl,kind,item,title) {
    global AXS
    AXS.map[ctl] := {kind:kind,item:item,title:title}
    if (kind!="clock" && kind!="none") {
        fn := Func("AXS_Click").Bind(kind, item)
        GuiControl, AXShell:+g, %ctl%, %fn%
    }
}
AXS_Click(kind,item,args*) {
    global AXS
    if (!IsObject(AXS) || !AXS.enabled)
        return
    if (kind="close")
        AXS_Stop()
    else if (kind="app") {
        AXS_AppInvoke(item)
        SetTimer, AXS_RefreshTick, 1800
    } else if (kind="tray") {
        if (!AXS_TrayInvoke(item))
            AXS_TipNotice("Este icono no expone una acción en Windows.")
    } else if (kind="apps-menu" || kind="tray-menu")
        AXS_Overflow(kind="apps-menu"?"app":"tray")
}
AXS_Overflow(kind) {
    global AXS
    list := kind="app"?AXS.apps:AXS.tray
    if (!list.Length())
        return
    AXS.menu := true, AXS.menuKind := kind
    Menu, AXShellMore, UseErrorLevel
    Menu, AXShellMore, DeleteAll
    for i, item in list {
        title := i ". " SubStr(StrReplace(StrReplace(item.title,"&","&&"),Chr(9)),1,100)
        Menu, AXShellMore, Add, %title%, AXS_MenuLabel
    }
    Menu, AXShellMore, Show
    if (IsObject(AXS))
        AXS.menu := false
}
AXS_MenuLabel:
if (IsObject(AXS) && AXS.menu) {
    items := AXS.menuKind="app"?AXS.apps:AXS.tray
    item := items[A_ThisMenuItemPos]
    if IsObject(item)
        AXS_Click(AXS.menuKind,item)
}
return
AXS_ClockUpdate() {
    global AXS
    if (!IsObject(AXS) || !AXS.clock)
        return
    FormatTime, hhmm,, HH:mm
    FormatTime, date,, yyyy-MM-dd
    clk := AXS.clock
    GuiControl, AXShell:, %clk%, %hhmm%
    if IsObject(AXS.map[clk])
        AXS.map[clk].title := date " · " hhmm " (hora de Windows)"
}
AXS_TipUpdate() {
    global AXS
    if (!IsObject(AXS) || !AXS.enabled || AXS.menu)
        return
    MouseGetPos,,, wnd, ctrl, 2
    q := AXS.map[ctrl]
    if (wnd!=AXS.hwnd || !IsObject(q)) {
        if (AXS.lastTip) {
            ToolTip,,,, 17
            AXS.lastTip := 0
        }
        AXS.hover := 0
        return
    }
    if (AXS.hover!=ctrl) {
        ToolTip,,,, 17
        AXS.hover := ctrl, AXS.hoverAt := A_TickCount, AXS.lastTip := 0
    } else if (!AXS.lastTip && A_TickCount-AXS.hoverAt>=350) {
        label := q.title
        ToolTip, %label%,,, 17
        AXS.lastTip := ctrl
    }
}
AXS_TipNotice(s) {
    ToolTip, %s%,,, 17
}
; Archie Shell · ventanas abiertas (AutoHotkey Unicode 1.1.25.01).
; Devuelve ventanas, en orden Z. AXS_AppRelease después de quitar el icono de la UI.
AXS_AppItems(barHwnd:=0) {
    items := []
    foreground := DllCall("user32\GetForegroundWindow","Ptr")
    activeRoot := DllCall("user32\GetAncestor","Ptr",foreground,"UInt",3,"Ptr")
    shell := DllCall("user32\GetShellWindow","Ptr")
    shellDesktop := DllCall("user32\GetDesktopWindow","Ptr")
    WinGet, windows, List
    Loop, % windows {
        hwnd := windows%A_Index%
        if (hwnd=barHwnd || hwnd=shell || hwnd=shellDesktop || !AXS_IsTaskWindow(hwnd))
            continue
        WinGetTitle, title, ahk_id %hwnd%
        title := Trim(title)
        if (title="")
            continue
        pid := 0
        tid := DllCall("user32\GetWindowThreadProcessId","Ptr",hwnd,"UInt*",pid,"UInt")
        if (!pid || !tid)
            continue
        active := hwnd=foreground || (activeRoot && hwnd=activeRoot)
        icon := AXS_WindowIcon(hwnd)
        minimized := !!DllCall("user32\IsIconic","Ptr",hwnd,"Int")
        items.Push({hwnd:hwnd,title:title,icon:icon,active:!!active,minimized:minimized,pid:pid,tid:tid,barHwnd:barHwnd,ownsIcon:!!icon})
    }
    return items
}

AXS_IsTaskWindow(hwnd) {
    if (!hwnd || !DllCall("user32\IsWindowVisible","Ptr",hwnd,"Int"))
        return false
    WinGetClass, cls, ahk_id %hwnd%
    if (cls="Progman" || cls="WorkerW" || cls="Shell_TrayWnd" || cls="Shell_SecondaryTrayWnd" || cls="DV2ControlHost" || cls="MultitaskingViewFrame" || cls="TaskListThumbnailWnd" || cls="tooltips_class32")
        return false
    WinGet, exStyle, ExStyle, ahk_id %hwnd%
    WinGet, style, Style, ahk_id %hwnd%
    if ((style & 0x40000000) || (exStyle & 0x80) || ((exStyle & 0x08000000) && !(exStyle & 0x40000)))
        return false ; WS_CHILD, WS_EX_TOOLWINDOW, WS_EX_NOACTIVATE (unless APPWINDOW).
    owner := DllCall("user32\GetWindow","Ptr",hwnd,"UInt",4,"Ptr")
    if (owner && !(exStyle & 0x40000))
        return false
    ; Invisible UWP roots, suspended windows and windows on another virtual desktop may be cloaked.
    cloak := 0
    try {
        hr := DllCall("dwmapi\DwmGetWindowAttribute","Ptr",hwnd,"UInt",14,"UInt*",cloak,"UInt",4,"Int")
        if (!ErrorLevel && hr=0 && cloak)
            return false
    } catch e {
        ; Older systems can omit DWM attribute 14.
    }
    return true
}

AXS_WindowIcon(hwnd) {
    ; Borrowed icon handles are never destroyed: copy them first.
    for _, kind in [2,0,1] {
        hIcon := 0
        if DllCall("user32\SendMessageTimeoutW","Ptr",hwnd,"UInt",0x7F,"Ptr",kind,"Ptr",0,"UInt",0x3,"UInt",25,"Ptr*",hIcon,"Ptr") {
            if (hIcon) {
                duplicate := DllCall("user32\CopyIcon","Ptr",hIcon,"Ptr")
                if (duplicate)
                    return duplicate
            }
        } else {
            ; If the window stopped answering, avoid another wait for this HWND.
            break
        }
    }
    fn := A_PtrSize=8 ? "user32\GetClassLongPtrW" : "user32\GetClassLongW"
    for _, i in [-34,-14] {
        hIcon := DllCall(fn,"Ptr",hwnd,"Int",i,"Ptr")
        if (hIcon) {
            duplicate := DllCall("user32\CopyIcon","Ptr",hIcon,"Ptr")
            if (duplicate)
                return duplicate
        }
    }
    hIcon := DllCall("user32\LoadIconW","Ptr",0,"Ptr",32512,"Ptr")
    return hIcon ? DllCall("user32\CopyIcon","Ptr",hIcon,"Ptr") : 0
}

AXS_AppInvoke(item) {
    if (!IsObject(item) || !item.hwnd)
        return false
    hwnd := item.hwnd
    pid := 0
    tid := DllCall("user32\GetWindowThreadProcessId","Ptr",hwnd,"UInt*",pid,"UInt")
    if (!tid || tid!=item.tid || pid!=item.pid || !AXS_IsTaskWindow(hwnd))
        return false
    fg := DllCall("user32\GetForegroundWindow","Ptr")
    activeRoot := DllCall("user32\GetAncestor","Ptr",fg,"UInt",3,"Ptr")
    iconic := DllCall("user32\IsIconic","Ptr",hwnd,"Int")
    wasActive := (item.active && item.barHwnd && (fg=item.barHwnd || activeRoot=item.barHwnd))
    if ((fg=hwnd || activeRoot=hwnd || wasActive) && !iconic)
        return !!DllCall("user32\ShowWindowAsync","Ptr",hwnd,"Int",6,"Int")
    if (iconic)
        DllCall("user32\ShowWindowAsync","Ptr",hwnd,"Int",9,"Int")
    if DllCall("user32\SetForegroundWindow","Ptr",hwnd,"Int")
        return true
    ; Windows can restrict foreground activation; let the application flash rather than stealing focus.
    DllCall("user32\FlashWindow","Ptr",hwnd,"Int",1,"Int")
    return false
}

AXS_AppRelease(item) {
    if (!IsObject(item) || !item.ownsIcon || !item.icon)
        return
    DllCall("user32\DestroyIcon","Ptr",item.icon,"Int")
    item.icon := 0, item.ownsIcon := false
}
; Archie optional Explorer notification bridge. AutoHotkey Unicode v1.1.25.01.
; MSAA read-only enumeration. No remote memory, shell-hook injection or Explorer edits.
; Classic Explorer only: modern/custom shells without the classic accessible toolbar
; return an empty list. AXS_TrayImage is optional; callers own a nonzero HBITMAP.

AXS_TrayItems() {
    rows := [], seen := {}
    tray := AXS_TrayRoot()
    if (!tray)
        return rows
    queue := [tray], bars := []
    scanned := 0
    while (queue.Length() && scanned < 96) {
        parent := queue.RemoveAt(1), child := 0
        while (scanned < 96 && (child := DllCall("User32\FindWindowExW", "Ptr", parent, "Ptr", child, "Ptr", 0, "Ptr", 0, "Ptr"))) {
            scanned += 1
            if (!DllCall("User32\IsWindowVisible", "Ptr", child))
                continue
            cls := AXS_TrayClass(child)
            if (cls = "ToolbarWindow32")
                bars.Push(child)
            else
                queue.Push(child)
        }
    }
    for _, bar in bars {
        acc := AXS_TrayAccessible(bar)
        if (!IsObject(acc))
            continue
        try n := acc.accChildCount + 0
        catch e
            continue
        if (n < 1 || n > 512)
            continue
        n := n > 128 ? 128 : n
        vs := 8 + 2 * A_PtrSize
        VarSetCapacity(values, vs*n, 0)
        actual := 0
        hr := DllCall("Oleacc\AccessibleChildren", "Ptr", ComObjValue(acc), "Int", 0, "Int", n, "Ptr", &values, "Int*", actual, "Int")
        if (hr >= 0 && actual > 0 && actual <= n) {
            Loop, %actual%
            {
                off := (A_Index-1)*vs, vt := NumGet(values, off, "UShort")
                inner := acc, id := 0
                if (vt = 3) {
                    id := NumGet(values, off+8, "Int")
                    if (id <= 0)
                        continue
                } else if (vt = 9) {
                    dispatch := NumGet(values, off+8, "Ptr")
                    if (!dispatch)
                        continue
                    inner := AXS_TrayQuery(dispatch)
                    if (!IsObject(inner))
                        continue
                } else {
                    continue
                }
                item := AXS_TrayDescribe(inner,id,bar,tray,A_Index)
                if (!IsObject(item))
                    continue
                location := item.x ":" item.y ":" item.w ":" item.h
                if (!seen.HasKey(location)) {
                    seen[location] := 1
                    rows.Push(item)
                }
            }
        }
        ; Clear every initialized VARIANT, including returned IDispatch references.
        Loop, %n%
            DllCall("OleAut32\VariantClear", "Ptr", &values+(A_Index-1)*vs, "Int")
        if (rows.Length() >= 32)
            break
    }
    while (rows.Length() > 32)
        rows.Pop()
    return rows
}

AXS_TrayRoot() {
    shell := DllCall("User32\FindWindowW", "WStr", "Shell_TrayWnd", "Ptr", 0, "Ptr")
    if (!shell)
        return 0
    tray := DllCall("User32\FindWindowExW", "Ptr", shell, "Ptr", 0, "WStr", "TrayNotifyWnd", "Ptr", 0, "Ptr")
    return tray && DllCall("User32\IsWindowVisible", "Ptr", tray) ? tray : 0
}

AXS_TrayClass(hwnd) {
    VarSetCapacity(cn, 256*2, 0)
    n := DllCall("User32\GetClassNameW", "Ptr", hwnd, "Ptr", &cn, "Int", 256, "Int")
    return n > 0 ? StrGet(&cn,n,"UTF-16") : ""
}

AXS_TrayIID() {
    return "{618736E0-3C3D-11CF-810C-00AA00389B71}"
}

AXS_TrayAccessible(hwnd) {
    VarSetCapacity(iid,16,0)
    if (DllCall("Ole32\CLSIDFromString", "WStr", AXS_TrayIID(), "Ptr", &iid, "Int") < 0)
        return ""
    p := 0
    if (DllCall("Oleacc\AccessibleObjectFromWindow", "Ptr", hwnd, "UInt", 0xFFFFFFFC, "Ptr", &iid, "Ptr*", p, "Int") < 0 || !p)
        return ""
    try return ComObjEnwrap(9,p,1)
    catch e {
        ObjRelease(p)
        return ""
    }
}

AXS_TrayQuery(p) {
    q := 0
    try q := ComObjQuery(p,AXS_TrayIID())
    catch e
        return ""
    if (!q)
        return ""
    try return ComObjEnwrap(9,q,1)
    catch e {
        ObjRelease(q)
        return ""
    }
}

AXS_TrayDescribe(acc,id,bar,tray,index) {
    VarSetCapacity(rx,4,0), VarSetCapacity(ry,4,0)
    VarSetCapacity(rw,4,0), VarSetCapacity(rh,4,0)
    try {
        role := acc.accRole(id)
        state := acc.accState(id)
        title := Trim(acc.accName(id))
        if (role != 0x2B && role != 0x38 && role != 0x39)
            return ""
        if (state = "" || (state & 0x18001) || title = "")
            return ""
        acc.accLocation(ComObjParameter(0x4003,&rx),ComObjParameter(0x4003,&ry)
                      , ComObjParameter(0x4003,&rw),ComObjParameter(0x4003,&rh),id)
    } catch e {
        return ""
    }
    x := NumGet(rx,0,"Int"), y := NumGet(ry,0,"Int")
    w := NumGet(rw,0,"Int"), h := NumGet(rh,0,"Int")
    if (w < 4 || h < 4 || w > 128 || h > 128)
        return ""
    if (!AXS_TrayWithin(bar,x,y,w,h) || !AXS_TrayWithin(tray,x,y,w,h))
        return ""
    return {title:title, icon:0, acc:acc, child:id, hwnd:bar, tray:tray, role:role
          , state:state, index:index, x:x, y:y, w:w, h:h}
}

AXS_TrayWithin(hwnd,x,y,w,h) {
    if (!DllCall("User32\IsWindowVisible", "Ptr", hwnd))
        return false
    VarSetCapacity(rect,16,0)
    if (!DllCall("User32\GetWindowRect", "Ptr", hwnd, "Ptr", &rect))
        return false
    return x >= NumGet(rect,0,"Int") && y >= NumGet(rect,4,"Int")
        && x+w <= NumGet(rect,8,"Int") && y+h <= NumGet(rect,12,"Int")
}

AXS_TrayFresh(item) {
    if (!IsObject(item) || !item.hwnd || !item.acc)
        return ""
    ; Re-enumerate: an index on a live Explorer toolbar can refer to another icon
    ; after it changes. Do not invoke stale, moved, invisible or ambiguous items.
    candidate := "", count := 0
    for _, x in AXS_TrayItems() {
        if (x.hwnd = item.hwnd && x.tray = item.tray && x.index = item.index
         && x.child = item.child && x.role = item.role && x.title == item.title
         && x.x = item.x && x.y = item.y && x.w = item.w && x.h = item.h) {
            candidate := x, count += 1
        }
    }
    return count = 1 ? candidate : ""
}

AXS_TrayInvoke(item) {
    x := AXS_TrayFresh(item)
    if (!IsObject(x))
        return false
    try {
        if (x.acc.accDefaultAction(x.child) = "")
            return false
        x.acc.accDoDefaultAction(x.child)
        return true
    } catch e {
        return false
    }
}

AXS_TrayRelease(item) {
    ; acc is an owning AHK COM wrapper. Drop our ref; do not call ObjRelease on it.
    ; HBITMAP returned by AXS_TrayImage has separate caller ownership.
    if (IsObject(item))
        item.acc := ""
}

AXS_TrayImage(item) {
    ; Toolbar-only WM_PRINTCLIENT. No reads from the screen or other windows.
    ; Use on demand, not per timer tick. Return 0 when Explorer will not paint.
    x := AXS_TrayFresh(item)
    if (!IsObject(x))
        return 0
    VarSetCapacity(rect,16,0), VarSetCapacity(point,8,0)
    if (!DllCall("User32\GetClientRect", "Ptr", x.hwnd, "Ptr", &rect)
     || !DllCall("User32\ClientToScreen", "Ptr", x.hwnd, "Ptr", &point))
        return 0
    bw := NumGet(rect,8,"Int"), bh := NumGet(rect,12,"Int")
    sx := x.x-NumGet(point,0,"Int"), sy := x.y-NumGet(point,4,"Int")
    if (bw < 4 || bh < 4 || bw > 4096 || bh > 4096 || bw*bh > 524288
     || sx < 0 || sy < 0 || sx+x.w > bw || sy+x.h > bh)
        return 0
    dc := DllCall("User32\GetDC", "Ptr", 0, "Ptr")
    if (!dc)
        return 0
    bdc := 0, odc := 0, allBmp := 0, outBmp := 0, bOld := 0, oOld := 0, success := false
    try {
        bdc := DllCall("Gdi32\CreateCompatibleDC", "Ptr", dc, "Ptr")
        odc := DllCall("Gdi32\CreateCompatibleDC", "Ptr", dc, "Ptr")
        allBmp := DllCall("Gdi32\CreateCompatibleBitmap", "Ptr", dc, "Int", bw, "Int", bh, "Ptr")
        outBmp := DllCall("Gdi32\CreateCompatibleBitmap", "Ptr", dc, "Int", x.w, "Int", x.h, "Ptr")
        if (!bdc || !odc || !allBmp || !outBmp)
            return 0
        bOld := DllCall("Gdi32\SelectObject", "Ptr", bdc, "Ptr", allBmp, "Ptr")
        oOld := DllCall("Gdi32\SelectObject", "Ptr", odc, "Ptr", outBmp, "Ptr")
        if (!bOld || bOld = -1 || !oOld || oOld = -1)
            return 0
        ; Limit a hung Explorer UI; a provider that ignores this request gives fallback.
        ignored := 0
        DllCall("Gdi32\PatBlt", "Ptr", bdc, "Int", 0, "Int", 0, "Int", bw, "Int", bh, "UInt", 0x42)
        if (!DllCall("User32\SendMessageTimeoutW", "Ptr", x.hwnd, "UInt", 0x318, "Ptr", bdc, "Ptr", 0x0C
            , "UInt", 3, "UInt", 100, "Ptr*", ignored, "Ptr"))
            return 0
        color := DllCall("Gdi32\GetPixel", "Ptr", bdc, "Int", sx, "Int", sy, "UInt")
        variety := false
        Loop, 5
        {
            dx := sx+Floor((x.w-1)*(A_Index-1)/4)
            Loop, 5
            {
                dy := sy+Floor((x.h-1)*(A_Index-1)/4)
                if (DllCall("Gdi32\GetPixel", "Ptr", bdc, "Int", dx, "Int", dy, "UInt") != color)
                    variety := true
            }
        }
        if (!variety)
            return 0
        success := !!DllCall("Gdi32\BitBlt", "Ptr", odc, "Int", 0, "Int", 0, "Int", x.w, "Int", x.h
                         , "Ptr", bdc, "Int", sx, "Int", sy, "UInt", 0xCC0020)
        return success ? outBmp : 0
    } finally {
        if (bOld && bOld != -1)
            DllCall("Gdi32\SelectObject", "Ptr", bdc, "Ptr", bOld)
        if (oOld && oOld != -1)
            DllCall("Gdi32\SelectObject", "Ptr", odc, "Ptr", oOld)
        if (allBmp)
            DllCall("Gdi32\DeleteObject", "Ptr", allBmp)
        if (outBmp && !success)
            DllCall("Gdi32\DeleteObject", "Ptr", outBmp)
        if (bdc)
            DllCall("Gdi32\DeleteDC", "Ptr", bdc)
        if (odc)
            DllCall("Gdi32\DeleteDC", "Ptr", odc)
        DllCall("User32\ReleaseDC", "Ptr", 0, "Ptr", dc)
    }
}
