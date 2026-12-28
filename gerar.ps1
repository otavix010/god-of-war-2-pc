<#
.SYNOPSIS
  Gera e compila o port a partir da SUA cópia do jogo (imagem .iso do DVD de PS2).
  As ferramentas vêm no motor (bin\otx_ferramentas.exe): extração da ISO, mapa HLE, CSV, tabela de funções, VU1
  e o lançador do clang-cl no build. Não precisa de Python nem de Git. Como a extração usa o exe do motor, o motor
  (etapa 3) é baixado antes da extração (etapa 2); a ISO é escolhida antes dos dois.

.DESCRIPTION
  Faz tudo em ordem, e cada etapa pula se já foi feita (use -Refazer para refazer tudo,
  ou -RefazerDe N para refazer da etapa N em diante):
    1. confere as ferramentas (Visual Studio Build Tools com C++ e CMake);
    2. confere a sua ISO e extrai os arquivos do disco para trabalho\disc;
    3. baixa o motor do port (pacote pronto do motor PS2 Otavix, conferido pelo SHA-256);
    4. traduz o código do jogo (MIPS R5900 -> C++);
    5. traduz os microprogramas de geometria (VU1) do executável do seu disco para C++;
    6. compila o jogo (só o código traduzido: o motor já vem compilado);
    7. deixa o jogar.cmd pronto.
  Os logs de cada etapa ficam em out\gerar\. Nada do jogo vem neste repositório: só o
  mapa de funções (endereços), as configurações da tradução e a "receita" do VU1 (onde os
  microprogramas ficam no executável: offsets e tamanhos, nunca os bytes).

.PARAMETER Iso
  A imagem .iso do DVD (a versão indicada no README). Sem ela, abre uma janela
  para escolher o arquivo.
.PARAMETER Jobs
  Compilações em paralelo (padrão: pela memória livre, ~3 GB por compilação).
.PARAMETER RefazerDe
  Refaz da etapa N em diante. Depois de atualizar o port, -RefazerDe 3 baixa o motor novo,
  retraduz e recompila sem extrair o disco de novo.
.PARAMETER Pacote
  (testes) o .zip do motor já baixado: a etapa 3 usa ele em vez de baixar. O SHA-256 é
  conferido do mesmo jeito (ou pelo <zip>.sha256 ao lado, para um motor ainda não publicado).
.EXAMPLE
  gerar.cmd     (clique duas vezes: pede a ISO numa janela)
.EXAMPLE
  .\gerar.ps1 -Iso "D:\ISOs\meu jogo.iso"
#>
param(
    [string]$Iso = '',
    [int]$Jobs = 0,
    [int]$RefazerDe = 0,
    [switch]$Refazer,
    [string]$Pacote = ''
)
$ErrorActionPreference = 'Stop'
$R = $PSScriptRoot
if ($R -match ' ') { throw "Coloque o projeto numa pasta sem espaços (agora: $R)" }
$JOGO = Get-Content -Raw -Encoding UTF8 (Join-Path $R 'jogo\jogo.json') | ConvertFrom-Json

# motor do port: pacote fechado (tradutor, bibliotecas do runtime, cabeçalhos e o build do jogo), um por versão
$MOTOR_VERSAO = '0.1.47'
$MOTOR_NOME = "otx-motor-ps2-$MOTOR_VERSAO"
$MOTOR_URL = "https://github.com/otavix010/otx-motor-ps2/releases/download/v$MOTOR_VERSAO/$MOTOR_NOME.zip"
# cópia no servidor do launcher (o mesmo arquivo; vem primeiro, o GitHub fica de reserva)
$MOTOR_ESPELHO = "https://otavix-launcher.otavix-launcher-servidor.workers.dev/v1/arquivos/motor/ps2/$MOTOR_NOME.zip"
$MOTOR_SHA256 = '4628c4cf62248fb78758da90438d083c727223db64bd56c333bda858a1076ebd'

$T = Join-Path $R 'trabalho'
$OUT = Join-Path $R 'out\gerar'
$PAC = Join-Path $R "motor\$MOTOR_NOME"   # o pacote aberto
$C = Join-Path $R 'codigo'                # o código do jogo (traduzido aqui) + o build
New-Item -ItemType Directory -Force $OUT, $T | Out-Null
function Tira-Marcas([int]$de) {
    Get-ChildItem $OUT -Filter '*.ok' | Where-Object { $_.Name -match '^\d+_' -and [int]($_.Name.Split('_')[0]) -ge $de } | Remove-Item -Force
}
if ($RefazerDe -gt 0) { Tira-Marcas $RefazerDe }
# report 1671: -Refazer também tira as marcas antes: uma geração recusada no meio não pode deixar a antiga como pronta
if ($Refazer) { Tira-Marcas 1 }
# 02/12 (report 1565): port que aceita mais de uma edição do disco. jogo.json "edicoes": { "<executável>": "<pasta em jogo\>" };
# a edição é a do executável que a ISO tem (etapa 2_disco, gravada em trabalho\edicao.txt). Os arquivos da pasta da edição
# (jogo.json dela, lista de funções, receita do VU1...) substituem os de jogo\ numa cópia em trabalho\jogo_edicao, que as
# etapas seguintes usam no lugar de jogo\. Sem "edicoes" (ou com a edição de jogo\), nada muda: $JD é o próprio jogo\.
$JOGO_BASE = $JOGO
$JD = Join-Path $R 'jogo'
function Edicoes { if ($JOGO_BASE.edicoes) { @($JOGO_BASE.edicoes.PSObject.Properties | ForEach-Object { $_.Name }) } else { @() } }
function Jogo-Da-Edicao([string]$ed) {
    if (-not $ed) { return $JOGO_BASE }
    Get-Content -Raw -Encoding UTF8 (Join-Path $R ('jogo\' + $JOGO_BASE.edicoes.$ed + '\jogo.json')) | ConvertFrom-Json
}
function Usar-Edicao([string]$ed) {
    if ($ed -and (Edicoes) -notcontains $ed) { $ed = '' }
    $script:EDICAO = $ed
    $script:JOGO = Jogo-Da-Edicao $ed
    $script:JD = Join-Path $R 'jogo'
    if ($ed) {
        $d = Join-Path $T 'jogo_edicao'
        if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Recurse -Force }
        New-Item -ItemType Directory -Force $d | Out-Null
        Get-ChildItem -LiteralPath (Join-Path $R 'jogo') -File | Copy-Item -Destination $d -Force
        Get-ChildItem -LiteralPath (Join-Path $R ('jogo\' + $JOGO_BASE.edicoes.$ed)) -File | Copy-Item -Destination $d -Force
        $script:JD = $d
    }
    $script:ELF = Join-Path $T ('disc\' + $script:JOGO.elf)
}
$EDICAO_TXT = Join-Path $T 'edicao.txt'
$edGravada = ''
if (Test-Path -LiteralPath $EDICAO_TXT) { $edGravada = (Get-Content -LiteralPath $EDICAO_TXT -TotalCount 1 -Encoding UTF8) -as [string]; if (-not $edGravada) { $edGravada = '' } }
Usar-Edicao $edGravada.Trim()

function Msg($t) { Write-Host "[gerar] $t" -ForegroundColor Cyan }
# roda um programa externo sem que o stderr dele vire exceção (Windows PowerShell 5.1 com
# ErrorActionPreference = Stop); quem chama confere o $LASTEXITCODE
function SemExcecao([scriptblock]$bloco) {
    $eap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & $bloco } finally { $ErrorActionPreference = $eap }
}
# escreve no log da etapa (-Novo: do zero), compartilhando o arquivo com quem estiver lendo
# (o launcher acompanha o progresso por ele)
function Anotar([string]$arq, [string]$texto, [switch]$Novo) {
    $b = [Text.Encoding]::UTF8.GetBytes("$texto`r`n")
    for ($i = 0; ; $i++) {
        try {
            $fs = New-Object IO.FileStream($arq, $(if ($Novo) { 'Create' } else { 'Append' }), 'Write', 'ReadWrite')
            try { $fs.Write($b, 0, $b.Length) } finally { $fs.Dispose() }
            return
        } catch [IO.IOException] {
            if ($i -ge 50) { throw }
            Start-Sleep -Milliseconds 100
        }
    }
}
# roda um comando pelo cmd (stdout e stderr no log da etapa); falha = exceção com o fim do log
function Exec([string]$log, [string]$linha) {
    Anotar $log "`r`n> $linha"
    cmd /d /c "$linha >> `"$log`" 2>&1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host (Get-Content $log -Tail 25 | Out-String) -ForegroundColor DarkGray
        throw "falhou (código $LASTEXITCODE): $linha`r`nlog completo: $log"
    }
}
# compilação longa (report 1588): o ninja só escreve uma linha quando um arquivo termina, e os pedaços grandes do
# código traduzido levam de 5 a 30 min cada. A saída vai para um arquivo à parte e é copiada para o log da etapa;
# a cada minuto sem linha nova entra "ainda compilando" com o tempo e os passos prontos (é a linha que o launcher mostra)
function Copiar-Saida([string]$de, [string]$log, [long]$pos, [switch]$Tudo) {
    if (-not (Test-Path -LiteralPath $de)) { return $pos }
    try {
        $fs = New-Object IO.FileStream($de, 'Open', 'Read', 'ReadWrite')
        try {
            if ($fs.Length -le $pos) { return $pos }
            $null = $fs.Seek($pos, 'Begin'); $buf = New-Object byte[] ([int]($fs.Length - $pos))
            $n = $fs.Read($buf, 0, $buf.Length)
        } finally { $fs.Dispose() }
    } catch { return $pos }
    if (-not $Tudo) { $n = [Array]::LastIndexOf($buf, [byte]10, $n - 1) + 1 }
    if ($n -le 0) { return $pos }
    $txt = [Text.Encoding]::Default.GetString($buf, 0, $n)
    $m = [regex]::Matches($txt, '\[(\d+)/(\d+)\]')
    if ($m.Count) { $script:PassoNinja = $m[$m.Count - 1].Value }
    for ($i = 0; ; $i++) {
        try {
            $fl = New-Object IO.FileStream($log, 'Append', 'Write', 'ReadWrite')
            try { $fl.Write($buf, 0, $n) } finally { $fl.Dispose() }
            break
        } catch [IO.IOException] { if ($i -ge 50) { throw }; Start-Sleep -Milliseconds 100 }
    }
    return $pos + $n
}
# reports 1588/1656: "ainda compilando" sem passo novo por muito tempo não diz se o compilador está trabalhando, parado
# ou sem memória. Soma CPU (100% = um núcleo, desde o último aviso) e memória dos compiladores que descendem do
# comando, mais a RAM livre do PC. Sem WMI (Wine/Proton) ou com qualquer erro, devolve '' e o aviso sai como antes.
function Info-Compilador([int]$raiz) {
    try {
        $todos = @(Get-CimInstance Win32_Process -Property ProcessId, ParentProcessId, Name, KernelModeTime, UserModeTime, WorkingSetSize -ErrorAction Stop)
        $filhos = @{}
        foreach ($q in $todos) {
            $k = [int]$q.ParentProcessId
            if (-not $filhos.ContainsKey($k)) { $filhos[$k] = New-Object Collections.ArrayList }
            [void]$filhos[$k].Add($q)
        }
        $agora = Get-Date
        $seg = if ($script:CompT) { ($agora - $script:CompT).TotalSeconds } else { 0 }
        $antes = if ($script:CompCpu) { $script:CompCpu } else { @{} }
        $novo = @{}; $delta = [double]0; $mem = [double]0; $n = 0
        $fila = New-Object Collections.Queue; $fila.Enqueue($raiz); $vistos = @{}
        while ($fila.Count) {
            $id = [int]$fila.Dequeue()
            if ($vistos.ContainsKey($id)) { continue }
            $vistos[$id] = $true
            if (-not $filhos.ContainsKey($id)) { continue }
            foreach ($q in $filhos[$id]) {
                $fila.Enqueue([int]$q.ProcessId)
                if ($q.Name -notin 'cl.exe', 'link.exe', 'clang-cl.exe', 'clang.exe', 'lld-link.exe') { continue }
                $n++
                $c = ([double]$q.KernelModeTime + [double]$q.UserModeTime) / 1e7
                $novo[[int]$q.ProcessId] = $c
                $delta += if ($antes.ContainsKey([int]$q.ProcessId)) { $c - $antes[[int]$q.ProcessId] } else { $c }
                $mem += [double]$q.WorkingSetSize
            }
        }
        $script:CompCpu = $novo; $script:CompT = $agora
        $txt = if (-not $n) { '; compilador: nenhum rodando' }
               elseif ($seg -gt 0) { '; compilador: CPU {0:N0}%, {1:N1} GB' -f [math]::Max(0, 100 * $delta / $seg), ($mem / 1GB) }
               else { '; compilador: {0:N1} GB' -f ($mem / 1GB) }
        try { $txt += '; RAM livre {0:N1} GB' -f ((Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).FreePhysicalMemory / 1MB) } catch {}
        return $txt
    } catch { return '' }
}
function ExecPulso([string]$log, [string]$linha) {
    Anotar $log "`r`n> $linha"
    $saida = "$log.saida"
    Remove-Item -LiteralPath $saida -Force -ErrorAction SilentlyContinue
    $si = New-Object Diagnostics.ProcessStartInfo
    $si.FileName = $env:ComSpec
    $si.Arguments = "/d /c $linha > `"$saida`" 2>&1"
    $si.UseShellExecute = $false; $si.CreateNoWindow = $true
    $p = [Diagnostics.Process]::Start($si)
    $t0 = Get-Date; $ultima = $t0; $aviso = $t0; $pos = [long]0; $script:PassoNinja = ''
    $script:CompCpu = @{}; $script:CompT = $null; $null = Info-Compilador $p.Id
    while (-not $p.WaitForExit(5000)) {
        $novo = Copiar-Saida $saida $log $pos
        if ($novo -gt $pos) { $pos = $novo; $ultima = Get-Date; continue }
        if (((Get-Date) - $ultima).TotalSeconds -ge 60) {
            $min = [int][math]::Floor(((Get-Date) - $t0).TotalMinutes)
            $pr = if ($script:PassoNinja) { "; $($script:PassoNinja) prontos" } else { '' }
            $pr += Info-Compilador $p.Id
            Anotar $log "ainda compilando ($min min$pr) / still compiling / todavía compilando"
            if (((Get-Date) - $aviso).TotalMinutes -ge 5) { Msg "ainda compilando ($min min$pr)"; $aviso = Get-Date }
            $ultima = Get-Date
        }
    }
    $p.WaitForExit()
    $null = Copiar-Saida $saida $log $pos -Tudo
    Remove-Item -LiteralPath $saida -Force -ErrorAction SilentlyContinue
    if ($p.ExitCode -ne 0) {
        Write-Host (Get-Content $log -Tail 25 | Out-String) -ForegroundColor DarkGray
        throw "falhou (código $($p.ExitCode)): $linha`r`nlog completo: $log"
    }
}
function Etapa([string]$nome, [scriptblock]$corpo) {
    $marca = Join-Path $OUT "$nome.ok"
    if ((Test-Path $marca) -and -not $Refazer) { Msg "${nome}: já feita (pulando)"; return }
    $script:LOG = Join-Path $OUT "$nome.log"
    Anotar $script:LOG "== $nome $(Get-Date)" -Novo
    Msg "$nome ..."
    $t0 = Get-Date
    & $corpo
    Set-Content -Path $marca -Value (Get-Date) -Encoding UTF8
    Msg ("{0}: ok ({1:N0} s)" -f $nome, ((Get-Date) - $t0).TotalSeconds)
}
# ícone do jogo a partir da capa (a mesma imagem do perfil do launcher): baixa, encaixa num quadrado transparente e grava
# um .ico com 256 px (PNG) e 64/48/32/16 px (DIB de 32 bits). Só na máquina de quem gera; nada vai para o repositório.
function IconeDaCapa([string]$url, [string]$saida) {
    Add-Type -AssemblyName System.Drawing
    $tmp = "$saida.png"
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing -TimeoutSec 25
    $src = [System.Drawing.Image]::FromFile($tmp)
    try {
        $partes = @()
        foreach ($n in 256, 64, 48, 32, 16) {
            $bmp = New-Object System.Drawing.Bitmap $n, $n, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.Clear([System.Drawing.Color]::Transparent)
            $e = [math]::Min($n / $src.Width, $n / $src.Height)
            $w = [int]($src.Width * $e); $h = [int]($src.Height * $e)
            $g.DrawImage($src, [int](($n - $w) / 2), [int](($n - $h) / 2), $w, $h)
            $g.Dispose()
            $ms = New-Object IO.MemoryStream
            if ($n -eq 256) { $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png) }
            else {
                $bw = New-Object IO.BinaryWriter $ms
                $bw.Write([int]40); $bw.Write([int]$n); $bw.Write([int]($n * 2)); $bw.Write([int16]1); $bw.Write([int16]32)
                $bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]0)
                for ($y = $n - 1; $y -ge 0; $y--) { for ($x = 0; $x -lt $n; $x++) { $bw.Write([int]$bmp.GetPixel($x, $y).ToArgb()) } }
                $linha = [int]([math]::Ceiling($n / 32.0) * 4)
                $bw.Write((New-Object byte[] ($linha * $n)))
                $bw.Flush()
            }
            $partes += , @($n, $ms.ToArray()); $bmp.Dispose()
        }
        $fs = [IO.File]::Create($saida); $o = New-Object IO.BinaryWriter $fs
        $o.Write([int16]0); $o.Write([int16]1); $o.Write([int16]$partes.Count)
        $pos = 6 + 16 * $partes.Count
        foreach ($p in $partes) {
            $n = $p[0]; $d = $p[1]
            $o.Write([byte]($n % 256)); $o.Write([byte]($n % 256)); $o.Write([byte]0); $o.Write([byte]0); $o.Write([int16]1); $o.Write([int16]32)
            $o.Write([int]$d.Length); $o.Write([int]$pos); $pos += $d.Length
        }
        foreach ($p in $partes) { $o.Write($p[1]) }
        $o.Flush(); $fs.Close()
    } finally { $src.Dispose(); Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
}

function Sha1([string]$arq) {
    $r = Get-FileHash -Algorithm SHA1 -LiteralPath $arq -ErrorAction SilentlyContinue
    if (-not $r) { throw "não consegui ler `"$arq`" (aberto em outro programa, ainda baixando ou só na nuvem, sem cópia local?)" }
    $r.Hash.ToLower()
}
function Sha256([string]$arq) { (Get-FileHash -Algorithm SHA256 -LiteralPath $arq).Hash.ToLower() }

# geração antiga (até a 0.4.x: PS2Recomp clonado e compilado aqui) ou motor de outra versão: refaz da etapa 3
# (o disco já extraído continua valendo)
if (-not (Test-Path -LiteralPath (Join-Path $PAC 'VERSAO.txt'))) {
    if (Get-ChildItem $OUT -Filter '*.ok' | Where-Object { $_.Name -match '^[3-7]_' }) {
        Msg "motor novo ($MOTOR_NOME): refazendo da etapa 3 (o disco extraído continua valendo)"
    }
    Tira-Marcas 3
    Remove-Item (Join-Path $OUT '3_ps2recomp.log') -ErrorAction SilentlyContinue
}

# ---------------------------------------------------------------------------- ferramentas
function Achar-VS {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path $vswhere)) { return $null }
    $p = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 Microsoft.VisualStudio.Component.VC.CMake.Project -property installationPath
    if ($p) { return ($p | Select-Object -First 1) }
    return $null
}
Etapa '1_ferramentas' {
    $falta = @()
    $vs = Achar-VS
    if (-not $vs) {
        $falta += 'Visual Studio 2022 Build Tools com C++ e "C++ CMake tools":' +
                  "`r`n    winget install Microsoft.VisualStudio.2022.BuildTools --override `"--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.CMake.Project --add Microsoft.VisualStudio.Component.VC.Llvm.Clang --includeRecommended`""
    }
    if ($falta) { throw ("Falta instalar (instale e gere de novo) / Missing, install it and generate again / Falta instalar (instálalo y genera de nuevo):`r`n  - " + ($falta -join "`r`n  - ")) }
    Anotar $LOG "Visual Studio em $vs"
    # opcional: com o clang-cl do Visual Studio a geometria (VU1) compila com ele e roda um pouco mais rápido
    if (Test-Path (Join-Path $vs 'VC\Tools\Llvm\x64\bin\clang-cl.exe')) { Anotar $LOG 'clang-cl: sim' }
    else { Msg 'sem o "C++ Clang tools" do Visual Studio: a geometria compila com o MSVC (funciona igual, um pouco mais lenta)' }
}
$VS = Achar-VS
if (-not $VS) { throw 'Visual Studio Build Tools com C++ e CMake não encontrado (rode de novo a etapa 1: -RefazerDe 1)' }
# entradas do PATH entre aspas (ex.: "C:\Program Files (x86)\...") quebram o vcvars64.bat
# com "\Microsoft foi inesperado neste momento" (report 967): tira as aspas
$env:PATH = ($env:PATH -split ';' | ForEach-Object { $_.Trim().Trim('"') } | Where-Object { $_ }) -join ';'
# o vcvars64.bat procura o vswhere.exe no PATH
$env:PATH = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer;" + $env:PATH
$VCVARS = Join-Path $VS 'VC\Auxiliary\Build\vcvars64.bat'
# temporários do compilador na pasta do projeto (o C++ traduzido gera arquivos grandes)
$TMPC = Join-Path $R 'out\tmp'
New-Item -ItemType Directory -Force $TMPC | Out-Null
function ComVS([string]$linha) { "call `"$VCVARS`" >nul && set `"TEMP=$TMPC`" && set `"TMP=$TMPC`" && $linha" }
# sem o Windows SDK o CMake falha em "Detecting C compiler ABI" (RC Pass 1 failed, CMAKE_MT-NOTFOUND): avisa antes
# (um "where" por programa: com os dois juntos ele devolve 0 mesmo faltando um)
SemExcecao { cmd /d /c (ComVS 'where rc.exe && where mt.exe') *> $null }
if ($LASTEXITCODE -ne 0) {
    throw ('falta o Windows SDK (rc.exe/mt.exe) no Visual Studio Build Tools. Abra o Visual Studio Installer > Modificar > marque "SDK do Windows 11" (ou 10) e gere de novo.' + "`r`n" +
           '  The Windows SDK (rc.exe/mt.exe) is missing from Visual Studio Build Tools. Open the Visual Studio Installer > Modify > tick "Windows 11 SDK" (or 10) and generate again.' + "`r`n" +
           '  Falta el Windows SDK (rc.exe/mt.exe) en Visual Studio Build Tools. Abre el Visual Studio Installer > Modificar > marca "SDK de Windows 11" (o 10) y genera de nuevo.')
}
# report 1691: o instalador diz que o componente do CMake existe, mas os arquivos dele sumiram (instalação danificada,
# antivírus) e o vcvars64.bat não reclama: a etapa 6 parava com "'cmake' não é reconhecido". Confere se o cmake e o ninja
# abrem de verdade; se não abrirem pelo PATH, usa os da pasta do Visual Studio; se nem assim, para com o que fazer
function Faltam-CMake {
    foreach ($x in 'cmake', 'ninja') {
        $achado = SemExcecao { cmd /d /c (ComVS "(where $x.exe || where $x.bat || where $x.cmd)") 2>$null }
        if ($LASTEXITCODE -ne 0) { $x; continue }
        # só acusa com certeza (o Windows diz que o arquivo não é um programa válido, ou ele abre e devolve erro). Na dúvida
        # segue para a etapa 6: caminho com letras que se perdem na leitura do cmd (C:\Usuários\João), acesso negado, demora
        $exe = "$($achado | Select-Object -First 1)".Trim()
        $existe = $false
        try { $existe = $exe -like '*.exe' -and (Test-Path -LiteralPath $exe -PathType Leaf -ErrorAction Stop) } catch { }
        if (-not $existe) { continue }
        # direto, sem o cmd: com o .exe corrompido o cmd abre uma janela de erro do Windows e fica esperando por ela
        try {
            $i = New-Object Diagnostics.ProcessStartInfo $exe, '--version'
            $i.UseShellExecute = $false; $i.CreateNoWindow = $true; $i.RedirectStandardOutput = $true; $i.RedirectStandardError = $true
            $pr = [Diagnostics.Process]::Start($i)
            if (-not $pr.WaitForExit(60000)) { try { $pr.Kill() } catch { }; continue }
            if ($pr.ExitCode -ne 0) { $x }
        } catch {
            $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }
            # 193: não é um aplicativo Win32 válido; 216: feito para outro tipo de processador
            if ($e -is [ComponentModel.Win32Exception] -and $e.NativeErrorCode -in 193, 216) { $x }
        }
    }
}
function Conferir-CMake {
    $falta = @(Faltam-CMake)
    if (-not $falta.Count) { return }
    $base = Join-Path $VS 'Common7\IDE\CommonExtensions\Microsoft\CMake'
    $dirs = @{ cmake = (Join-Path $base 'CMake\bin'); ninja = (Join-Path $base 'Ninja') }
    $antes = $env:PATH
    foreach ($x in $falta) { if (Test-Path -LiteralPath (Join-Path $dirs[$x] "$x.exe")) { $env:PATH = $dirs[$x] + ';' + $env:PATH } }
    if ($env:PATH -ne $antes) {
        $era = $falta
        $falta = @(Faltam-CMake)
        if (-not $falta.Count) { Msg "$($era -join ' e ') fora do PATH do Visual Studio: usando direto da pasta dele"; return }
    }
    # a etapa 1 deixa de constar como feita: a próxima geração confere tudo de novo
    Remove-Item -LiteralPath (Join-Path $OUT '1_ferramentas.ok') -Force -ErrorAction SilentlyContinue
    $n = $falta -join ', '
    throw ("o Visual Studio Build Tools está danificado ou incompleto: não abre $n (pasta: $base).`r`n" +
           "  Abra o Visual Studio Installer. No Build Tools 2022, clique em Mais > Reparar, reinicie o PC e gere de novo.`r`n" +
           "  Se continuar: Modificar > Componentes individuais > marque `"Ferramentas do CMake do C++ para Windows`" (C++ CMake tools for Windows). Se já estiver marcado, desmarque, aplique, marque de novo e aplique.`r`n" +
           "  Visual Studio Build Tools is damaged or incomplete: $n does not run. Open the Visual Studio Installer. Under Build Tools 2022, click More > Repair, restart the PC and generate again.`r`n" +
           "  If it still fails: Modify > Individual components > tick `"C++ CMake tools for Windows`". If it is already ticked, untick it, apply, tick it again and apply.`r`n" +
           "  Visual Studio Build Tools está dañado o incompleto: no se abre $n. Abre el Visual Studio Installer. En Build Tools 2022, haz clic en Más > Reparar, reinicia el PC y genera de nuevo.`r`n" +
           "  Si continúa: Modificar > Componentes individuales > marca `"Herramientas de CMake de C++ para Windows`" (C++ CMake tools for Windows). Si ya está marcado, desmárcalo, aplica, márcalo de nuevo y aplica.")
}
Conferir-CMake

# ---------------------------------------------------------------------------- disco
function Escolher-Iso([string]$texto) {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $d = New-Object System.Windows.Forms.OpenFileDialog
        $d.Title = $texto
        $d.Filter = 'Imagem do disco (*.iso;*.bin;*.img)|*.iso;*.bin;*.img|Todos os arquivos (*.*)|*.*'
        if ($d.ShowDialog() -eq 'OK') { return $d.FileName }
        return ''
    } catch { return (Read-Host $texto) }
}
$ELF = Join-Path $T ('disc\' + $JOGO.elf)
# a extração (etapa 2) usa o otx_ferramentas.exe, que vem no motor: o motor (etapa 3) é baixado antes dela. A ISO é
# escolhida já aqui, antes do download (ninguém espera o motor baixar para ver a janela da ISO).
# report 1671: disco marcado como extraído, mas sem o executável do jogo (pasta apagada, antivírus): extrai de novo, e o
# port deixa de constar como pronto até terminar
if ((Test-Path -LiteralPath (Join-Path $OUT '2_disco.ok')) -and -not (Test-Path -LiteralPath $ELF)) {
    Msg "faltam os arquivos do disco ($($JOGO.elf)): extraindo de novo / disc files are missing: extracting again / faltan los archivos del disco: extrayendo de nuevo"
    foreach ($m in '2_disco.ok', '7_jogar.ok') { Remove-Item -LiteralPath (Join-Path $OUT $m) -Force -ErrorAction SilentlyContinue }
}
if (-not $Iso -and ($Refazer -or -not (Test-Path (Join-Path $OUT '2_disco.ok')))) {
    $Iso = Escolher-Iso "Escolha a ISO do $($JOGO.nome) ($($JOGO.versao))"
    if (-not $Iso) { throw 'sem a ISO do jogo' }
}

# ---------------------------------------------------------------------------- motor
# baixa um arquivo (curl.exe do Windows; senão Invoke-WebRequest), por um .part, com o tamanho baixado no log da
# etapa a cada 3 s (é a linha que o launcher mostra)
function Curl-Com-Progresso([string]$exe, [string]$url, [string]$part, [string]$extra) {
    $si = New-Object Diagnostics.ProcessStartInfo
    $si.FileName = $exe
    $si.Arguments = "-L --fail --retry 3 --silent --show-error $extra -o `"$part`" `"$url`""
    $si.UseShellExecute = $false; $si.CreateNoWindow = $true; $si.RedirectStandardError = $true
    $p = [Diagnostics.Process]::Start($si)
    $err = $p.StandardError.ReadToEndAsync()
    $nome = Split-Path -Leaf ($part -replace '\.part$', '')
    $ultimo = -1
    while (-not $p.WaitForExit(3000)) {
        $mb = 0; try { $mb = [int]((Get-Item -LiteralPath $part -ErrorAction Stop).Length / 1MB) } catch { }
        if ($mb -ne $ultimo) {
            $ultimo = $mb
            if ($script:LOG) { Anotar $script:LOG "baixando $nome... $mb MB" }
        }
    }
    $p.WaitForExit()
    $e = $err.Result
    if ($e -and $script:LOG) { Anotar $script:LOG $e.Trim() }
    return $p.ExitCode
}
function Baixar([string]$url, [string]$destino) {
    New-Item -ItemType Directory -Force (Split-Path $destino) | Out-Null
    $part = "$destino.part"
    Remove-Item $part -ErrorAction SilentlyContinue
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    $erroCurl = $null
    if ($curl) {
        # antivírus ou política do Windows podem barrar o curl.exe: aí vai pelo próprio PowerShell, abaixo
        try {
            $cod = Curl-Com-Progresso $curl.Source $url $part ''
            # curl 35 (CRYPT_E_NO_REVOCATION_CHECK): a rede ou o antivírus não deixa consultar a revogação do
            # certificado; de novo sem essa consulta (o certificado continua conferido)
            if ($cod -eq 35) { $cod = Curl-Com-Progresso $curl.Source $url $part '--ssl-no-revoke' }
            if ($cod -ne 0) { $erroCurl = "curl $cod" }
        } catch {
            $erroCurl = "o curl.exe não pôde rodar: $($_.Exception.Message)"
        }
    }
    if (-not $curl -or $erroCurl) {
        if ($erroCurl) { Msg "download pelo curl falhou ($erroCurl); tentando pelo PowerShell" }
        Remove-Item $part -ErrorAction SilentlyContinue
        $ProgressPreference = 'SilentlyContinue'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        try { Invoke-WebRequest -Uri $url -OutFile $part -UseBasicParsing }
        catch { throw "falhou o download de $url ($(if ($erroCurl) { "$erroCurl; " })PowerShell: $($_.Exception.Message))" }
    }
    Move-Item $part $destino -Force
}
Etapa '3_motor' {
    # o que a geração antiga deixou (PS2Recomp clonado e compilado, Git portátil): não serve mais e ocupa vários GB
    foreach ($velho in 'ps2recomp', 'dl\mingit') {
        $v = Join-Path $R $velho
        if (Test-Path -LiteralPath $v) {
            Msg "apagando $velho\ (da geração antiga, não é mais usado)"
            Remove-Item -LiteralPath $v -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    if ($Pacote) {
        if (-not (Test-Path -LiteralPath $Pacote -PathType Leaf)) { throw "o pacote do motor não existe: $Pacote" }
        $zip = (Resolve-Path -LiteralPath $Pacote).Path
        Msg "motor: usando $zip (sem baixar)"
        $h = Sha256 $zip
        if ($h -ne $MOTOR_SHA256) {
            $lado = "$zip.sha256"
            if ((Test-Path -LiteralPath $lado) -and (((Get-Content -LiteralPath $lado -TotalCount 1) -split '\s+')[0].ToLower() -eq $h)) {
                Msg "AVISO: esse pacote não é o $MOTOR_NOME publicado; conferido pelo .sha256 ao lado"
            } else { throw "o SHA-256 do pacote não confere ($h; esperado $MOTOR_SHA256)" }
        }
    } else {
        $zip = Join-Path $R "dl\$MOTOR_NOME.zip"
        $ok = $false
        foreach ($url in $MOTOR_ESPELHO, $MOTOR_URL) {
            Msg "baixando o motor ($MOTOR_NOME) de $url"
            try {
                Baixar $url $zip
                $h = Sha256 $zip
                if ($h -ne $MOTOR_SHA256) { throw "SHA-256 diferente ($h)" }
                $ok = $true; break
            } catch {
                Anotar $LOG "não veio de $url`: $($_.Exception.Message)"
                Msg "não veio de $url ($($_.Exception.Message))"
                Remove-Item $zip -ErrorAction SilentlyContinue
            }
        }
        if (-not $ok) { throw "não consegui baixar o motor ($MOTOR_NOME). Confira a internet e se o antivírus não está bloqueando o download, e gere de novo." }
    }
    Anotar $LOG "SHA-256 do motor: $h"
    # abre numa pasta à parte e só então põe no lugar (um pacote aberto pela metade nunca fica como bom)
    $base = Join-Path $R 'motor'
    $abre = Join-Path $base '_abrindo'
    if (Test-Path -LiteralPath $abre) { Remove-Item -LiteralPath $abre -Recurse -Force }
    New-Item -ItemType Directory -Force $abre | Out-Null
    try { Expand-Archive -LiteralPath $zip -DestinationPath $abre -Force }
    catch { throw "o motor baixou inteiro (conferido), mas não foi extraído: $($_.Exception.Message). Confira o espaço livre no disco e se o antivírus não está bloqueando a pasta do jogo, e gere de novo." }
    $dentro = Join-Path $abre $MOTOR_NOME
    foreach ($a in 'VERSAO.txt', 'bin\otx_tradutor.exe', 'bin\otx_ferramentas.exe', 'cmake\CMakeLists.txt', 'ferramentas\hle_fora.txt',
                   'include\ps2xRuntime\ps2_call_list.h', 'lib\avx2\ps2_runtime.lib', 'lib\sse4\ps2_runtime.lib') {
        if (-not (Test-Path -LiteralPath (Join-Path $dentro $a))) { throw "o pacote do motor está incompleto (falta $a)" }
    }
    # motores de versões anteriores saem
    Get-ChildItem $base -Directory | Where-Object { $_.Name -ne '_abrindo' } | Remove-Item -Recurse -Force
    Move-Item -LiteralPath $dentro $PAC
    Remove-Item -LiteralPath $abre -Recurse -Force -ErrorAction SilentlyContinue
    if (-not $Pacote) { Remove-Item $zip -ErrorAction SilentlyContinue }
    Anotar $LOG (Get-Content (Join-Path $PAC 'VERSAO.txt') -TotalCount 1 -Encoding UTF8)
}
if (-not (Test-Path -LiteralPath (Join-Path $PAC 'bin\otx_tradutor.exe'))) { throw "o motor não está em $PAC (rode -RefazerDe 3)" }
# ferramentas (as dos .py num executável só: extração da ISO, mapa HLE, CSV, tabela de funções, VU1, lançador do clang-cl)
$FERR = Join-Path $PAC 'bin\otx_ferramentas.exe'
if (-not (Test-Path -LiteralPath $FERR)) { throw "o motor em $PAC não tem bin\otx_ferramentas.exe (pacote anterior a ele): use o gerar.ps1 ou um motor mais novo (-RefazerDe 3)" }
# exe de um motor anterior à extração da ISO e ao lançador (sem os subcomandos extrai_iso e lanca)
$usoFerr = SemExcecao { & $FERR 2>&1 | Out-String }
if ($usoFerr -notmatch 'extrai_iso' -or $usoFerr -notmatch '\blanca\b') { throw "o bin\otx_ferramentas.exe do motor em $PAC é de uma versão antiga: gere de novo a partir do motor (-RefazerDe 3)" }

# 02/12 (report 1563): a pasta escolhida no lugar da ISO não tem a .iso (nem até 2 níveis abaixo): diz o que achou
# nela, em vez de um erro genérico. O launcher já resolve uma .iso até 2 níveis e um compactado sozinho; isto é o resto.
function Explica-Pasta([string]$pasta) {
    $s = $JOGO.serial
    $base = (Resolve-Path -LiteralPath $pasta).Path.TrimEnd('\')
    $tudo = @(Get-ChildItem -LiteralPath $base -Recurse -Depth 3 -File -Force -ErrorAction SilentlyContinue)
    $nomes = { param($l) (@($l | Select-Object -First 3 | ForEach-Object { $_.FullName.Substring($base.Length).TrimStart('\') }) -join ', ') }
    $de = { param($exts) @($tudo | Where-Object { $exts -contains $_.Extension.ToLowerInvariant() }) }
    $cab = "$base é uma pasta, não a ISO / is a folder, not the ISO / es una carpeta, no la ISO.`r`n"
    $img = @(& $de @('.iso', '.bin', '.img') | Where-Object { $_.Length -ge 100MB })
    if ($img.Count -ge 1) {
        $n = & $nomes $img
        return ($cab + "  Escolha o próprio arquivo da imagem do disco ($n), não a pasta. O port lê .iso e também BIN/IMG de 2048 ou 2352 bytes por setor ($s).`r`n" +
                       "  Choose the disc image file itself ($n), not the folder. The port reads .iso and also 2048- or 2352-byte-per-sector BIN/IMG ($s).`r`n" +
                       "  Elige el propio archivo de imagen del disco ($n), no la carpeta. El port lee .iso y también BIN/IMG de 2048 o 2352 bytes por sector ($s).")
    }
    $comp = & $de @('.7z', '.zip', '.rar', '.gz', '.xz', '.tar')
    if ($comp.Count -ge 1) {
        $n = & $nomes $comp
        return ($cab + "  A ISO está compactada ($n): extraia primeiro (7-Zip ou WinRAR) e escolha o arquivo .iso extraído ($s).`r`n" +
                       "  The ISO is compressed ($n): extract it first (7-Zip or WinRAR) and choose the extracted .iso file ($s).`r`n" +
                       "  La ISO está comprimida ($n): extráela primero (7-Zip o WinRAR) y elige el archivo .iso extraído ($s).")
    }
    $outro = & $de @('.chd', '.cso', '.zso', '.mdf', '.mds', '.nrg', '.cue', '.ecm')
    if ($outro.Count -ge 1) {
        $n = & $nomes $outro
        return ($cab + "  A imagem está num formato que o port não lê ($n): converta para .iso (CHD com o chdman, CSO/ZSO com o maxcso) ou crie a ISO de novo a partir do DVD ($s).`r`n" +
                       "  The image is in a format the port can't read ($n): convert it to .iso (CHD with chdman, CSO/ZSO with maxcso) or make the ISO again from the DVD ($s).`r`n" +
                       "  La imagen está en un formato que el port no lee ($n): conviértela a .iso (CHD con chdman, CSO/ZSO con maxcso) o crea la ISO de nuevo desde el DVD ($s).")
    }
    $cnf = @($tudo | Where-Object { $_.Name -eq 'SYSTEM.CNF' })
    if ($cnf.Count -ge 1) {
        return ($cab + "  A pasta tem os arquivos do disco extraídos (SYSTEM.CNF), não a imagem: o port precisa do arquivo .iso do DVD ($s).`r`n" +
                       "  The folder has the disc's extracted files (SYSTEM.CNF), not the image: the port needs the DVD's .iso file ($s).`r`n" +
                       "  La carpeta tiene los archivos del disco extraídos (SYSTEM.CNF), no la imagen: el port necesita el archivo .iso del DVD ($s).")
    }
    $peq = & $de @('.iso', '.bin', '.img')
    if ($peq.Count -ge 1) {
        $n = & $nomes $peq; $mb = [math]::Round(($peq | Measure-Object Length -Maximum).Maximum / 1MB, 1)
        return ($cab + "  A imagem da pasta tem só $mb MB ($n): está incompleta ou não é o jogo. Copie ou crie a ISO de novo ($s).`r`n" +
                       "  The image in the folder is only $mb MB ($n): it is incomplete or not the game. Copy or make the ISO again ($s).`r`n" +
                       "  La imagen de la carpeta tiene solo $mb MB ($n): está incompleta o no es el juego. Copia o crea la ISO de nuevo ($s).")
    }
    if ($tudo.Count -eq 0) {
        return ($cab + "  A pasta está vazia: escolha o arquivo .iso do jogo ($s).`r`n" +
                       "  The folder is empty: choose the game's .iso file ($s).`r`n" +
                       "  La carpeta está vacía: elige el archivo .iso del juego ($s).")
    }
    $n = & $nomes $tudo
    return ($cab + "  Não achei nenhuma imagem de disco nela (há $n...): escolha o arquivo .iso do jogo ($s).`r`n" +
                   "  No disc image found in it (it has $n...): choose the game's .iso file ($s).`r`n" +
                   "  No encontré ninguna imagen de disco en ella (tiene $n...): elige el archivo .iso del juego ($s).")
}

# ---------------------------------------------------------------------------- disco (extração)
Etapa '2_disco' {
    # 22/11 (reports 1434/1447): letra do drive de uma ISO montada ou de um DVD, ou pasta com a .iso dentro
    if (Test-Path -LiteralPath $Iso -PathType Container) {
        $pasta = (Resolve-Path -LiteralPath $Iso).Path
        $raiz = [IO.Path]::GetPathRoot($pasta)
        if ($raiz -match '^[A-Za-z]:' -and $pasta.TrimEnd('\') -eq $raiz.TrimEnd('\')) {
            # sem volume (drive de rede, subst) ou volume que não é imagem (DVD, disco): segue sem imagem
            $imagens = @()
            try { $imagens = @(Get-Volume -DriveLetter $raiz[0] -ErrorAction Stop | Get-DiskImage -ErrorAction Stop |
                               Where-Object { $_.ImagePath } | ForEach-Object { $_.ImagePath }) } catch { $imagens = @() }
            if ($imagens.Count -ge 1) {
                # não usa a imagem: o launcher abre o jogo com o caminho escolhido (PS2X_CD_IMAGE = {iso}) e o jogo receberia a letra do drive
                throw ("$raiz é a ISO montada no Windows, não o arquivo .iso.`r`n" +
                       "  Escolha o próprio arquivo: $($imagens[0])`r`n" +
                       "  Choose the file itself: $($imagens[0])`r`n" +
                       "  Elige el propio archivo: $($imagens[0])")
            } elseif (Test-Path -LiteralPath (Join-Path $raiz 'SYSTEM.CNF')) {
                throw ("$raiz é um disco de PS2, não o arquivo .iso.`r`n" +
                       "  O jogo está num DVD no leitor: crie antes a ISO do DVD (ImgBurn ou outro programa de cópia: `"criar arquivo de imagem a partir do disco`") e escolha o arquivo .iso ($($JOGO.serial)).`r`n" +
                       "  The game is a DVD in the drive: first make an ISO of the DVD (ImgBurn or another copy program: `"create image file from disc`") and choose the .iso file ($($JOGO.serial)).`r`n" +
                       "  El juego está en un DVD en la unidad: primero crea la ISO del DVD (ImgBurn u otro programa de copia: `"crear archivo de imagen desde el disco`") y elige el archivo .iso ($($JOGO.serial)).")
            }
        } else {
            # a mesma regra do launcher: uma .iso até 2 níveis abaixo da pasta
            $isos = @(Get-ChildItem -LiteralPath $pasta -Recurse -Depth 2 -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Extension -eq '.iso' })
            if ($isos.Count -eq 1) {
                Msg "$pasta é uma pasta; vou usar a ISO dela / is a folder; using its ISO: $($isos[0].Name)"
                $Iso = $isos[0].FullName
            } elseif ($isos.Count -gt 1) {
                $nomes = ($isos | ForEach-Object { $_.FullName.Substring($pasta.TrimEnd('\').Length).TrimStart('\') }) -join ', '
                throw ("$pasta é uma pasta com $($isos.Count) ISOs ($nomes).`r`n" +
                       "  Escolha o arquivo .iso do $($JOGO.nome) ($($JOGO.serial)), não a pasta.`r`n" +
                       "  Choose the $($JOGO.nome) .iso file ($($JOGO.serial)), not the folder.`r`n" +
                       "  Elige el archivo .iso de $($JOGO.nome) ($($JOGO.serial)), no la carpeta.")
            }
        }
    }
    if (Test-Path -LiteralPath $Iso -PathType Container) { throw (Explica-Pasta $Iso) }
    if (-not (Test-Path -LiteralPath $Iso -PathType Leaf)) { throw "a ISO não existe: $Iso (escolha o arquivo .iso de novo)" }
    $Iso = (Resolve-Path -LiteralPath $Iso).Path
    $tam = (Get-Item -LiteralPath $Iso).Length
    if ($tam -lt 100MB) { throw "a ISO tem só $([math]::Round($tam / 1MB, 1)) MB: arquivo incompleto ou não é a ISO do jogo (escolha o arquivo .iso de novo)" }
    Msg "conferindo a ISO ($([math]::Round($tam / 1GB, 2)) GB)"
    $h = Sha1 $Iso
    Anotar $LOG "SHA-1 da ISO: $h"
    $shaConhecidos = @($JOGO_BASE.iso_sha1); foreach ($e in Edicoes) { $shaConhecidos += @((Jogo-Da-Edicao $e).iso_sha1) }
    if ($shaConhecidos -notcontains $h) {
        Msg "AVISO: a ISO não é a cópia testada (SHA-1 $h). Vou conferir o executável do jogo."
    }
    Msg 'extraindo os arquivos do disco para trabalho\disc'
    # 21/11 (reports 1415/1416): ISO de outro jogo que tem port nosso → dizer qual página usar no launcher
    $IRMAOS = @{ 'SCUS97399' = 'God of War'; 'SCUS97481' = 'God of War II'; 'SLES52326' = 'Spawn: Armageddon';
                 'SLUS21168' = 'Castlevania: Curse of Darkness'; 'SLUS20733' = 'Castlevania: Lament of Innocence' }
    $edAntes = $EDICAO; $tentadas = @{ $EDICAO = 1 }
    while ($true) {
    try { Exec $LOG "`"$FERR`" extrai_iso `"$Iso`" `"$T\disc`" --elf `"$($JOGO.elf)`""; break }
    catch {
        $txtLog = Get-Content -LiteralPath $LOG -Raw -ErrorAction SilentlyContinue
        # report 1664: imagem de PS2 sem nenhum executável na raiz (ex.: o disco bônus do God of War II)
        if ($txtLog -match 'de PS2 na raiz\)') {
            throw ("esta ISO não tem o jogo (nenhum executável de PS2 nela). Pode ser o disco bônus: use a ISO do disco principal do $($JOGO.nome) ($($JOGO.serial)).`r`n" +
                   "  This ISO does not contain the game (no PS2 executable in it). It may be the bonus disc: use the main disc of $($JOGO.nome) ($($JOGO.serial)).`r`n" +
                   "  Esta ISO no contiene el juego (no tiene ningún ejecutable de PS2). Puede ser el disco extra: usa el disco principal de $($JOGO.nome) ($($JOGO.serial)).")
        }
        if ($txtLog -match 'a ISO tem ([^\r\n]+)') {
            # 02/12 (report 1565): a ISO tem o executável de outra edição que o port aceita: segue com ela
            $outra = $null
            foreach ($s in ($Matches[1] -split ',\s*')) {
                $n = ($s.Trim() -replace ';\d+$', '').ToUpperInvariant()
                foreach ($e in @('') + @(Edicoes)) {
                    if (-not $tentadas.ContainsKey($e) -and (Jogo-Da-Edicao $e).elf.ToUpperInvariant() -eq $n) { $outra = $e }
                }
            }
            if ($null -ne $outra) {
                $tentadas[$outra] = 1
                Usar-Edicao $outra
                Msg "a ISO é a edição $($JOGO.serial) ($($JOGO.versao)) / disc edition / edición del disco: $($JOGO.serial)"
                # outra edição: os arquivos dela podem ter o mesmo tamanho dos extraídos antes (o extrai_iso pularia)
                if ($outra -ne $edAntes -and (Test-Path -LiteralPath (Join-Path $T 'disc'))) { Remove-Item -LiteralPath (Join-Path $T 'disc') -Recurse -Force }
                continue
            }
            $meu = ($JOGO.serial -replace '[^A-Za-z0-9]', '').ToUpper()
            foreach ($s in ($Matches[1] -split ',\s*')) {
                $k = ($s -replace '[^A-Za-z0-9]', '').ToUpper()
                if ($k -ne $meu -and $IRMAOS.ContainsKey($k)) {
                    $outro = $IRMAOS[$k]
                    throw ("esta ISO é do $outro ($s), não do $($JOGO.nome).`r`n  Use a página do $outro no launcher (ou o port dele).`r`n" +
                           "  This image is $outro ($s), not $($JOGO.nome). Use the $outro page in the launcher.`r`n" +
                           "  Esta imagen es de $outro ($s), no de $($JOGO.nome). Usa la página de $outro en el launcher.")
                }
            }
        }
        throw
    }
    }
    if (-not (Test-Path -LiteralPath $ELF)) {
        # diz de que jogo a ISO é (o SYSTEM.CNF aponta o executável, cujo nome é o serial): ISO do jogo errado é o caso comum
        $cnf = Join-Path $T 'disc\SYSTEM.CNF'
        $qual = ''
        if ((Test-Path -LiteralPath $cnf) -and ((Get-Content -Raw -LiteralPath $cnf) -match 'BOOT2\s*=\s*cdrom0?:\\?([^;\r\n]+)')) {
            $serial = [IO.Path]::GetFileName($Matches[1].Trim()) -replace '_', '-' -replace '\.', ''
            $qual = " Essa ISO é de outro jogo ou versão (serial $serial)."
        }
        if (-not $qual -and -not (Select-String -LiteralPath $LOG -Pattern '^extra.do: ' -Quiet)) {
            # a extração não chegou ao fim e não disse por quê (ISO de outra versão o extrai_iso acusa antes, com a lista do que
            # ela tem): não é ISO errada. Report 1140: um script de inicialização do Prompt de Comando (AutoRun) que encerrava o cmd
            throw "a extração da ISO não chegou ao fim e o motivo não apareceu (não parece ser ISO errada). Confira o espaço livre no disco e se o antivírus não está bloqueando a pasta $T, e gere de novo. Se repetir, mande o log: $LOG"
        }
        throw "o executável $($JOGO.elf) não está nessa ISO.$qual Escolha a ISO do $($JOGO.nome), versão $($JOGO.versao)."
    }
    $he = Sha1 $ELF
    if ($JOGO.elf_sha1 -notcontains $he) {
        # o extrai_iso pula arquivo que já existe com o mesmo tamanho: um executável estragado de uma extração interrompida ficaria; extrai de novo
        Msg 'o executável extraído não confere: extraindo ele de novo'
        Remove-Item -LiteralPath $ELF -Force
        # 21/11 (reports 1415/1416): ISO de outro jogo que tem port nosso → dizer qual página usar no launcher
    $IRMAOS = @{ 'SCUS97399' = 'God of War'; 'SCUS97481' = 'God of War II'; 'SLES52326' = 'Spawn: Armageddon';
                 'SLUS21168' = 'Castlevania: Curse of Darkness'; 'SLUS20733' = 'Castlevania: Lament of Innocence' }
    try { Exec $LOG "`"$FERR`" extrai_iso `"$Iso`" `"$T\disc`" --elf `"$($JOGO.elf)`"" }
    catch {
        $txtLog = Get-Content -LiteralPath $LOG -Raw -ErrorAction SilentlyContinue
        if ($txtLog -match 'a ISO tem ([^\r\n]+)') {
            $meu = ($JOGO.serial -replace '[^A-Za-z0-9]', '').ToUpper()
            foreach ($s in ($Matches[1] -split ',\s*')) {
                $k = ($s -replace '[^A-Za-z0-9]', '').ToUpper()
                if ($k -ne $meu -and $IRMAOS.ContainsKey($k)) {
                    $outro = $IRMAOS[$k]
                    throw ("esta ISO é do $outro ($s), não do $($JOGO.nome).`r`n  Use a página do $outro no launcher (ou o port dele).`r`n" +
                           "  This image is $outro ($s), not $($JOGO.nome). Use the $outro page in the launcher.`r`n" +
                           "  Esta imagen es de $outro ($s), no de $($JOGO.nome). Usa la página de $outro en el launcher.")
                }
            }
        }
        throw
    }
        $he = Sha1 $ELF
    }
    if ($JOGO.elf_sha1 -notcontains $he) {
        # diz ao jogador por que não serve (pt/en/es): o serial do SYSTEM.CNF diferente do suportado = outra edição (região ou
        # versão); o mesmo serial com outro executável = executável modificado (patch, tradução, hack) ou outra tiragem do disco
        $serial = ''
        $cnf = Join-Path $T 'disc\SYSTEM.CNF'
        if ((Test-Path -LiteralPath $cnf) -and ((Get-Content -Raw -LiteralPath $cnf) -match 'BOOT2\s*=\s*cdrom0?:\\?([^;\r\n]+)')) {
            $serial = [IO.Path]::GetFileName($Matches[1].Trim()) -replace '_', '-' -replace '\.', ''
        }
        $suportado = ($JOGO.serial -replace '[^A-Za-z0-9]', '').ToUpper()
        $lido = ($serial -replace '[^A-Za-z0-9]', '').ToUpper()
        $txtSerial = if ($serial) { $serial } else { '?' }
        if ($lido -and $lido -ne $suportado) {
            $pt = "Edição diferente (outra região/versão): o disco é $txtSerial e o port suporta só $($JOGO.serial) ($($JOGO.versao))."
            $en = "Different edition (another region/version): the disc is $txtSerial and this port only supports $($JOGO.serial)."
            $es = "Edición diferente (otra región/versión): el disco es $txtSerial y este port solo admite $($JOGO.serial)."
            # 21/11 (reports 1415/1416): a imagem é de OUTRO jogo que tem port nosso → dizer qual página usar no launcher
            $irmaos = @{ 'SCUS97399' = 'God of War'; 'SCUS97481' = 'God of War II'; 'SLES52326' = 'Spawn: Armageddon';
                         'SLUS21168' = 'Castlevania: Curse of Darkness'; 'SLUS20733' = 'Castlevania: Lament of Innocence' }
            if ($irmaos.ContainsKey($lido)) {
                $outro = $irmaos[$lido]
                $pt = "Esta imagem é do $outro ($txtSerial), não do $($JOGO.nome). Use a página do $outro no launcher (ou o port dele)."
                $en = "This image is $outro ($txtSerial), not $($JOGO.nome). Use the $outro page in the launcher (or its port)."
                $es = "Esta imagen es de $outro ($txtSerial), no de $($JOGO.nome). Usa la página de $outro en el launcher (o su port)."
            }
        } else {
            $pt = "Executável modificado: o disco é $txtSerial, mas o executável não é o original da versão suportada ($($JOGO.versao)). Pode ser uma cópia com patch, tradução ou hack, ou outra tiragem do disco."
            $en = "Modified executable: the disc is $txtSerial, but its executable is not the original one of the supported version. It may be a patched, translated or hacked copy, or another print of the disc."
            $es = "Ejecutable modificado: el disco es $txtSerial, pero su ejecutable no es el original de la versión admitida. Puede ser una copia con parche, traducción o hack, u otra tirada del disco."
        }
        Anotar $LOG "serial do disco: $txtSerial (suportado: $($JOGO.serial)); SHA-1 do executável: $he"
        throw "o executável do jogo não é o da versão suportada.`r`n  $pt`r`n  $en`r`n  $es`r`n  (SHA-1 do executável: $he)"
    }
    # o jogo lê setores direto do disco: o jogar.cmd entrega a ISO ao runtime
    # UTF-8 sem BOM: o jogar.cmd lê com chcp 65001 (um BOM viraria parte do caminho)
    [IO.File]::WriteAllText((Join-Path $T 'iso.txt'), $Iso, (New-Object Text.UTF8Encoding $false))
    [IO.File]::WriteAllText($EDICAO_TXT, $EDICAO, (New-Object Text.UTF8Encoding $false))
    if ($EDICAO -ne $edGravada) { Tira-Marcas 4 }
}

# ---------------------------------------------------------------------------- tradução
# remendos.txt do jogo ("<endereço hex> <instrução hex>  # comentário"): instruções trocadas só no código traduzido,
# numa cópia do executável (o do disco fica como está)
function Remendar-Elf([string]$origem, [string]$destino, [string]$arqRem) {
    $b = [IO.File]::ReadAllBytes($origem)
    $phoff = [BitConverter]::ToUInt32($b, 0x1C); $phtam = [BitConverter]::ToUInt16($b, 0x2A); $phnum = [BitConverter]::ToUInt16($b, 0x2C)
    $n = 0
    foreach ($linha in [IO.File]::ReadAllLines($arqRem)) {
        $l = $linha.Split('#')[0].Trim()
        if (-not $l) { continue }
        $c = $l -split '\s+'
        $end = [Convert]::ToUInt32($c[0], 16); $val = [Convert]::ToUInt32($c[1], 16)
        $pos = -1
        for ($i = 0; $i -lt $phnum; $i++) {
            $ph = [int]($phoff + $i * $phtam)
            if ([BitConverter]::ToUInt32($b, $ph) -ne 1) { continue }   # só PT_LOAD
            $off = [BitConverter]::ToUInt32($b, $ph + 4); $va = [BitConverter]::ToUInt32($b, $ph + 8); $tam = [BitConverter]::ToUInt32($b, $ph + 16)
            if ($end -ge $va -and ($end + 4) -le ($va + $tam)) { $pos = [int]($off + ($end - $va)); break }
        }
        if ($pos -lt 0) { throw ("remendo fora do executável: {0:X8} (jogo\remendos.txt)" -f $end) }
        [Array]::Copy([BitConverter]::GetBytes($val), 0, $b, $pos, 4)
        $n++
    }
    New-Item -ItemType Directory -Force (Split-Path $destino) | Out-Null
    [IO.File]::WriteAllBytes($destino, $b)
    return $n
}
$RUNNER = Join-Path $C 'src\runner'
$HLE = Join-Path $T 'hle.txt'
Etapa '4_traduzir' {
    New-Item -ItemType Directory -Force $C | Out-Null
    if (Test-Path -LiteralPath $RUNNER) { Remove-Item -LiteralPath $RUNNER -Recurse -Force }
    New-Item -ItemType Directory -Force $RUNNER | Out-Null
    Copy-Item (Join-Path $PAC 'cmake\CMakeLists.txt') (Join-Path $C 'CMakeLists.txt') -Force
    $elfT = $ELF
    $rem = Join-Path $JD 'remendos.txt'
    if (Test-Path -LiteralPath $rem) {
        $elfT = Join-Path $T ('traduzir\' + (Split-Path -Leaf $JOGO.elf))
        $n = Remendar-Elf $ELF $elfT $rem
        Anotar $LOG "$n remendos de instrução (jogo\remendos.txt)"
    }
    Msg 'mapa das funções do sistema (HLE)'
    Exec $LOG "`"$FERR`" mapa_hle_proprio `"$JD`" `"$HLE`" --elf `"$ELF`" --lista `"$PAC\include\ps2xRuntime\ps2_call_list.h`" --fora `"$PAC\ferramentas\hle_fora.txt`""
    $g = Join-Path $T 'gerado'
    if (Test-Path -LiteralPath $g) { Remove-Item -LiteralPath $g -Recurse -Force }
    New-Item -ItemType Directory -Force $g | Out-Null
    $extras = Join-Path $JD 'entradas_extra.txt'
    if (-not (Test-Path -LiteralPath $extras)) { $extras = '-' }
    Msg 'traduzindo o código do jogo (alguns minutos)'
    # fins inflados do CSV do Ghidra corrigidos pelo tamanho (senão uma função engole megabytes de código)
    $csvT = Join-Path $T 'funcoes.csv'
    Exec $LOG "`"$FERR`" limpa_csv `"$JD\ghidra_funcoes.csv`" `"$csvT`""
    Exec $LOG "`"$PAC\bin\otx_tradutor.exe`" `"$elfT`" `"$csvT`" `"$extras`" `"$g`" 400 --hle `"$HLE`""
    Copy-Item (Join-Path $g '*') $RUNNER -Force
    Copy-Item (Join-Path $PAC 'include\abi\*.h') $RUNNER -Force
    # o código gerado fala com o runtime pela ABI atual do motor
    $jh = Join-Path $RUNNER 'otx_jogo.h'
    $txt = [IO.File]::ReadAllText($jh)
    [IO.File]::WriteAllText($jh, $txt.Replace('#include "otx_abi.h"', "#define OTX_ABI_RUNTIME_ATUAL`n#include `"otx_abi.h`""))
    Msg 'tabela de funções'
    Exec $LOG "`"$FERR`" tabela_propria `"$RUNNER\otx_jogo_tabela.cpp`" `"$RUNNER\register_functions.cpp`" `"$JD`" --elf `"$ELF`" --hle `"$HLE`""
    Remove-Item (Join-Path $RUNNER 'otx_jogo_tabela.cpp') -Force
    Remove-Item -LiteralPath $g -Recurse -Force
    Anotar $LOG "$((Get-ChildItem $RUNNER -File).Count) arquivos em codigo\src\runner"
}

# ---------------------------------------------------------------------------- VU1 (geometria)
# Os microprogramas do VU1 ficam dentro do executável do jogo. A receita (jogo\vu1_receita.json) só diz onde
# (offsets e tamanhos) e como montar a memória de código; o otx_ferramentas extrai_vu1 monta a partir do SEU
# executável (confere o SHA-1) e o otx_ferramentas vu1_tradutor gera o C++. Sem receita ou se algo falhar, o VU1 fica no interpretador:
# o jogo roda igual, só que bem mais devagar.
Etapa '5_vu1' {
    $vu = Join-Path $C 'src\vu'
    if (Test-Path -LiteralPath $vu) { Remove-Item -LiteralPath $vu -Recurse -Force }
    New-Item -ItemType Directory -Force $vu | Out-Null
    $dv = Join-Path $T 'vu1'
    if (Test-Path -LiteralPath $dv) { Remove-Item -LiteralPath $dv -Recurse -Force }
    $rec = Join-Path $JD 'vu1_receita.json'
    $ok = $false
    if (Test-Path -LiteralPath $rec) {
        try {
            Exec $LOG "`"$FERR`" extrai_vu1 extrai `"$rec`" `"$ELF`" `"$dv`""
            $ok = $true
        } catch {
            Msg "AVISO: não deu para montar o VU1 nativo; a geometria fica no interpretador (mais lento). $($_.Exception.Message)"
        }
    }
    if (-not $ok) {
        New-Item -ItemType Directory -Force $dv | Out-Null
        [IO.File]::WriteAllText((Join-Path $dv 'inicios.txt'), '')
        [IO.File]::WriteAllText((Join-Path $dv 'extras.txt'), '')
    }
    # programas mais executados: as operações de ponto flutuante em linha (compila mais devagar, roda mais rápido)
    if ($JOGO.vu1_quentes) { $env:PS2X_VU1_QUENTES = ($JOGO.vu1_quentes -join ',') }
    Msg 'traduzindo os microprogramas do VU1'
    Exec $LOG "`"$FERR`" vu1_tradutor `"$vu\vu1_programas.cpp`" `"$dv`" --extras `"$dv\extras.txt`""
}

# ---------------------------------------------------------------------------- compilar
# bibliotecas do motor com AVX2 só se a CPU tiver (o código traduzido fica mais rápido com ele); senão as SSE4
Add-Type -Namespace Otavix -Name Cpu -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint f);'
$avx2 = [Otavix.Cpu]::IsProcessorFeaturePresent(40)
$VARIANTE = if ($avx2) { 'avx2' } else { 'sse4' }
# teste: OTX_VARIANTE=sse4 força as bibliotecas sem AVX2 num PC que tem AVX2
if ($env:OTX_VARIANTE -in 'avx2', 'sse4') { $VARIANTE = $env:OTX_VARIANTE }
if (-not $Jobs) {
    # cada pedaço do código traduzido usa de 1 a 3 GB de memória para compilar
    $livre = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
    $Jobs = [math]::Max(1, [math]::Min([Environment]::ProcessorCount, [math]::Floor($livre / 3)))
}
$BJ = Join-Path $C 'out\jogo'
# report 1397: arquivos com data no futuro (relógio do Windows atrasado ou acertado no meio da geração, zip extraído num
# fuso a oeste) deixam o build.ninja sempre mais velho que as entradas dele, e o ninja reconfigura até desistir
# ("manifest 'build.ninja' still dirty after 100 tries"). Traz essas datas para agora; devolve quantos arquivos.
function Corrigir-Datas {
    $agora = Get-Date; $n = 0
    foreach ($p in $C, $PAC, (Join-Path $R 'jogo')) {
        if (-not (Test-Path -LiteralPath $p)) { continue }
        Get-ChildItem -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTime -gt $agora.AddMinutes(1) } |
            ForEach-Object { try { $_.LastWriteTime = $agora; $n++ } catch { } }
    }
    return $n
}
# o texto apareceu no $LOG depois do byte $de (só a saída da última tentativa)
function Novo-No-Log([long]$de, [string]$texto) {
    try {
        $fs = New-Object IO.FileStream($LOG, 'Open', 'Read', 'ReadWrite')
        try { $null = $fs.Seek($de, 'Begin'); $s = (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
        return $s.Contains($texto)
    } catch { return $false }
}
Etapa '6_compilar' {
    # os microprogramas do VU1 compilam com o clang-cl do Visual Studio se ele estiver instalado (mais rápido);
    # sem ele, com o próprio MSVC. O lançador é o otx_ferramentas.exe do motor (subcomando lanca; sem Python)
    $lancador = $FERR.Replace('\', '/')
    $pac = $PAC.Replace('\', '/')
    Msg "compilando o jogo ($Jobs compilações em paralelo, motor $VARIANTE; de 5 a 30 min)"
    $cfg = "`"-DOTX_PACOTE=$pac`" -DOTX_VARIANTE=$VARIANTE `"-DPS2X_VU1_LANCADOR=$lancador`""
    # ícone do jogo (jogo\icone.ico): vira recurso do executável e ícone da janela (motor 0.1.21 em diante)
    $ico = ((Join-Path $R 'jogo\icone.ico') -replace '\\', '/')
    # com internet, o ícone vem da capa do jogo (jogo.json: icone_capa, a mesma do launcher); sem ela, fica o do port
    if ($JOGO.icone_capa) {
        $icoCapa = Join-Path $T 'icone_capa.ico'
        if (-not (Test-Path -LiteralPath $icoCapa)) { try { IconeDaCapa $JOGO.icone_capa $icoCapa } catch { Anotar $LOG ("ícone da capa não baixou ({0}); fica o ícone do port" -f $(if ($_.Exception.Response) { "HTTP $([int]$_.Exception.Response.StatusCode)" } else { ("$($_.Exception.Message)" -split '[\r\n]+')[0] })) } }
        if ((Test-Path -LiteralPath $icoCapa) -and (Get-Item -LiteralPath $icoCapa).Length -gt 1000) { $ico = ($icoCapa -replace '\\', '/') }
    }
    if (Test-Path -LiteralPath $ico) { $cfg += " `"-DOTX_ICONE=$ico`"" }
    # 06/12: com o Visual Studio em português (e outros idiomas com acento) o cl escreve o "Observação: incluindo arquivo:"
    # na página de código do console e o CMake guarda o prefixo em UTF-8: o ninja não reconhece as linhas e fica sem as
    # dependências dos .cpp do jogo (incluídos nos lotes unity). Código retraduzido com o mesmo motor não recompilava e o
    # executável saía com o código velho. O tradutor reescreve todos os arquivos: se algum é mais novo que o executável,
    # apaga os objetos do jogo e compila de novo.
    $exeVelho = Join-Path $BJ 'ps2xRuntime\ps2EntryRunner.exe'
    if (Test-Path -LiteralPath $exeVelho) {
        $tExe = (Get-Item -LiteralPath $exeVelho).LastWriteTimeUtc
        $maisNovo = Get-ChildItem -LiteralPath (Join-Path $C 'src') -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.LastWriteTimeUtc -gt $tExe } | Select-Object -First 1
        $dirObj = Join-Path $BJ 'CMakeFiles\ps2EntryRunner.dir'
        if ($maisNovo -and (Test-Path -LiteralPath $dirObj)) {
            Anotar $LOG "código traduzido mais novo que o executável ($($maisNovo.Name)): apagando os objetos do jogo para compilar de novo"
            Get-ChildItem -LiteralPath $dirObj -Recurse -File -Include *.obj, *.pch -ErrorAction SilentlyContinue |
                Remove-Item -Force -ErrorAction SilentlyContinue
        }
    }
    $nf = Corrigir-Datas
    if ($nf -gt 0) { Msg "$nf arquivo(s) com data no futuro (relógio do Windows ou fuso do zip): data corrigida para agora" }
    # 22/11 (report 1451): pasta do port copiada de outro lugar depois de compilar: o cache do CMake guarda a pasta antiga
    # e o cmake recusa ("CMakeCache.txt directory ... is different"); apaga a compilação antiga e compila de novo aqui
    $cacheCM = Join-Path $BJ 'CMakeCache.txt'
    if (Test-Path -LiteralPath $cacheCM) {
        $outra = $null
        foreach ($l in [IO.File]::ReadAllLines($cacheCM)) {
            if ($l -match '^(CMAKE_HOME_DIRECTORY|CMAKE_CACHEFILE_DIR):INTERNAL=(.+)$') {
                $esperado = if ($Matches[1] -eq 'CMAKE_HOME_DIRECTORY') { $C } else { $BJ }
                $lido = $Matches[2].Trim()
                try { $igual = [IO.Path]::GetFullPath($lido.Replace('/', '\')).TrimEnd('\') -eq [IO.Path]::GetFullPath($esperado).TrimEnd('\') }
                catch { $igual = $false }
                if (-not $igual) { $outra = $lido; break }
            }
        }
        if ($outra) {
            Msg ("a compilação anterior foi feita em outra pasta ($outra): apagando-a para compilar aqui / " +
                 "the previous build was made in another folder: deleting it to build here / " +
                 "la compilación anterior se hizo en otra carpeta: borrándola para compilar aquí")
            try { Remove-Item -LiteralPath $BJ -Recurse -Force -ErrorAction Stop }
            catch {
                throw ("não deu para apagar $BJ ($($_.Exception.Message)): feche o jogo, se estiver aberto, apague essa pasta e gere de novo.`r`n" +
                       "  Could not delete ${BJ}: close the game if it is running, delete that folder and generate again.`r`n" +
                       "  No se pudo borrar ${BJ}: cierra el juego si está abierto, borra esa carpeta y genera de nuevo.")
            }
        }
    }
    Conferir-CMake   # de novo: a tradução pode ter levado muitos minutos desde a primeira conferência
    Exec $LOG (ComVS "cmake -S `"$C`" -B `"$BJ`" -G Ninja $cfg")
    $l0 = (Get-Item -LiteralPath $LOG).Length
    try { ExecPulso $LOG (ComVS "cmake --build `"$BJ`" --target ps2EntryRunner --parallel $Jobs") }
    catch {
        if (-not (Novo-No-Log $l0 'still dirty after')) { throw }
        # o laço do ninja mesmo assim (relógio muito atrasado, ou data no futuro fora da pasta do jogo, como os arquivos do
        # CMake do Visual Studio): sem a regra que refaz o build.ninja, o ninja não tem o que comparar
        Msg 'o ninja não parou de reconfigurar (datas dos arquivos ou relógio do Windows): compilando sem a reconfiguração automática'
        $null = Corrigir-Datas
        Exec $LOG (ComVS "cmake -S `"$C`" -B `"$BJ`" -G Ninja $cfg -DCMAKE_SUPPRESS_REGENERATION=ON")
        $l1 = (Get-Item -LiteralPath $LOG).Length
        try { ExecPulso $LOG (ComVS "cmake --build `"$BJ`" --target ps2EntryRunner --parallel $Jobs") }
        catch {
            if (-not (Novo-No-Log $l1 'still dirty after')) { throw }
            throw ("a compilação ficou presa reconfigurando (ninja: build.ninja still dirty).`r`n" +
                   "  A data e a hora do Windows parecem erradas: acerte o relógio (Configurações > Hora e idioma > Definir a hora automaticamente) e gere de novo.`r`n" +
                   "  The Windows date and time look wrong: fix the clock (Settings > Time & language > Set time automatically) and generate again.`r`n" +
                   "  La fecha y la hora de Windows parecen incorrectas: corrige el reloj (Configuración > Hora e idioma > Establecer la hora automáticamente) y genera de nuevo.`r`n" +
                   "  log: $LOG")
        }
    }
    if (-not (Test-Path (Join-Path $BJ 'ps2xRuntime\ps2EntryRunner.exe'))) { throw "o executável não foi gerado (veja $LOG)" }
}

# ---------------------------------------------------------------------------- jogar.cmd
Etapa '7_jogar' {
    $bin = Join-Path $R 'bin'
    New-Item -ItemType Directory -Force $bin | Out-Null
    Copy-Item (Join-Path $BJ 'ps2xRuntime\ps2EntryRunner.exe') (Join-Path $bin $JOGO.exe) -Force
    Copy-Item (Join-Path $BJ 'ps2xRuntime\*.dll') $bin -Force
    # variáveis do jogo (jogo.json "ambiente") ao lado do exe: o runtime lê ao abrir, sem passar por cima das que já
    # vierem definidas (assim o launcher, que abre o exe direto, e o jogar.cmd rodam o jogo do mesmo jeito)
    $ambTxt = @('# gerado pelo gerar.ps1 a partir do jogo\jogo.json ("ambiente"): NOME=valor')
    if ($JOGO.ambiente) { foreach ($v in $JOGO.ambiente.PSObject.Properties) { $ambTxt += "$($v.Name)=$($v.Value)" } }
    [IO.File]::WriteAllLines((Join-Path $bin 'ambiente.txt'), [string[]]$ambTxt, (New-Object Text.UTF8Encoding $false))
    $raizCd = if ($JOGO.cd_root) { "%RAIZ%trabalho\disc\$($JOGO.cd_root)" } else { '%RAIZ%trabalho\disc' }
    # variáveis do jogo (jogo.json "ambiente"), sem passar por cima das que o jogador já definiu
    $amb = @()
    if ($JOGO.ambiente) { foreach ($v in $JOGO.ambiente.PSObject.Properties) { $amb += "if not defined $($v.Name) set `"$($v.Name)=$($v.Value)`"" } }
    $linhas = @(
        '@echo off',
        'rem Gerado pelo gerar.ps1: abre o jogo com a ISO indicada na geracao (trabalho\iso.txt).',
        'setlocal',
        'chcp 65001 >nul',
        'set "RAIZ=%~dp0"',
        'set /p ISO=<"%RAIZ%trabalho\iso.txt"',
        'if not exist "%ISO%" (echo A ISO nao esta mais em "%ISO%". Rode o gerar de novo com -RefazerDe 2. & pause & exit /b 1)',
        "if not exist `"%RAIZ%trabalho\disc\$($JOGO.elf)`" (echo Faltam os arquivos do disco em trabalho\disc. Rode o gerar de novo. / Disc files are missing: run gerar again. / Faltan los archivos del disco: ejecuta gerar de nuevo. & pause & exit /b 1)",
        'set "PS2X_CD_IMAGE=%ISO%"',
        "set `"PS2X_CD_ROOT=$raizCd`"",
        'if not exist "%RAIZ%out" mkdir "%RAIZ%out"')
    $linhas += $amb
    $linhas += "cd /d `"$raizCd`""
    $linhas += "`"%RAIZ%bin\$($JOGO.exe)`" `"%RAIZ%trabalho\disc\$($JOGO.elf)`" > `"%RAIZ%out\jogo.log`" 2>&1"
    Set-Content -Path (Join-Path $R 'jogar.cmd') -Encoding ASCII -Value $linhas
}
Msg "pronto. Para jogar: $R\jogar.cmd  (log em out\jogo.log)"
