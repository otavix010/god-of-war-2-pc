#!/bin/bash
# Otavix: gerador dos ports de PS2 no Linux (SteamOS e outras distros x86-64). Faz o mesmo que o gerar.ps1, e o .exe
# sai do mesmo jeito que no Windows e roda pelo Proton:
#   - as ferramentas do motor (extração da ISO, mapa HLE, tradutor, VU1) são .exe do Windows e rodam pelo wine do Proton;
#   - a compilação usa o clang-cl/lld-link do LLVM oficial com o CRT e o Windows SDK baixados pelo xwin (as mesmas
#     ferramentas dos ports do Ascension e do PSP, na mesma pasta: quem já gerou um deles não baixa de novo).
#
# Uso: scripts/linux/gerar.sh --iso <a .iso do DVD> [--de <etapa>] [--pacote <zip do motor>] [--jobs N] [--variante avx2|sse4]
# Etapas: 1_ferramentas 2_disco 3_motor 4_traduzir 5_vu1 6_compilar 7_jogar (o motor, 3, vem antes do disco, 2: a
# extração usa o exe do motor). Ferramentas em OTX_FERR (padrão ~/.local/share/otavix/ferr). O wine: OTX_WINE, senão o
# Proton mais novo da Steam.
set -u -o pipefail
R=$(cd "$(dirname "$0")/../.." && pwd)
case "$R" in *' '*) echo "[gerar] ERRO: coloque o port numa pasta sem espaços (agora: $R)"; exit 1 ;; esac
OUT=$R/out/gerar_linux; mkdir -p "$OUT" "$R/dl"
LOG=$OUT/gerar.log
ISO=''; DE=''; PACOTE=''; JOBS=''; VARIANTE=${OTX_VARIANTE:-}
while [ $# -gt 0 ]; do
    case "$1" in
        --iso) ISO=$2; shift 2 ;;
        --de) DE=$2; shift 2 ;;
        --pacote) PACOTE=$2; shift 2 ;;
        --jobs) JOBS=$2; shift 2 ;;
        --variante) VARIANTE=$2; shift 2 ;;
        *) echo "[gerar] ERRO: opção desconhecida: $1"; exit 1 ;;
    esac
done
echo "== gerar.sh $(date)" >> "$LOG"

# a versão e o sha256 do motor vêm do gerar.ps1 (uma fonte só para os dois sistemas)
ps1() { sed -n "s/^\$$1 = '\(.*\)'.*/\1/p" "$R/gerar.ps1" | head -1; }
MOTOR_VERSAO=$(ps1 MOTOR_VERSAO); MOTOR_SHA=$(ps1 MOTOR_SHA256)
[ -n "$MOTOR_VERSAO" ] && [ -n "$MOTOR_SHA" ] || { echo "[gerar] ERRO: não achei a versão do motor no gerar.ps1 (o port está incompleto: baixe de novo)"; exit 1; }
MOTOR_NOME=otx-motor-ps2-$MOTOR_VERSAO
MOTOR_URLS="https://otavix-launcher.otavix-launcher-servidor.workers.dev/v1/arquivos/motor/ps2/$MOTOR_NOME.zip https://github.com/otavix010/otx-motor-ps2/releases/download/v$MOTOR_VERSAO/$MOTOR_NOME.zip"
# as ferramentas de compilação baixadas do GitHub (sha256 dos arquivos das releases; as mesmas dos ports do Ascension e do PSP)
SHA_LLVM=13e9975b026d431c945927960e5f8c0a47a155a2f600f57e85f4d1482620c65f
SHA_XWIN=d870eb4b2f390878af6da1ccd3cf321d22fcb72720984853b4be732ae597fc88
SHA_CMAKE=5a1133ff103c71eb5120e2cc3de922733e7d8a26a98ae716397e8676adb367bf
SHA_NINJA=6f98805688d19672bd699fbbfa2c2cf0fc054ac3df1f0e6a47664d963d530255
SHA_DEB_LIBXML2=b29ea9026561ef0019a57b8b192bf08f725976cd1dddd3fc6bcf876840350989
SHA_DEB_ICU67=2bf5c46254f527865bfd6368e1120908755fa57d83634bd7d316c9b3cfd57303

T=$R/trabalho; C=$R/codigo; BIN=$R/bin; DL=$R/dl
PAC=$R/motor/$MOTOR_NOME
mkdir -p "$T" "$BIN"

msg() { echo "[gerar] $*" | tee -a "$LOG"; }
falha() { echo "[gerar] ERRO: $*" | tee -a "$LOG"; exit 1; }
# roda um programa com a saída no log; falhando, mostra as últimas linhas dele (vão para o report do launcher)
ex() {
    echo "> $*" >> "$LOG"
    local antes; antes=$(wc -l < "$LOG")
    "$@" >> "$LOG" 2>&1 && return 0
    local fim; fim=$(tail -n +$((antes + 1)) "$LOG" | grep -av "^\s*$" | tail -12)
    [ -n "$fim" ] && echo "$fim" | sed "s/^/[gerar]   /"
    falha "$(basename "$1") falhou (veja $LOG)"
}
baixar() {   # url destino: retoma quedas
    local i
    for i in 1 2 3 4; do
        curl -L --fail --retry 5 --retry-all-errors --retry-delay 3 -C - -o "$2" "$1" >> "$LOG" 2>&1 && return 0
        [ $? -eq 33 ] && rm -f "$2"
        msg "o download caiu; tentando de novo ($i)"
    done
    return 1
}
confere() { [ -f "$2" ] && [ "$(sha256sum "$2" | cut -d' ' -f1)" = "$1" ]; }
baixar_ferr() {   # url destino sha256: deixa o arquivo inteiro e conferido, ou nenhum
    local t
    confere "$3" "$2" && return 0
    for t in 1 2; do
        if baixar "$1" "$2"; then
            confere "$3" "$2" && return 0
            msg 'o arquivo baixado veio diferente do esperado (sha256); baixando de novo do começo'
        fi
        rm -f "$2"
    done
    return 1
}
etapa() {   # nome função: pula as etapas feitas (marcadas), a não ser a partir de --de
    if [ -n "$DE" ] && [ "$1" \> "$DE" -o "$1" = "$DE" ]; then rm -f "$OUT/$1.ok"; fi
    if [ -f "$OUT/$1.ok" ]; then msg "$1: já feita"; return; fi
    local t0=$SECONDS
    msg "$1"; "$2"; touch "$OUT/$1.ok"
    msg "$1: ok ($((SECONDS - t0)) s)"
}
tira_marcas() { local m; for m in "$OUT"/*.ok; do [ -e "$m" ] || continue; [ "$(basename "$m")" \< "$1" ] || rm -f "$m"; done; }
# um zip feito no Windows pode ter os nomes com \: vira pasta; nada sai da pasta de destino
extrair_zip() {
    python3 - "$1" "$2" <<'EOF'
import os, sys, zipfile
dest = os.path.realpath(sys.argv[2])
with zipfile.ZipFile(sys.argv[1]) as z:
    for i in z.infolist():
        nome = i.filename.replace('\\', '/')
        alvo = os.path.realpath(os.path.join(dest, nome))
        if not (alvo == dest or alvo.startswith(dest + os.sep)):
            sys.exit(f'caminho fora da pasta no zip: {i.filename}')
        if nome.endswith('/'):
            os.makedirs(alvo, exist_ok=True); continue
        os.makedirs(os.path.dirname(alvo), exist_ok=True)
        with z.open(i) as e, open(alvo, 'wb') as s:
            s.write(e.read())
EOF
}
# caminho do Linux como o wine vê (Z:\...)
z() { echo "Z:$(echo "$1" | tr / '\\')"; }

# ---------------------------------------------------------------------------- o jogo (jogo/jogo.json)
le_jogo() {   # jogo.json → variáveis J_*
python3 - "$1" <<'EOF'
import json, shlex, sys
j = json.load(open(sys.argv[1], encoding='utf-8'))
def v(n, x): print(f'J_{n}={shlex.quote(str(x))}')
def lst(x, sep):  # como o -join do PowerShell: uma string sozinha ("vu1_quentes": "todos") vai inteira
    return x if isinstance(x, str) else sep.join(x or [])
v('NOME', j['nome']); v('SERIAL', j['serial']); v('ELF', j['elf']); v('EXE', j['exe']); v('VERSAO', j['versao'])
v('CD_ROOT', j.get('cd_root') or '')
v('ELF_SHA1', lst(j.get('elf_sha1'), ' ')); v('ISO_SHA1', lst(j.get('iso_sha1'), ' '))
v('VU1_QUENTES', lst(j.get('vu1_quentes'), ','))
v('AMBIENTE', '\n'.join(f'{k}={x}' for k, x in (j.get('ambiente') or {}).items()))
v('ELF_ESTENDIDO', json.dumps(j['elf_estendido']) if j.get('elf_estendido') else '')
v('EDICOES', ' '.join(f'{k}={x}' for k, x in (j.get('edicoes') or {}).items()))
EOF
}
JOGO_SH=$(le_jogo "$R/jogo/jogo.json") || { echo "[gerar] ERRO: jogo/jogo.json ilegível"; exit 1; }
eval "$JOGO_SH"
ELF=$T/disc/$J_ELF
# 02/12 (report 1565): port que aceita mais de uma edição do disco (a mesma regra do gerar.ps1). jogo.json "edicoes":
# { "<executável>": "<pasta em jogo/>" }; a edição é a do executável que a ISO tem (etapa 2_disco, gravada em
# trabalho/edicao.txt). Os arquivos da pasta da edição substituem os de jogo/ numa cópia em trabalho/jogo_edicao, que as
# etapas seguintes usam no lugar de jogo/. Sem "edicoes" (ou com a edição de jogo/), $JD é o próprio jogo/.
J_BASE_ELF=$J_ELF; EDICOES=$J_EDICOES; JD=$R/jogo; EDICAO=''
pasta_edicao() { local x; for x in $EDICOES; do [ "${x%%=*}" = "$1" ] && { echo "${x#*=}"; return 0; }; done; return 1; }
usar_edicao() {
    local ed=$1 d=$T/jogo_edicao pasta='' js=$R/jogo/jogo.json
    [ -n "$ed" ] && { pasta=$(pasta_edicao "$ed") || ed=''; }
    EDICAO=$ed; JD=$R/jogo
    if [ -n "$ed" ]; then
        rm -rf "$d"; mkdir -p "$d"
        find "$R/jogo" -maxdepth 1 -type f -exec cp -f {} "$d/" \;
        find "$R/jogo/$pasta" -maxdepth 1 -type f -exec cp -f {} "$d/" \;
        JD=$d; js=$d/jogo.json
    fi
    JOGO_SH=$(le_jogo "$js") || falha "$js ilegível"
    eval "$JOGO_SH"
    ELF=$T/disc/$J_ELF
}
EDICAO_TXT=$T/edicao.txt
ED_GRAVADA=$(head -1 "$EDICAO_TXT" 2>/dev/null | tr -d '\r')
[ -n "$EDICOES" ] && usar_edicao "$ED_GRAVADA"

# ---------------------------------------------------------------------------- pré-requisitos
prerequisitos() {
    local falta='' c
    for c in curl python3 tar xz sha256sum sha1sum; do command -v "$c" >/dev/null 2>&1 || falta="$falta $c"; done
    [ "$(uname -m)" = x86_64 ] || falha "o port precisa de um PC x86-64 (este é $(uname -m))"
    [ -z "$falta" ] || falha "faltam programas do sistema:$falta (no SteamOS já vêm; em outras distros, instale pelo gerenciador de pacotes)"
    local livre; livre=$(df -Pk "$R" | awk 'NR==2{print int($4/1048576)}')
    [ "${livre:-99}" -ge 12 ] || falha "pouco espaço em $(df -P "$R" | awk 'NR==2{print $6}'): ${livre} GB livres, e a geração precisa de uns 12 GB (disco do jogo extraído + compilação; mais uns 4 GB para as ferramentas, na primeira vez)"
}
prerequisitos

# uma geração por vez nesta pasta (pelo PID e não por flock: o wineserver herdaria a trava)
TRAVA=$OUT/gerar.pid
if [ -f "$TRAVA" ]; then
    outro=$(cat "$TRAVA" 2>/dev/null)
    if [ -n "$outro" ] && [ "$outro" != "$$" ] && tr '\0' ' ' 2>/dev/null < "/proc/$outro/cmdline" | grep -q 'gerar\.sh'; then
        falha "já há uma geração rodando nesta pasta (processo $outro): espere ela terminar ou feche-a antes de gerar de novo"
    fi
fi
echo $$ > "$TRAVA"
trap 'rm -f "$TRAVA"' EXIT

# ---------------------------------------------------------------------------- a ISO
ISO_TXT=$T/iso.txt
[ -z "$ISO" ] && [ -f "$ISO_TXT" ] && ISO=$(head -1 "$ISO_TXT")
[ -n "$ISO" ] || falha "sem a ISO do jogo: use --iso <arquivo .iso do $J_NOME ($J_VERSAO)>"
# 02/12 (report 1563): pasta no lugar da ISO, com a regra do launcher e do gerar.ps1: uma .iso até 2 níveis abaixo é a ISO;
# sem nenhuma, diz o que achou na pasta (pt/en/es) em vez de um erro genérico
explica_pasta() {
    local p=${1%/} s=$J_SERIAL lista n mb
    lista=$(find "$p" -mindepth 1 -maxdepth 4 -type f -printf '%s\t%P\n' 2>/dev/null)   # tamanho<TAB>caminho, até 3 níveis abaixo
    ach() {   # $1 = regex do nome (em minúsculas; vai pelo ambiente, o -v do awk estragaria o \.); $2/$3 = tamanho mínimo/máximo em bytes; até 3 nomes, separados por vírgula
        RE=$1 awk -F'\t' -v min="${2:-0}" -v max="${3:-0}" 'tolower($2) ~ ENVIRON["RE"] && $1 >= min && (max == 0 || $1 < max) { print $2 }' <<< "$lista" |
            head -3 | paste -sd, - | sed 's/,/, /g'
    }
    echo "$p é uma pasta, não a ISO / is a folder, not the ISO / es una carpeta, no la ISO."
    if n=$(ach '\.(iso|bin|img)$' 104857600) && [ -n "$n" ]; then
        echo "  Escolha o próprio arquivo da imagem do disco ($n), não a pasta. O port lê .iso e também BIN/IMG de 2048 ou 2352 bytes por setor ($s)."
        echo "  Choose the disc image file itself ($n), not the folder. The port reads .iso and also 2048- or 2352-byte-per-sector BIN/IMG ($s)."
        echo "  Elige el propio archivo de imagen del disco ($n), no la carpeta. El port lee .iso y también BIN/IMG de 2048 o 2352 bytes por sector ($s)."
    elif n=$(ach '\.(7z|zip|rar|gz|xz|tar)$') && [ -n "$n" ]; then
        echo "  A ISO está compactada ($n): extraia primeiro (no gerenciador de arquivos ou com 7z/unzip/unrar) e escolha o arquivo .iso extraído ($s)."
        echo "  The ISO is compressed ($n): extract it first (in the file manager or with 7z/unzip/unrar) and choose the extracted .iso file ($s)."
        echo "  La ISO está comprimida ($n): extráela primero (en el gestor de archivos o con 7z/unzip/unrar) y elige el archivo .iso extraído ($s)."
    elif n=$(ach '\.(chd|cso|zso|mdf|mds|nrg|cue|ecm)$') && [ -n "$n" ]; then
        echo "  A imagem está num formato que o port não lê ($n): converta para .iso (CHD com o chdman, CSO/ZSO com o maxcso) ou crie a ISO de novo a partir do DVD ($s)."
        echo "  The image is in a format the port can't read ($n): convert it to .iso (CHD with chdman, CSO/ZSO with maxcso) or make the ISO again from the DVD ($s)."
        echo "  La imagen está en un formato que el port no lee ($n): conviértela a .iso (CHD con chdman, CSO/ZSO con maxcso) o crea la ISO de nuevo desde el DVD ($s)."
    elif awk -F'\t' '$2 ~ /(^|\/)SYSTEM\.CNF$/ { a = 1 } END { exit !a }' <<< "$lista"; then
        echo "  A pasta tem os arquivos do disco (SYSTEM.CNF: um DVD ou ISO montado, ou extraído), não a imagem: o port precisa do arquivo .iso do DVD ($s)."
        echo "  The folder has the disc's files (SYSTEM.CNF: a mounted DVD or ISO, or extracted files), not the image: the port needs the DVD's .iso file ($s)."
        echo "  La carpeta tiene los archivos del disco (SYSTEM.CNF: un DVD o ISO montado, o extraídos), no la imagen: el port necesita el archivo .iso del DVD ($s)."
    elif n=$(ach '\.(iso|bin|img)$') && [ -n "$n" ]; then
        mb=$(awk -F'\t' 'tolower($2) ~ /\.(iso|bin|img)$/ && $1 > m { m = $1 } END { printf "%.1f", m / 1048576 }' <<< "$lista")
        echo "  A imagem da pasta tem só $mb MB ($n): está incompleta ou não é o jogo. Copie ou crie a ISO de novo ($s)."
        echo "  The image in the folder is only $mb MB ($n): it is incomplete or not the game. Copy or make the ISO again ($s)."
        echo "  La imagen de la carpeta tiene solo $mb MB ($n): está incompleta o no es el juego. Copia o crea la ISO de nuevo ($s)."
    elif [ -z "$lista" ]; then
        echo "  A pasta está vazia: escolha o arquivo .iso do jogo ($s)."
        echo "  The folder is empty: choose the game's .iso file ($s)."
        echo "  La carpeta está vacía: elige el archivo .iso del juego ($s)."
    else
        n=$(cut -f2 <<< "$lista" | head -3 | paste -sd, - | sed 's/,/, /g')
        echo "  Não achei nenhuma imagem de disco nela (há $n...): escolha o arquivo .iso do jogo ($s)."
        echo "  No disc image found in it (it has $n...): choose the game's .iso file ($s)."
        echo "  No encontré ninguna imagen de disco en ella (tiene $n...): elige el archivo .iso del juego ($s)."
    fi
}
if [ -d "$ISO" ]; then
    mapfile -t ISOS < <(find "${ISO%/}" -mindepth 1 -maxdepth 3 -type f -iname '*.iso' 2>/dev/null | sort)
    if [ ${#ISOS[@]} -eq 1 ]; then
        msg "${ISO%/} é uma pasta; vou usar a ISO dela / is a folder; using its ISO: ${ISOS[0]#"${ISO%/}"/}"
        ISO=${ISOS[0]}
    elif [ ${#ISOS[@]} -gt 1 ]; then
        n=$(printf '%s\n' "${ISOS[@]#"${ISO%/}"/}" | head -5 | paste -sd, - | sed 's/,/, /g')
        falha "${ISO%/} é uma pasta com ${#ISOS[@]} ISOs ($n).
  Escolha o arquivo .iso do $J_NOME ($J_SERIAL), não a pasta.
  Choose the $J_NOME .iso file ($J_SERIAL), not the folder.
  Elige el archivo .iso de $J_NOME ($J_SERIAL), no la carpeta."
    else
        falha "$(explica_pasta "$ISO")"
    fi
fi
[ -f "$ISO" ] || falha "a ISO não existe: $ISO"
ISO=$(realpath "$ISO")
case "$ISO" in *$'\n'*) falha 'o caminho da ISO tem quebra de linha: renomeie o arquivo' ;; esac
# outra ISO do que a da geração anterior: refaz a partir do disco
[ -f "$ISO_TXT" ] && [ "$(head -1 "$ISO_TXT")" != "$ISO" ] && tira_marcas 2_
# geração anterior com outro motor (ou nenhuma): refaz da etapa 3 (o disco extraído continua valendo)
[ -f "$PAC/VERSAO.txt" ] || tira_marcas 3_

# ---------------------------------------------------------------------------- wine
achar_wine() {
    [ -n "${OTX_WINE:-}" ] && [ -x "$OTX_WINE" ] && { echo "$OTX_WINE"; return; }
    local w
    for w in $(ls -dt "$HOME"/.local/share/Steam/compatibilitytools.d/*/files/bin/wine \
                      "$HOME"/.steam/steam/compatibilitytools.d/*/files/bin/wine \
                      "$HOME"/.local/share/Steam/steamapps/common/Proton*/files/bin/wine \
                      "$HOME"/.steam/steam/steamapps/common/Proton*/files/bin/wine \
                      "$HOME"/.var/app/com.valvesoftware.Steam/.local/share/Steam/compatibilitytools.d/*/files/bin/wine \
                      "$HOME"/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Proton*/files/bin/wine \
                      /usr/share/steam/compatibilitytools.d/*/files/bin/wine 2>/dev/null); do
        [ -x "$w" ] && { echo "$w"; return; }
    done
    command -v wine
}
# o wine achado é de um Proton (tem o script proton três pastas acima)
wine_do_proton() { [ -x "$(dirname "$(dirname "$(dirname "$1")")")/proton" ]; }
WINE=$(achar_wine)
[ -n "$WINE" ] || falha 'nenhum Proton achado: instale o GE-Proton (testado: GE-Proton 11; outros Proton podem funcionar, mas não foram testados) ou defina OTX_WINE com o caminho de um wine'
export WINEDEBUG=-all WINEPREFIX=${OTX_WINEPREFIX:-$R/out/wineprefix}
mkdir -p "$WINEPREFIX"
msg "wine: $WINE"
# as ferramentas do motor (bin/otx_ferramentas.exe <ferramenta> ...) pelo wine
ferr() { ex "$WINE" "$PAC/bin/otx_ferramentas.exe" "$@"; }

# ---------------------------------------------------------------------------- 1. ferramentas
F=${OTX_FERR:-${GOWA_FERR:-$HOME/.local/share/otavix/ferr}}
export OTX_FERR=$F
# baixa um .deb do Debian (o pool atual e o arquivo de versões antigas) e põe em libextra as bibliotecas pedidas
deb_libs() {   # nome sha256 caminho_no_pool bibliotecas...
    local d=$1 h=$2 p=$3 m; shift 3
    for m in https://deb.debian.org/debian/pool/main https://archive.debian.org/debian/pool/main; do
        baixar_ferr "$m/$p/$d" "$d" "$h" && break
    done
    confere "$h" "$d" || return 1
    python3 - "$d" libextra "$@" <<'EOF' || { rm -f "$d"; return 1; }
import io, os, sys, tarfile
deb, dest, nomes = sys.argv[1], sys.argv[2], sys.argv[3:]
b = open(deb, 'rb').read()
if b[:8] != b'!<arch>\n':
    sys.exit('não é um .deb')
i, dados = 8, None
while i + 60 <= len(b):
    nome, tam = b[i:i + 16].decode().strip().rstrip('/'), int(b[i + 48:i + 58])
    if nome.startswith('data.tar'):
        dados = b[i + 60:i + 60 + tam]
    i += 60 + tam + (tam & 1)
if dados is None:
    sys.exit('o .deb não tem data.tar')
with tarfile.open(fileobj=io.BytesIO(dados)) as t:
    membros = {os.path.normpath(m.name): m for m in t.getmembers()}
    for n in nomes:
        c = os.path.normpath('./usr/lib/x86_64-linux-gnu/' + n)
        for _ in range(8):
            m = membros.get(c)
            if m is None or not m.issym():
                break
            c = os.path.normpath(os.path.join(os.path.dirname(c), m.linkname))
        if m is None or not m.isfile():
            sys.exit(f'{n} não está no .deb')
        with open(os.path.join(dest, n + '.tmp'), 'wb') as f:
            f.write(t.extractfile(m).read())
        os.replace(os.path.join(dest, n + '.tmp'), os.path.join(dest, n))
EOF
    rm -f "$d"
}
libxml_debian() {
    deb_libs libxml2_2.9.10+dfsg-6.7+deb11u4_amd64.deb $SHA_DEB_LIBXML2 libx/libxml2 libxml2.so.2 &&
    deb_libs libicu67_67.1-7_amd64.deb $SHA_DEB_ICU67 i/icu libicuuc.so.67 libicudata.so.67
}
ferramentas() {
    mkdir -p "$F"; cd "$F" || falha "não deu para criar $F"
    # a pasta é de todos os ports (PS2, PSP, Ascension): duas gerações ao mesmo tempo não baixam o mesmo arquivo juntas
    exec 9>"$F/.trava"
    flock 9 2>/dev/null || true
    [ -x llvm/bin/clang-cl ] || { msg 'baixando o LLVM 19.1.5 (1,5 GB)'; baixar_ferr https://github.com/llvm/llvm-project/releases/download/llvmorg-19.1.5/LLVM-19.1.5-Linux-X64.tar.xz llvm.tar.xz $SHA_LLVM && mkdir -p llvm && tar -C llvm --strip-components=1 -xf llvm.tar.xz && rm llvm.tar.xz || { rm -rf llvm.tar.xz llvm; falha 'o LLVM não baixou'; }; }
    [ -x cmake/bin/cmake ] || { msg 'baixando o CMake'; baixar_ferr https://github.com/Kitware/CMake/releases/download/v3.31.6/cmake-3.31.6-linux-x86_64.tar.gz cmake.tgz $SHA_CMAKE && mkdir -p cmake && tar -C cmake --strip-components=1 -xzf cmake.tgz && rm cmake.tgz || { rm -rf cmake.tgz cmake; falha 'o CMake não baixou'; }; }
    [ -x ninja ] || { msg 'baixando o Ninja'; baixar_ferr https://github.com/ninja-build/ninja/releases/download/v1.12.1/ninja-linux.zip ninja.zip $SHA_NINJA && python3 -c "import zipfile;zipfile.ZipFile('ninja.zip').extractall('.')" && chmod +x ninja && rm ninja.zip || { rm -f ninja.zip ninja; falha 'o Ninja não baixou'; }; }
    [ -x xwin ] || { msg 'baixando o xwin'; baixar_ferr https://github.com/Jake-Shadle/xwin/releases/download/0.10.0/xwin-0.10.0-x86_64-unknown-linux-musl.tar.gz xwin.tgz $SHA_XWIN && tar --strip-components=1 -xzf xwin.tgz && rm xwin.tgz || { rm -f xwin.tgz xwin; falha 'o xwin não baixou'; }; }
    [ -d winsdk/crt/include ] || { msg 'baixando o CRT e o Windows SDK da Microsoft (licença da Microsoft aceita, como no Visual Studio)'; ./xwin --accept-license --arch x86_64 splat --output winsdk >> "$LOG" 2>&1 || falha 'o xwin não baixou o SDK'; }
    # o lld do LLVM oficial quer libxml2.so.2 (ICU 67), que distros novas não têm: a cópia do runtime da Steam, a do
    # sistema ou, sem nenhuma, a do Debian 11 (report 1522 do Ascension)
    mkdir -p libextra
    if LD_LIBRARY_PATH=libextra ldd llvm/bin/lld | grep -q 'not found'; then
        local rt l s
        rt=$(ls -d "$HOME"/.local/share/Steam/steamrt64/steam-runtime-steamrt/steamrt3c_platform_*/files/lib/x86_64-linux-gnu \
                   "$HOME"/.local/share/Steam/steamapps/common/SteamLinuxRuntime_sniper/sniper_platform_*/files/lib/x86_64-linux-gnu \
                   "$HOME"/.steam/root/steamrt64/steam-runtime-steamrt/steamrt3c_platform_*/files/lib/x86_64-linux-gnu \
                   "$HOME"/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamrt64/steam-runtime-steamrt/steamrt3c_platform_*/files/lib/x86_64-linux-gnu \
                   2>/dev/null | head -1)
        for l in libxml2.so.2 libicuuc.so.67 libicudata.so.67; do
            [ -e libextra/$l ] && continue
            s=$(ls "$rt"/$l* /usr/lib/$l* /usr/lib64/$l* /usr/lib/x86_64-linux-gnu/$l* 2>/dev/null | head -1)
            [ -n "$s" ] && cp -L "$s" libextra/$l
        done
        if LD_LIBRARY_PATH=libextra ldd llvm/bin/lld | grep -q 'not found'; then
            msg 'baixando a libxml2 2.9 e a ICU 67 do Debian (o lld do LLVM oficial precisa delas)'
            libxml_debian || msg 'a libxml2 do Debian não baixou'
        fi
        LD_LIBRARY_PATH=libextra ldd llvm/bin/lld | grep -q 'not found' &&
            falha "o lld precisa de: $(LD_LIBRARY_PATH=libextra ldd llvm/bin/lld | grep 'not found' | awk '{print $1}' | tr '\n' ' ')(instale o libxml2 2.9 a 2.13 da sua distro, ou abra a Steam uma vez e gere de novo)"
    fi
    exec 9>&-
    cd "$R" || exit 1
}
# report 1668: a marca fica na pasta do port, e as ferramentas, na pasta pessoal; com o port levado para outro usuário ou
# sistema (ou a pasta apagada), a etapa refaz o que falta em vez de ser pulada
for x in "$F/llvm/bin/clang-cl" "$F/llvm/bin/lld-link" "$F/cmake/bin/cmake" "$F/ninja" "$F/winsdk/crt/include"; do
    [ -e "$x" ] || rm -f "$OUT/1_ferramentas.ok"
done
etapa 1_ferramentas ferramentas
for x in "$F/llvm/bin/clang-cl" "$F/llvm/bin/lld-link" "$F/cmake/bin/cmake" "$F/ninja" "$F/winsdk/crt/include"; do
    [ -e "$x" ] || { rm -f "$OUT/1_ferramentas.ok"; falha "as ferramentas sumiram de $F (falta $x): gere de novo"; }
done

# ---------------------------------------------------------------------------- 3. motor (antes do disco)
motor() {
    local zip h u ok=0
    if [ -n "$PACOTE" ]; then
        zip=$(realpath "$PACOTE"); h=$(sha256sum "$zip" | cut -d' ' -f1)
        if [ "$h" != "$MOTOR_SHA" ]; then
            [ -f "$zip.sha256" ] && [ "$(cut -d' ' -f1 "$zip.sha256" | tr A-F a-f)" = "$h" ] || falha "o SHA-256 do pacote não confere ($h; esperado $MOTOR_SHA)"
            msg "AVISO: esse pacote não é o $MOTOR_NOME publicado; conferido pelo .sha256 ao lado"
        fi
    else
        zip=$DL/$MOTOR_NOME.zip
        if confere "$MOTOR_SHA" "$zip"; then ok=1; fi
        for u in $MOTOR_URLS; do
            [ $ok = 1 ] && break
            msg "baixando o motor ($MOTOR_NOME) de $u"
            baixar_ferr "$u" "$zip" "$MOTOR_SHA" && ok=1 || msg "não veio de $u"
        done
        [ $ok = 1 ] || falha "não consegui baixar o motor ($MOTOR_NOME). Confira a internet e gere de novo."
    fi
    echo "SHA-256 do motor: $(sha256sum "$zip" | cut -d' ' -f1)" >> "$LOG"
    # abre numa pasta à parte e só então põe no lugar (um pacote aberto pela metade nunca fica como bom)
    local abre=$R/motor/_abrindo
    rm -rf "$abre"; mkdir -p "$abre"
    extrair_zip "$zip" "$abre" || falha "o motor baixou inteiro (conferido), mas não foi extraído (confira o espaço livre)"
    local a
    for a in VERSAO.txt bin/otx_tradutor.exe bin/otx_ferramentas.exe cmake/CMakeLists.txt ferramentas/hle_fora.txt \
             include/ps2xRuntime/ps2_call_list.h lib/avx2/ps2_runtime.lib lib/sse4/ps2_runtime.lib; do
        [ -f "$abre/$MOTOR_NOME/$a" ] || falha "o pacote do motor está incompleto (falta $a)"
    done
    find "$R/motor" -mindepth 1 -maxdepth 1 -type d ! -name _abrindo -exec rm -rf {} +
    mv "$abre/$MOTOR_NOME" "$PAC" && rm -rf "$abre"
    [ -n "$PACOTE" ] || rm -f "$zip"
    head -1 "$PAC/VERSAO.txt" >> "$LOG"
}
etapa 3_motor motor
[ -f "$PAC/bin/otx_tradutor.exe" ] || { rm -f "$OUT/3_motor.ok"; falha "o motor não está em $PAC: gere de novo"; }

# ---------------------------------------------------------------------------- 2. disco
sha1_de() { sha1sum "$1" | cut -d' ' -f1; }
disco() {
    local tam h
    tam=$(stat -c %s "$ISO")
    [ "$tam" -ge 104857600 ] || falha "a ISO tem só $((tam / 1048576)) MB: arquivo incompleto ou não é a ISO do jogo"
    msg "conferindo a ISO ($((tam / 1073741824)) GB)"
    h=$(sha1_de "$ISO"); echo "SHA-1 da ISO: $h" >> "$LOG"
    local conhecidos="$J_ISO_SHA1" x k s n outra antes=$EDICAO tentadas="|${EDICAO:-@base}|"
    for x in $EDICOES; do
        conhecidos="$conhecidos $(python3 -c 'import json,sys; v=json.load(open(sys.argv[1],encoding="utf-8")).get("iso_sha1") or []; print(" ".join([v] if isinstance(v,str) else v))' "$R/jogo/${x#*=}/jogo.json")"
    done
    case " $conhecidos " in *" $h "*) ;; *) msg "AVISO: a ISO não é a cópia testada (SHA-1 $h). Vou conferir o executável do jogo." ;; esac
    msg 'extraindo os arquivos do disco para trabalho/disc'
    mkdir -p "$T/disc"
    while :; do
        echo "> extrai_iso --elf $J_ELF" >> "$LOG"
        if "$WINE" "$PAC/bin/otx_ferramentas.exe" extrai_iso "$(z "$ISO")" "$(z "$T/disc")" --elf "$J_ELF" > "$T/extrai.out" 2>&1; then
            cat "$T/extrai.out" >> "$LOG"; break
        fi
        cat "$T/extrai.out" >> "$LOG"
        # 02/12 (report 1565): a ISO tem o executável de outra edição que o port aceita: segue com ela
        outra=-
        for s in $(grep -a -o 'a ISO tem .*' "$T/extrai.out" | head -1 | tr -d '\r' | sed 's/^a ISO tem //; s/,/ /g'); do
            n=$(echo "${s%;*}" | tr a-z A-Z)
            for x in "@base=$J_BASE_ELF" $(for k in $EDICOES; do echo "${k%%=*}=${k%%=*}"; done); do
                k=${x%%=*}; [ "$(echo "${x#*=}" | tr a-z A-Z)" = "$n" ] || continue
                case "$tentadas" in *"|$k|"*) ;; *) outra=$k ;; esac
            done
        done
        if [ "$outra" != - ]; then
            tentadas="$tentadas$outra|"; [ "$outra" = @base ] && outra=''
            usar_edicao "$outra"
            msg "a ISO é a edição $J_SERIAL ($J_VERSAO) / disc edition / edición del disco: $J_SERIAL"
            # outra edição: os arquivos dela podem ter o mesmo tamanho dos extraídos antes (o extrai_iso pularia)
            [ "$EDICAO" != "$antes" ] && { rm -rf "$T/disc"; mkdir -p "$T/disc"; }
            continue
        fi
        # report 1664: imagem sem nenhum executável na raiz (ex.: o disco bônus)
        grep -aq 'de PS2 na raiz)' "$T/extrai.out" && falha "esta ISO não tem o jogo (nenhum executável de PS2 nela). Pode ser o disco bônus: use a ISO do disco principal do $J_NOME ($J_SERIAL).
  This ISO does not contain the game (no PS2 executable in it). It may be the bonus disc: use the main disc of $J_NOME ($J_SERIAL).
  Esta ISO no contiene el juego (no tiene ningún ejecutable de PS2). Puede ser el disco extra: usa el disco principal de $J_NOME ($J_SERIAL)."
        tr -d '\r' < "$T/extrai.out" | grep -av '^\s*$' | tail -12 | sed 's/^/[gerar]   /'
        falha "otx_ferramentas.exe falhou (veja $LOG)"
    done
    [ -f "$ELF" ] || falha "o executável $J_ELF não está nessa ISO. Escolha a ISO do $J_NOME, versão $J_VERSAO."
    h=$(sha1_de "$ELF")
    case " $J_ELF_SHA1 " in *" $h "*) ;; *)
        # o extrai_iso pula arquivo que já existe com o mesmo tamanho: um executável estragado de uma extração interrompida
        # ficaria; extrai de novo
        msg 'o executável extraído não confere: extraindo ele de novo'
        rm -f "$ELF"; ferr extrai_iso "$(z "$ISO")" "$(z "$T/disc")" --elf "$J_ELF"; h=$(sha1_de "$ELF") ;;
    esac
    case " $J_ELF_SHA1 " in *" $h "*) ;; *)
        falha "o executável do jogo não é o da versão suportada ($J_SERIAL, $J_VERSAO): outra edição, cópia com patch/tradução ou outra tiragem do disco. / The game executable is not the supported version. / El ejecutable del juego no es la versión admitida. (SHA-1 $h)" ;;
    esac
    printf '%s' "$ISO" > "$ISO_TXT"
    printf '%s' "$EDICAO" > "$EDICAO_TXT"
    [ "$EDICAO" = "$ED_GRAVADA" ] || tira_marcas 4_
}
# report 1671: disco marcado como extraído, mas sem o executável do jogo: extrai de novo, e o port deixa de constar como pronto
if [ -f "$OUT/2_disco.ok" ] && [ ! -f "$ELF" ]; then
    msg "faltam os arquivos do disco ($J_ELF): extraindo de novo / disc files are missing: extracting again / faltan los archivos del disco: extrayendo de nuevo"
    rm -f "$OUT/2_disco.ok" "$OUT/7_jogar.ok"
fi
etapa 2_disco disco

# ---------------------------------------------------------------------------- 4. tradução
RUNNER=$C/src/runner
HLE=$T/hle.txt
# ELF estendido (jogo.json "elf_estendido", ex.: Tekken 5): o executável do disco é só um carregador e o código fica
# comprimido num arquivo do disco; descomprime as entradas e as põe no ELF (cópia em trabalho/traduzir/<elf>.ext), com o
# SHA-1 conferido. Sem "elf_estendido", é o ELF do disco. Escreve o caminho em ELF_BASE.
elf_estendido() {
    ELF_BASE=$ELF
    [ -n "$J_ELF_ESTENDIDO" ] || return 0
    local saida=$T/traduzir/$J_ELF.ext esp arq
    esp=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["sha1"])' "$J_ELF_ESTENDIDO")
    if [ -f "$saida" ] && [ "$(sha1_de "$saida")" = "$esp" ]; then ELF_BASE=$saida; return 0; fi
    arq=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["arquivo"])' "$J_ELF_ESTENDIDO")
    [ -f "$T/disc/$arq" ] || falha "falta $arq no disco extraído ($T/disc): gere de novo desde a ISO (--de 2_disco)"
    msg "descomprimindo o código do jogo ($arq) / unpacking the game code / descomprimiendo el código del juego"
    mkdir -p "$T/traduzir"
    python3 - "$ELF" "$T/disc/$arq" "$saida" "$J_ELF_ESTENDIDO" >> "$LOG" 2>&1 <<'EOF' || { rm -f "$saida"; falha "não deu para descomprimir o código de $arq (veja $LOG)"; }
import json, struct, sys
elf = open(sys.argv[1], 'rb').read(); ee = json.loads(sys.argv[4])
def descomprime(d):
    # LZ do Tekken 5 (FUN_00d06010 do SLUS_210.59): byte de flags com bit sentinela; bit 1 = literal; bit 0 = par
    # (hi, lo): distância = v & 0x7FF (0 -> 0x800), tamanho = (v >> 11) & 31 (0 -> 32); flags 0 encerra
    o = bytearray(); i = 0; flag = d[i]; i += 1
    while flag != 0:
        if flag < 2: flag = d[i]; i += 1; continue
        while True:
            if flag & 1: o.append(d[i]); i += 1
            else:
                v = (d[i] << 8) | d[i + 1]; i += 2
                dist = (v & 0x7FF) or 0x800; n = ((v >> 11) & 31) or 32
                p = len(o) - dist
                for k in range(n): o.append(o[p + k])
            flag >>= 1
            if flag < 2: break
        flag = d[i]; i += 1
    return bytes(o)
U = lambda b, o: struct.unpack_from('<I', b, o)[0]
ents = [int(e['entrada']) for e in ee['entradas']]; ends = [int(str(e['endereco']), 16) for e in ee['entradas']]
dados = []
with open(sys.argv[2], 'rb') as f:
    cab = f.read(0x800)
    for k in ents:
        off, tam = U(cab, 4 + 8 * k), U(cab, 8 + 8 * k)
        f.seek(off); c = f.read(tam)
        if len(c) != tam: sys.exit(f'entrada {k} curta')
        dados.append(descomprime(c))
b = bytearray(elf)
phoff = U(elf, 0x1C); phnum, = struct.unpack_from('<H', elf, 0x2C)
if struct.unpack_from('<H', elf, 0x2A)[0] != 32: sys.exit('cabeçalho de programa inesperado')
primeiro = min([U(elf, phoff + 32 * i + 4) for i in range(phnum) if U(elf, phoff + 32 * i) == 1] or [2**32 - 1])
def anexa(blob):
    while len(b) % 0x80: b.append(0)
    o = len(b); b.extend(blob); return o
feitos = [False] * len(ents)
# primeiro as entradas que caem num PT_LOAD que o ELF já reserva (bss): ele passa a ter dados
for i in range(phnum):
    p = phoff + 32 * i
    if U(elf, p) != 1: continue
    for k in range(len(ents)):
        if feitos[k] or U(elf, p + 8) != ends[k]: continue
        if len(dados[k]) > U(elf, p + 20): sys.exit('entrada maior que o segmento')
        o = anexa(dados[k])
        struct.pack_into('<I', b, p + 4, o); struct.pack_into('<I', b, p + 16, len(dados[k])); struct.pack_into('<I', b, p + 24, U(elf, p + 24) | 5)
        feitos[k] = True
# as outras ganham um cabeçalho novo
for k in range(len(ents)):
    if feitos[k]: continue
    if phoff + 32 * (phnum + 1) > primeiro: sys.exit('sem espaço para mais um cabeçalho de programa')
    o = anexa(dados[k]); p = phoff + 32 * phnum
    struct.pack_into('<8I', b, p, 1, o, ends[k], ends[k], len(dados[k]), len(dados[k]), 7, 0x80)
    phnum += 1; struct.pack_into('<H', b, 0x2C, phnum)
open(sys.argv[3], 'wb').write(b)
EOF
    local h; h=$(sha1_de "$saida")
    if [ "$h" != "$esp" ]; then
        rm -f "$saida"
        falha "o código descomprimido de $arq não é o esperado (SHA-1 $h): ISO de outra versão ou danificada"
    fi
    echo "ELF estendido: $saida ($h)" >> "$LOG"
    ELF_BASE=$saida
}
traduzir() {
    mkdir -p "$C"; rm -rf "$RUNNER"; mkdir -p "$RUNNER"
    cp "$PAC/cmake/CMakeLists.txt" "$C/CMakeLists.txt"
    elf_estendido   # o do disco ou o estendido (código descomprimido)
    local elfT=$ELF_BASE rem=$JD/remendos.txt g=$T/gerado extras=$JD/entradas_extra.txt
    if [ -f "$rem" ]; then
        # remendos.txt do jogo ("<endereço hex> <instrução hex>  # comentário"): instruções trocadas só no código traduzido,
        # numa cópia do executável (o do disco fica como está)
        elfT=$T/traduzir/$J_ELF; mkdir -p "$T/traduzir"
        python3 - "$ELF_BASE" "$elfT" "$rem" >> "$LOG" 2>&1 <<'EOF' || falha 'remendo fora do executável (jogo/remendos.txt)'
import struct, sys
b = bytearray(open(sys.argv[1], 'rb').read())
phoff, = struct.unpack_from('<I', b, 0x1C); phtam, phnum = struct.unpack_from('<HH', b, 0x2A)
n = 0
for linha in open(sys.argv[3], encoding='utf-8'):
    l = linha.split('#')[0].strip()
    if not l: continue
    c = l.split(); end, val = int(c[0], 16), int(c[1], 16); pos = -1
    for i in range(phnum):
        ph = phoff + i * phtam
        tipo, off, va = struct.unpack_from('<III', b, ph); tam, = struct.unpack_from('<I', b, ph + 16)
        if tipo == 1 and va <= end and end + 4 <= va + tam: pos = off + (end - va); break
    if pos < 0: sys.exit(f'remendo fora do executável: {end:08X}')
    struct.pack_into('<I', b, pos, val); n += 1
open(sys.argv[2], 'wb').write(b)
print(f'{n} remendos de instrução (jogo/remendos.txt)')
EOF
    fi
    msg 'mapa das funções do sistema (HLE)'
    ferr mapa_hle_proprio "$(z "$JD")" "$(z "$HLE")" --elf "$(z "$ELF_BASE")" --lista "$(z "$PAC/include/ps2xRuntime/ps2_call_list.h")" --fora "$(z "$PAC/ferramentas/hle_fora.txt")"
    rm -rf "$g"; mkdir -p "$g"
    [ -f "$extras" ] && extras=$(z "$extras") || extras=-
    msg 'traduzindo o código do jogo (alguns minutos)'
    ferr limpa_csv "$(z "$JD/ghidra_funcoes.csv")" "$(z "$T/funcoes.csv")"
    ex "$WINE" "$PAC/bin/otx_tradutor.exe" "$(z "$elfT")" "$(z "$T/funcoes.csv")" "$extras" "$(z "$g")" 400 --hle "$(z "$HLE")"
    cp -r "$g"/. "$RUNNER"/
    cp "$PAC"/include/abi/*.h "$RUNNER"/
    # o código gerado fala com o runtime pela ABI atual do motor
    python3 - "$RUNNER/otx_jogo.h" <<'EOF' || falha 'otx_jogo.h não saiu da tradução'
import sys
p = sys.argv[1]; t = open(p, 'rb').read()
open(p, 'wb').write(t.replace(b'#include "otx_abi.h"', b'#define OTX_ABI_RUNTIME_ATUAL\n#include "otx_abi.h"'))
EOF
    msg 'tabela de funções'
    ferr tabela_propria "$(z "$RUNNER/otx_jogo_tabela.cpp")" "$(z "$RUNNER/register_functions.cpp")" "$(z "$JD")" --elf "$(z "$ELF_BASE")" --hle "$(z "$HLE")"
    rm -f "$RUNNER/otx_jogo_tabela.cpp"; rm -rf "$g"
    echo "$(ls "$RUNNER" | wc -l) arquivos em codigo/src/runner" >> "$LOG"
}
etapa 4_traduzir traduzir

# ---------------------------------------------------------------------------- 5. VU1 (geometria)
# Os microprogramas do VU1 ficam dentro do executável do jogo; a receita (jogo/vu1_receita.json) diz onde. Sem receita
# ou se algo falhar, o VU1 fica no interpretador: o jogo roda igual, só que bem mais devagar.
vu1() {
    local vu=$C/src/vu dv=$T/vu1 rec=$JD/vu1_receita.json ok=0
    rm -rf "$vu" "$dv"; mkdir -p "$vu"
    if [ -f "$rec" ]; then
        elf_estendido   # o microcódigo pode estar no código descomprimido (Tekken 5)
        if "$WINE" "$PAC/bin/otx_ferramentas.exe" extrai_vu1 extrai "$(z "$rec")" "$(z "$ELF_BASE")" "$(z "$dv")" >> "$LOG" 2>&1; then ok=1
        else msg 'AVISO: não deu para montar o VU1 nativo; a geometria fica no interpretador (mais lento)'; fi
    fi
    if [ $ok = 0 ]; then mkdir -p "$dv"; : > "$dv/inicios.txt"; : > "$dv/extras.txt"; fi
    # programas mais executados: as operações de ponto flutuante em linha (compila mais devagar, roda mais rápido)
    [ -n "$J_VU1_QUENTES" ] && export PS2X_VU1_QUENTES=$J_VU1_QUENTES
    msg 'traduzindo os microprogramas do VU1'
    ferr vu1_tradutor "$(z "$vu/vu1_programas.cpp")" "$(z "$dv")" --extras "$(z "$dv/extras.txt")"
}
etapa 5_vu1 vu1

# ---------------------------------------------------------------------------- 6. compilar
# bibliotecas do motor com AVX2 só se a CPU tiver (o código traduzido fica mais rápido com ele); senão as SSE4
if [ -z "$VARIANTE" ]; then grep -qw avx2 /proc/cpuinfo && VARIANTE=avx2 || VARIANTE=sse4; fi
if [ -z "$JOBS" ]; then
    # cada pedaço do código traduzido usa de 1 a 3 GB de memória para compilar
    livre=$(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo)
    JOBS=$(( livre / 3 )); [ "$JOBS" -lt 1 ] && JOBS=1; [ "$JOBS" -gt "$(nproc)" ] && JOBS=$(nproc)
fi
BJ=$C/out/jogo
compilar() {
    local lanc=$F/lanca_linux_ps2.exe ico=$R/jogo/icone.ico cfg=()
    # o lançador roda da pasta das ferramentas (no $HOME): a do port pode estar num disco montado sem execução (cartão
    # SD, HD externo NTFS/exFAT), e o ninja não conseguiria rodá-lo de lá
    [ -f "$R/scripts/linux/lanca_linux.exe" ] || falha "falta scripts/linux/lanca_linux.exe (o port está incompleto: baixe de novo)"
    cp "$R/scripts/linux/lanca_linux.exe" "$lanc.tmp" && chmod +x "$lanc.tmp" && mv -f "$lanc.tmp" "$lanc" || falha "não deu para pôr o lançador em $F"
    msg "compilando o jogo ($JOBS compilações em paralelo, motor $VARIANTE; de 10 a 60 min)"
    # pasta do port copiada de outro lugar depois de compilar: o cache do CMake guarda a pasta antiga
    if [ -f "$BJ/CMakeCache.txt" ] && ! grep -qF "CMAKE_HOME_DIRECTORY:INTERNAL=$C" "$BJ/CMakeCache.txt"; then
        msg 'a compilação anterior foi feita em outra pasta: apagando-a para compilar aqui'; rm -rf "$BJ"
    fi
    [ -f "$ico" ] && cfg+=("-DOTX_ICONE=$ico")
    # bibliotecas que as .lib do motor pedem com maiúsculas (#pragma comment) e o xwin não criou com essa grafia: no
    # Linux o nome diferencia ("could not open 'Cabinet.lib'", motor até 0.1.37)
    local um=$F/winsdk/sdk/lib/um/x86_64 n
    for n in Cabinet.lib; do
        [ -e "$um/$n" ] || ln -sf "$(echo "$n" | tr 'A-Z' 'a-z')" "$um/$n" 2>/dev/null || cp "$um/$(echo "$n" | tr 'A-Z' 'a-z')" "$um/$n"
    done
    export TMPDIR=$R/out/tmp; mkdir -p "$TMPDIR"
    # a libxml2/ICU do libextra só para o build (o lld-link quer; o wine das outras etapas não deve ver)
    LD_LIBRARY_PATH="$F/libextra${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ex "$F/cmake/bin/cmake" -S "$C" -B "$BJ" -G Ninja "-DCMAKE_MAKE_PROGRAM=$F/ninja" \
        "-DCMAKE_TOOLCHAIN_FILE=$R/scripts/linux/windows-xwin.cmake" "-DOTX_PACOTE=$PAC" "-DOTX_VARIANTE=$VARIANTE" \
        "-DPS2X_VU1_LANCADOR=$lanc" "${cfg[@]}"
    LD_LIBRARY_PATH="$F/libextra${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ex "$F/cmake/bin/cmake" --build "$BJ" --target ps2EntryRunner --parallel "$JOBS"
    [ -f "$BJ/ps2xRuntime/ps2EntryRunner.exe" ] || falha "o executável não foi gerado (veja $LOG)"
}
etapa 6_compilar compilar

# ---------------------------------------------------------------------------- 7. jogar.sh (pelo Proton)
jogar() {
    [ -f "$BJ/ps2xRuntime/ps2EntryRunner.exe" ] || falha 'o executável não foi gerado (rode com --de 6_compilar)'
    if [ -z "${OTX_WINE:-}" ] && ! wine_do_proton "$WINE"; then
        falha "o jogo roda pelo Proton e só achei o wine do sistema ($WINE). Instale o GE-Proton (testado: GE-Proton 11), abra a Steam uma vez e gere de novo (ou aponte OTX_WINE para um wine)."
    fi
    cp "$BJ/ps2xRuntime/ps2EntryRunner.exe" "$BIN/$J_EXE"
    cp "$BJ"/ps2xRuntime/*.dll "$BIN"/ 2>/dev/null
    # variáveis do jogo (jogo.json "ambiente") ao lado do exe: o runtime lê ao abrir, sem passar por cima das que já vierem
    { echo '# gerado pelo gerar.sh a partir do jogo/jogo.json ("ambiente"): NOME=valor'; [ -n "$J_AMBIENTE" ] && printf '%s\n' "$J_AMBIENTE"; } > "$BIN/ambiente.txt"
    # a raiz do disco no jogar.sh, relativa à pasta do port (\$R/trabalho/disc[/cd_root])
    local raiz='$R/trabalho/disc'; [ -n "$J_CD_ROOT" ] && raiz="\$R/trabalho/disc/$J_CD_ROOT"
    local amb='' l
    # cada variável só se o jogador não a definiu; o valor com printf %q (aspas e $ não quebram o jogar.sh)
    while IFS= read -r l; do
        [ -n "$l" ] || continue
        amb+="[ -n \"\${${l%%=*}+x}\" ] || export ${l%%=*}=$(printf '%q' "${l#*=}")"$'\n'
    done <<< "$J_AMBIENTE"
    cat > "$R/jogar.sh" <<EOF
#!/bin/bash
# Gerado pelo scripts/linux/gerar.sh: abre $J_NOME pelo Proton/wine com a ISO da geração (trabalho/iso.txt).
# O prefixo é criado uma vez pelo script do Proton; o jogo roda pelo wine dele com esse prefixo. O motor desenha em
# OpenGL (o wine passa para o OpenGL do sistema): não precisa de DXVK nem de vkd3d.
R=\$(cd "\$(dirname "\$0")" && pwd)
W=\${OTX_WINE:-$WINE}
P=\$(dirname "\$(dirname "\$(dirname "\$W")")")/proton
z() { echo "Z:\$(echo "\$1" | tr / '\\\\')"; }
ISO=\$(head -1 "\$R/trabalho/iso.txt")
[ -f "\$ISO" ] || { echo "A ISO não está mais em \$ISO. Rode o gerar de novo com --de 2_disco."; exit 1; }
[ -f "\$R/trabalho/disc/$J_ELF" ] || { echo "Faltam os arquivos do disco em trabalho/disc. Rode o gerar de novo. / Disc files are missing: run gerar again. / Faltan los archivos del disco: ejecuta gerar de nuevo."; exit 1; }
export STEAM_COMPAT_DATA_PATH=\${OTX_COMPAT:-\$R/out/proton} STEAM_COMPAT_CLIENT_INSTALL_PATH=\${STEAM_COMPAT_CLIENT_INSTALL_PATH:-\$HOME/.local/share/Steam}
mkdir -p "\$STEAM_COMPAT_DATA_PATH" "\$R/out" "\$R/estados"
# o prefixo é refeito pelo script do Proton na 1ª vez e quando o Proton muda de versão (o Experimental se atualiza na
# mesma pasta): a versão usada fica em otx_proton
V=\$(cat "\$(dirname "\$P")/version" 2>/dev/null)
if [ -x "\$P" ] && { [ ! -d "\$STEAM_COMPAT_DATA_PATH/pfx/drive_c" ] || [ "\$(cat "\$STEAM_COMPAT_DATA_PATH/otx_proton" 2>/dev/null)" != "\$V" ]; }; then
    "\$P" run cmd.exe /c exit >/dev/null 2>&1 && echo "\$V" > "\$STEAM_COMPAT_DATA_PATH/otx_proton"
fi
if [ -d "\$STEAM_COMPAT_DATA_PATH/pfx/drive_c" ]; then export WINEPREFIX=\$STEAM_COMPAT_DATA_PATH/pfx; else export WINEPREFIX=\$R/out/wineprefix; fi
export WINEDEBUG=\${WINEDEBUG:--all}
export PS2X_CD_IMAGE=\$(z "\$ISO") PS2X_CD_ROOT=\$(z "$raiz")
${amb}cd "$raiz" && exec "\$W" "\$R/bin/$J_EXE" "\$(z "\$R/trabalho/disc/$J_ELF")" > "\$R/out/jogo.log" 2>&1
EOF
    chmod +x "$R/jogar.sh"
}
# o jogar.sh guarda o wine com que foi feito: com outro wine achado agora (um Proton instalado depois), ele se refaz
grep -qF "W=\${OTX_WINE:-$WINE}" "$R/jogar.sh" 2>/dev/null || rm -f "$OUT/7_jogar.ok"
# jogar.sh de antes do refazer do prefixo por versão do Proton: refaz
grep -qF otx_proton "$R/jogar.sh" 2>/dev/null || rm -f "$OUT/7_jogar.ok"
etapa 7_jogar jogar
msg "pronto. Para jogar: $R/jogar.sh  (log em out/jogo.log; estados em estados/)"
