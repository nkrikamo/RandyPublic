# Archie source update 1.6.27 -> 1.6.29. No network, credentials, site data, or execution of Archie.
param([string]$ArchieRoot=$PSScriptRoot,[switch]$Apply)
$ErrorActionPreference='Stop'
$records=@'
[{"name":"Archie AutoHotkey.ahk","before":"2c3deb6205a1396819166a1629fd5a2771bd6bfc680de20b852e037508930f71","after":"4293964925d3a303adcce00558a5b946b4ea861435cfb0c416bb4158f102066c","bom":true,"crlf":true,"edits":[{"start":0,"delete":1,"insert":["; Archie AutoHotkey 1.6.29 | Objetivo exacto: AutoHotkey 1.1.25.01"]},{"start":8,"delete":1,"insert":["    return \"1.6.29\""]},{"start":276,"delete":0,"insert":["if (!AXWindowArg)","    SetTimer, AXCerebro_AutoStart, -1000"]},{"start":724,"delete":0,"insert":["AXCerebro_AutoStart:","AXCerebro_AutoCheck()","return","","AXCerebro_AutoCheck() {","    global AE","    static tries := 0, running := false","    if (running)","        return","    helper := A_ScriptDir \"\\CerebroPairingPanel.ps1\"","    if (!FileExist(helper)) {","        GuiControl, Archie:, AXCerebroState, Puente Cerebro no incluido","        return","    }","    if (!InStr(FileExist(A_ScriptDir \"\\cerebro2\"),\"D\")) {","        GuiControl, Archie:, AXCerebroState, Sin carpeta cerebro2 junto a Archie \u00b7 acceso anterior conservado","        return","    }","    running := true","    tries++","    GuiControl, Archie:, AXCerebroState, Cerebro \u00b7 comprobando Secret y alcance\u2026","    command := Chr(34) A_WinDir \"\\System32\\WindowsPowerShell\\v1.0\\powershell.exe\" Chr(34) \" -NoProfile -NonInteractive -STA -File \" Chr(34) helper Chr(34) \" -AutoConnect\"","    RunWait, %command%,, Hide UseErrorLevel","    result := ErrorLevel","    running := false","    if (result=0)","        msg := \"Cerebro \u00b7 v\u00ednculo y alcance de Pasos confirmados (Regente)\"","    else if (result=10)","        msg := \"Cerebro \u00b7 falta cerebro2/Sistema/acceso.cerebro.json\"","    else if (result=11)","        msg := \"Cerebro \u00b7 identidad o Secret inv\u00e1lido/vencido; sin cambios\"","    else if (result=12)","        msg := \"Cerebro \u00b7 otra ra\u00edz vinculada; acceso previo conservado\"","    else if (result=13)","        msg := \"Cerebro \u00b7 gateway rechaza la autorizaci\u00f3n; no se reintenta\"","    else if (result=14 || result=16) {","        msg := \"Cerebro \u00b7 puente ocupado o sin respuesta; acceso conservado\"","        if (tries<3)","            SetTimer, AXCerebro_AutoStart, -30000","    } else","        msg := \"Cerebro \u00b7 comprobaci\u00f3n no confirmada\"","    GuiControl, Archie:, AXCerebroState, %msg%","}",""]},{"start":846,"delete":2,"insert":["    ; Inventario local completo. La generaci\u00f3n anterior cede al navegar sin","    ; publicar filas de otra carpeta; el orden final queda en AE_Render.","    epoch := ++AE.scanEpoch, scanDir := AE.dir, rows := [], scanned := 0","    AE.rows := []","    root := AE_Join(scanDir,\"*\")"]},{"start":850,"delete":0,"insert":["        if (Mod(++scanned,128)=0) {","            Sleep, -1","            if (epoch!=AE.scanEpoch || scanDir!=AE.dir)","                return false","        }"]},{"start":852,"delete":2,"insert":[]},{"start":858,"delete":1,"insert":["        rows.Push(AX_Row(A_LoopFileName,kind,A_LoopFileSize,when,folder,A_LoopFileFullPath))"]},{"start":860,"delete":0,"insert":["    if (epoch!=AE.scanEpoch || scanDir!=AE.dir)","        return false","    AE.rows := rows"]},{"start":890,"delete":3,"insert":["    ; El mismo filtro de nombre opera sobre cualquiera de los dos or\u00edgenes de filas.","    GuiControlGet, cond, Archie:, AESearch"]},{"start":934,"delete":2,"insert":["    AE_Say(countText \".\")"]}]},{"name":"CerebroPairingPanel.ps1","before":"e22214c9e1b2ab85bbf6f33281fe4851716136232dd896920f7e766ef5bdb3a1","after":"17b3f0dafbf449e66d0f80710ca30a37515205357dcfd803030906bb5f6067fe","bom":true,"crlf":true,"edits":[{"start":1,"delete":1,"insert":["param([ValidateSet('','cerebro','drive','github-private','github-public','library','adobe')][string]$FilesProvider='', [string]$FilesRequest='', [string]$FilesResponse='', [string]$FilesRootHint='', [switch]$FilesNativeRouter, [switch]$FilesSyncClock, [switch]$AutoConnect)"]},{"start":16,"delete":1,"insert":["if(-not $mutex.WaitOne(0)){$mutex.Dispose();if($AutoConnect){exit 16};exit}"]},{"start":172,"delete":1,"insert":[" if(!(Exact $c @('accountScope','capability','expiresAt','gateway','rootHash','rootId','schema')) -or $c.schema -cne 'cerebro-app-access/1' -or $c.gateway -cne $Gateway -or $c.rootHash -cne $r.markerSha -or $c.rootId -cne $r.rootId -or $c.accountScope -cne $r.accountScope -or !(Hex64 $c.capability) -or $c.capability -ceq ('0'*64) -or !(CountValue $c.expiresAt) -or $c.expiresAt -le (NowMs)){throw 'access'}"]},{"start":191,"delete":0,"insert":["}","# Descubrimiento relativo exacto; no busca claves en otras carpetas ni copia el Secret.","function Discover-ArchieAdjacentRoot {"," $dir=Join-Path $PSScriptRoot 'cerebro2'"," $path=Join-Path $dir 'Sistema\\acceso.cerebro.json'"," if(!(Test-Path -LiteralPath $path -PathType Leaf)){return $null}"," return ReadRoot $dir","}","function Invoke-ArchieAutoConnect {"," $StateFile=$AutoPath"," $k=$null"," try {","  $root=Discover-ArchieAdjacentRoot","  if(!$root){return 10}","  $script:selected=$root","  $s=LoadState","  if($s -and $s.pair -and !(SameRoot $root $s.pair.root)){return 12}","  $k=Key","  if(!$s -or !$s.pair -or !(CountValue $s.pair.expiresAt) -or $s.pair.expiresAt -le (NowMs)){","   LinkAccess $k","   $s=LoadState","  }","  [void](GetGrant $s $k)","  return 0"," } catch {","  switch -Exact ($_.Exception.Message) {","   'V\u00ednculo rechazado o revocado; vuelve a vincular' {return 13}","   'Gateway no disponible o solicitud no confirmada' {return 14}","   default {return 11}","  }"," } finally {if($k){$k.Dispose()}}"]},{"start":721,"delete":0,"insert":["if($AutoConnect){"," try{$code=Invoke-ArchieAutoConnect}finally{$mutex.ReleaseMutex();$mutex.Dispose()}"," exit $code","}"]},{"start":1045,"delete":0,"insert":["if(!$script:selected){"," try{","  $candidate=Discover-ArchieAdjacentRoot","  if($candidate){$script:selected=$candidate;$rootLabel.Text='Ra\u00edz cerebro2 junto a Archie detectada; Secret no copiado.'}"," }catch{Pending 'Identidad de cerebro2 junto a Archie inv\u00e1lida; acceso anterior conservado.'}","}"]}]},{"name":"ArchieFilesBridge.ps1","before":"5ccf59927511a353554ab7bd2f0fb29c78ebebd98c31382174ef399cbb3365ea","after":"43be86e8847023b9b367b769d09d0b697388c8149b1a2457b1c48ae69e0481e6","bom":true,"crlf":false,"edits":[{"start":37,"delete":0,"insert":[" elseif(Discover-ArchieAdjacentRoot){$candidate=Discover-ArchieAdjacentRoot}"]}]},{"name":"centro-1617.ahk","before":"bab65031061374072f3e96f1de3cd08d28e1fd534f49aad68009ae39b7f5aa68","after":"56a075c71d32b92c2d5150b4b86c9fc7e2e2446f4619e4d9cccc9fbb39faede5","bom":true,"crlf":true,"edits":[{"start":264,"delete":0,"insert":["    if (mode=\"folder\")","        w.base := details"]},{"start":288,"delete":1,"insert":["        if (mode!=\"folder\" && w.base!=AE.dir)"]},{"start":295,"delete":0,"insert":["            targetParent := w.base"]},{"start":296,"delete":1,"insert":["            return AXW_Mkdir(val,targetParent)"]},{"start":496,"delete":1,"insert":["AXW_Mkdir(n,parent) {"]},{"start":498,"delete":21,"insert":["    if (!AE_Name(n) || n=\".\" || n=\"..\" || RegExMatch(n,\"[. ]$\") || RegExMatch(n,\"i)^(?:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:[.]|$)\"))","        return AE_Say(\"Nombre de carpeta no v\u00e1lido.\",\"error\")","    if (parent=\"\" || !InStr(FileExist(parent),\"D\"))","        return AE_Say(\"No existe la carpeta de destino original: \" parent,\"error\")","    dst := AE_Join(parent,n)","    if FileExist(dst)","        return AE_Say(\"Ya existe un elemento con ese nombre.\",\"error\")","    if (!DllCall(\"CreateDirectoryW\",\"WStr\",dst,\"Ptr\",0,\"Int\")) {","        code := A_LastError","        return AE_Say(\"No se pudo crear la carpeta. C\u00f3digo de Windows: \" code,\"error\")","    }","    AXKeys_Push([{s:\"\",d:dst}],\"mkdir\")","    if (parent=AE.dir)","        AE_Scan()","    return AE_Say(\"Carpeta creada: \" dst)"]}]},{"name":"manifest.json","before":"347e2ffebfe7e7b0d9b6d58640371f31b1f5b797d3f4d33482bb727894116635","after":"c1248673d3b5fa1e0b8d0a706b4bb5e5548ad870f83d9afcaccdcb4f7a720acf","bom":false,"crlf":false,"edits":[{"start":3,"delete":1,"insert":["  \"version\": \"1.6.29\","]},{"start":56,"delete":1,"insert":["  \"version_name\": \"1.6.29\","]}]}]
'@ | ConvertFrom-Json
function Sha([byte[]]$bytes){$h=[Security.Cryptography.SHA256]::Create();try{([BitConverter]::ToString($h.ComputeHash($bytes))).Replace('-','').ToLowerInvariant()}finally{$h.Dispose()}}
function Plain([string]$p){$i=Get-Item -LiteralPath $p -Force;while($i){if($i.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Ruta enlazada no admitida'};if($i -is [IO.FileInfo]){$i=$i.Directory}else{$i=$i.Parent}}}
$root=[IO.Path]::GetFullPath($ArchieRoot)
Plain $root
$pending=@()
foreach($r in $records){
 $f=Join-Path $root $r.name
 Plain $f
 $raw=[IO.File]::ReadAllBytes($f)
 $hash=Sha $raw
 if($hash -ceq $r.after){continue}
 if($hash -cne $r.before){throw ('Base distinta de Archie 1.6.27: '+$r.name)}
 $offset=if($r.bom){3}else{0}
 $s=[Text.Encoding]::UTF8.GetString($raw,$offset,$raw.Length-$offset).Replace("`r`n","`n")
 $lines=New-Object 'Collections.Generic.List[string]'
 $lines.AddRange([string[]]$s.Split([char]10))
 $edits=@($r.edits|Sort-Object -Property start -Descending)
 foreach($e in $edits){
  if($e.delete){$lines.RemoveRange([int]$e.start,[int]$e.delete)}
  if(@($e.insert).Count){$lines.InsertRange([int]$e.start,[string[]]@($e.insert))}
 }
 $nl=if($r.crlf){"`r`n"}else{"`n"}
 $enc=New-Object Text.UTF8Encoding ([bool]$r.bom)
 $bytes=[byte[]]($enc.GetPreamble()+$enc.GetBytes([string]::Join($nl,$lines.ToArray())))
 if((Sha $bytes) -cne $r.after){throw ('Delta no coincide: '+$r.name)}
 $pending+=@{path=$f;bytes=$bytes;before=$r.before;after=$r.after;name=$r.name}
}
if(!$pending.Count){Write-Output 'Archie 1.6.29 ya presente; 5 archivos cotejados.';exit 0}
if(!$Apply){Write-Output ('Previsión: '+$pending.Count+' archivo(s) verificado(s). Sin cambios. Use -Apply de forma explícita.');exit 0}
# Require close Archie only; other AutoHotkey scripts remain unaffected.
foreach($proc in @(Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'")){
 if($proc.CommandLine -and $proc.CommandLine.IndexOf((Join-Path $root 'Archie AutoHotkey.ahk'),[StringComparison]::OrdinalIgnoreCase) -ge 0){throw 'Cierra esta instancia de Archie antes de actualizar.'}
}
$stamp=[Guid]::NewGuid().ToString('N')
$done=@()
try{
 foreach($p in $pending){
  $p.tmp=$p.path+'.'+$stamp+'.tmp'
  $p.back=$p.path+'.'+$stamp+'.backup'
  [IO.File]::WriteAllBytes($p.tmp,$p.bytes)
  if((Sha ([IO.File]::ReadAllBytes($p.tmp))) -cne $p.after){throw 'Escritura temporal no coincide'}
 }
 foreach($p in $pending){
  Plain $p.path
  if((Sha ([IO.File]::ReadAllBytes($p.path))) -cne $p.before){throw 'El archivo cambió durante la actualización'}
  [IO.File]::Replace($p.tmp,$p.path,$p.back)
  $done+=@($p)
  if((Sha ([IO.File]::ReadAllBytes($p.path))) -cne $p.after){throw 'La sustitución no coincide'}
 }
 Write-Output ('Archie 1.6.29 · '+$pending.Count+' archivo(s) actualizados; respaldos .backup conservados. Cerebro2 y Data intactos.')
}catch{
 foreach($p in @($done|Sort-Object -Property name -Descending)){
  if([IO.File]::Exists($p.back) -and (Sha ([IO.File]::ReadAllBytes($p.path))) -ceq $p.after){
   [IO.File]::Replace($p.back,$p.path,$null)
  }
 }
 throw
}finally{
 foreach($p in $pending){if($p.tmp -and [IO.File]::Exists($p.tmp)){[IO.File]::Delete($p.tmp)}}
}
