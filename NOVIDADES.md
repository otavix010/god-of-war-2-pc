# Novidades do port

O Otavix Launcher mostra este arquivo na página "Novidades" do jogo. Cada atualização tem um título
"## <data> · <versão>" e o texto em português (### pt), inglês (### en) e espanhol (### es). As mais novas ficam em cima.

## 28/12/2026 · 0.1.41
### pt
- **Gerador:** a conferência do CMake e do Ninja não acusa mais defeito numa instalação boa quando a pasta tem letras que o Windows não consegue mostrar no console.
### en
- **Generator:** the CMake and Ninja check no longer reports a fault in a good installation when its folder has letters that Windows cannot show in the console.
### es
- **Generador:** la comprobación de CMake y Ninja ya no señala un fallo en una instalación correcta cuando su carpeta tiene letras que Windows no puede mostrar en la consola.

## 28/12/2026 · 0.1.40
### pt
- **Gerador:** antes de começar e antes de compilar, confere se o CMake e o Ninja do Visual Studio Build Tools abrem de verdade. Se não abrirem, tenta usá-los direto da pasta do Visual Studio; se ainda assim não der, para com um aviso que explica como reparar a instalação.
- **Edição europeia:** o ícone do jogo volta a usar a capa.
### en
- **Generator:** before starting and before compiling, it now checks that CMake and Ninja from Visual Studio Build Tools really run. If they do not, it tries them straight from the Visual Studio folder; if that fails too, it stops with a message explaining how to repair the installation.
- **European edition:** the game icon uses the cover art again.
### es
- **Generador:** antes de empezar y antes de compilar, comprueba que CMake y Ninja de Visual Studio Build Tools se abren de verdad. Si no se abren, intenta usarlos directamente desde la carpeta de Visual Studio; si tampoco funciona, se detiene con un aviso que explica cómo reparar la instalación.
- **Edición europea:** el icono del juego vuelve a usar la carátula.

## 25/12/2026 · 0.1.39
### pt
- **Save state:** um pedido feito durante um vídeo lento agora é recusado, com aviso na tela; antes podia gravar um estado que ficava parado ao ser carregado.
- **Save state:** os estados salvos nas versões anteriores não carregam nesta: crie um novo depois de atualizar. O salvamento do próprio jogo continua valendo.
### en
- **Save states:** a save requested during a slow video is now refused, with an on-screen notice; it could previously store a state that froze when loaded.
- **Save states:** states saved in earlier versions do not load in this one: create a new one after updating. The game's own saves still work.
### es
- **Estados guardados:** si pides guardar durante un vídeo lento, ahora se rechaza con un aviso en pantalla; antes podía guardarse un estado que se quedaba parado al cargarlo.
- **Estados guardados:** los estados guardados en versiones anteriores no cargan en esta: crea uno nuevo después de actualizar. Las partidas guardadas del propio juego siguen sirviendo.

## 24/12/2026 · 0.1.38
### pt
- **Gerador:** quando falta o Visual Studio Build Tools ou o Windows SDK, a mensagem do gerador agora aparece em português, inglês e espanhol.
### en
- **Generator:** when Visual Studio Build Tools or the Windows SDK is missing, the generator message now appears in Portuguese, English and Spanish.
### es
- **Generador:** cuando falta Visual Studio Build Tools o el Windows SDK, el mensaje del generador ahora aparece en portugués, inglés y español.

## 22/12/2026 · 0.1.37
### pt
- **Windows:** a versão europeia (SCES-54206) agora abre pelo Otavix Launcher (a partir da versão 1.0.147 do launcher).
- **Gerador:** nas compilações longas, o aviso "ainda compilando" passa a mostrar o uso de processador e de memória do compilador e a memória livre do PC (no Windows).
- **Gerador:** ao escolher uma ISO que não tem o jogo (como o disco bônus), a mensagem agora explica o que houve e qual disco usar.
- **Gerador:** se o executável do jogo sumir da pasta do disco extraído, o gerador percebe e extrai o disco de novo.
- **Linux:** as ferramentas de compilação que não estiverem mais na pasta pessoal são refeitas na mesma tentativa.
### en
- **Windows:** the European version (SCES-54206) now opens from the Otavix Launcher (launcher version 1.0.147 or later).
- **Generator:** during long compilations, the "still compiling" notice now shows the compiler's processor and memory use and the PC's free memory (on Windows).
- **Generator:** when the chosen ISO does not contain the game (such as the bonus disc), the message now explains what happened and which disc to use.
- **Generator:** if the game's executable goes missing from the extracted disc folder, the generator notices and extracts the disc again.
- **Linux:** build tools no longer present in the home folder are set up again in the same attempt.
### es
- **Windows:** la versión europea (SCES-54206) ahora se abre desde el Otavix Launcher (a partir de la versión 1.0.147 del launcher).
- **Generador:** en las compilaciones largas, el aviso "todavía compilando" ahora muestra el uso de procesador y de memoria del compilador y la memoria libre del PC (en Windows).
- **Generador:** al elegir una ISO que no contiene el juego (como el disco extra), el mensaje ahora explica qué pasó y qué disco usar.
- **Generador:** si el ejecutable del juego desaparece de la carpeta del disco extraído, el generador lo detecta y extrae el disco de nuevo.
- **Linux:** las herramientas de compilación que ya no estén en la carpeta personal se vuelven a preparar en el mismo intento.

## 13/12/2026 · 0.1.36
### pt
- **Motor PS2 0.1.46:** o relógio dos temporizadores do console deixa de perder tiques quando o PC compensa um atraso, e o gerador de números aleatórios do processador vetorial (VU0) passa a ser um só para o jogo todo, como no console (antes cada thread tinha o seu). Neste jogo, nos testes (Windows e Linux), salvar e carregar seguem funcionando e o jogo segue igual.
### en
- **PS2 engine 0.1.46:** the console timers no longer drop ticks when the PC catches up after a delay, and the vector unit (VU0) random number generator is now a single one for the whole game, as on the console (each thread used to have its own). In this game, in testing (Windows and Linux), saving and loading still work and the game behaves the same.
### es
- **Motor PS2 0.1.46:** los temporizadores de la consola ya no pierden tics cuando el PC recupera un retraso, y el generador de números aleatorios del procesador vectorial (VU0) pasa a ser uno solo para todo el juego, como en la consola (antes cada hilo tenía el suyo). En este juego, en las pruebas (Windows y Linux), guardar y cargar siguen funcionando y el juego sigue igual.

## 13/12/2026 · 0.1.35
### pt
- **Motor PS2 0.1.45:** o motor passa a ler o processador de geometria (VU1) também de arquivos do disco, lê imagens da parte gráfica pelo canal de vídeo sem travar e corrige a leitura de arquivos do disco. Neste jogo, nos testes (Windows e Linux), salvar e carregar seguem funcionando e o jogo segue igual.
### en
- **PS2 engine 0.1.45:** the engine can now read the geometry processor (VU1) code from the disc's files too, reads images back from the graphics chip through the video channel without stalling, and fixes reading files from the disc. In this game, in testing (Windows and Linux), saving and loading still work and the game behaves the same.
### es
- **Motor PS2 0.1.45:** el motor ahora también lee el código del procesador de geometría (VU1) de los archivos del disco, lee imágenes de la parte gráfica por el canal de vídeo sin trabarse y corrige la lectura de archivos del disco. En este juego, en las pruebas (Windows y Linux), guardar y cargar siguen funcionando y el juego sigue igual.

## 08/12/2026 · 0.1.34
### pt
- **Motor PS2 0.1.43:** o motor ganha o que o Onimusha 3 precisou para rodar: blocos de código que o jogo carrega do disco, correções no processador de entrada e saída (IOP), na comunicação com ele (SIF), nos vídeos (IPU/MPEG) e nas transferências de memória (DMA). Neste jogo, nos testes (Windows e Linux), salvar e carregar seguem funcionando e o jogo segue igual.
### en
- **PS2 engine 0.1.43:** the engine gains what Onimusha 3 needed to run: code blocks the game loads from the disc, and fixes to the input/output processor (IOP), its communication channel (SIF), video playback (IPU/MPEG) and memory transfers (DMA). In this game, in testing (Windows and Linux), saving and loading still work and the game behaves the same.
### es
- **Motor PS2 0.1.43:** el motor gana lo que Onimusha 3 necesitó para funcionar: bloques de código que el juego carga del disco, y correcciones en el procesador de entrada y salida (IOP), en su comunicación (SIF), en los videos (IPU/MPEG) y en las transferencias de memoria (DMA). En este juego, en las pruebas (Windows y Linux), guardar y cargar siguen funcionando y el juego sigue igual.

## 07/12/2026 · 0.1.33
### pt
- **Motor PS2 0.1.42:** o motor ganha um ajuste do relógio que garante ao jogo uma parte mínima de cada quadro quando o PC não dá conta; ele corrigiu o Ghost Rider, que podia ficar parado na tela de carregamento. Neste jogo o ajuste fica desligado; nos testes (Windows e Linux), ele segue igual.
### en
- **PS2 engine 0.1.42:** the engine gains a clock setting that guarantees the game a minimum share of each frame when the PC cannot keep up; it fixed Ghost Rider, which could stay stuck on the loading screen. In this game the setting stays off; in testing (Windows and Linux), it behaves the same.
### es
- **Motor PS2 0.1.42:** el motor gana un ajuste del reloj que le garantiza al juego una parte mínima de cada cuadro cuando el PC no da abasto; corrigió Ghost Rider, que podía quedarse detenido en la pantalla de carga. En este juego el ajuste queda desactivado; en las pruebas (Windows y Linux), sigue igual.

## 06/12/2026 · 0.1.32
### pt
- **Motor PS2 0.1.41:** o motor ganha funções novas usadas pelo Dirge of Cerberus (módulos carregados pelo próprio IOP, o modo MFIFO do DMA e a leitura de imagens do GS pela VIF1) e passa a gravar o registrador de erros da VIF1. Nos testes, este jogo segue igual.
- **Gerador:** com o Visual Studio em português, um código traduzido de novo podia ir para o executável com a versão antiga; agora o gerador recompila o jogo nesse caso.
### en
- **PS2 engine 0.1.41:** the engine gains new features used by Dirge of Cerberus (modules loaded by the IOP itself, the DMA MFIFO mode and reading GS images through VIF1) and now stores the VIF1 error register. In testing, this game behaves the same.
- **Generator:** with Visual Studio in Portuguese, retranslated code could end up in the executable as the old version; the generator now rebuilds the game in that case.
### es
- **Motor PS2 0.1.41:** el motor gana funciones nuevas usadas por Dirge of Cerberus (módulos cargados por el propio IOP, el modo MFIFO del DMA y la lectura de imágenes del GS por la VIF1) y ahora guarda el registro de errores de la VIF1. En las pruebas, este juego sigue igual.
- **Generador:** con Visual Studio en portugués, el código traducido de nuevo podía quedar en el ejecutable con la versión antigua; ahora el generador recompila el juego en ese caso.

## 06/12/2026 · 0.1.31
### pt
- **Motor PS2 0.1.40:** corrige duas falhas do motor achadas no Drakengard e no Drakengard 2: a cópia entre o scratchpad e a memória da VU0 não acontecia (o mundo 3D saía em triângulos lisos), e o VIF lia os dados errado quando o jogo nunca configura o ciclo de desempacotamento. Nos testes, este jogo segue igual.
- **Linux (beta):** o gerador recomenda o GE-Proton (testado: GE-Proton 11), como o README.
### en
- **PS2 engine 0.1.40:** fixes two engine bugs found in Drakengard and Drakengard 2: copies between the scratchpad and VU0 memory did not happen (the 3D world came out as flat triangles), and the VIF misread data when a game never sets the unpack cycle. In testing, this game behaves the same.
- **Linux (beta):** the generator recommends GE-Proton (tested: GE-Proton 11), like the README.
### es
- **Motor PS2 0.1.40:** corrige dos fallos del motor encontrados en Drakengard y Drakengard 2: la copia entre el scratchpad y la memoria de la VU0 no ocurría (el mundo 3D salía en triángulos lisos), y el VIF leía mal los datos cuando el juego nunca configura el ciclo de desempaquetado. En las pruebas, este juego sigue igual.
- **Linux (beta):** el generador recomienda GE-Proton (probado: GE-Proton 11), como el README.

## 06/12/2026 · 0.1.30
### pt
- **Etapa 6 (compilar) sem parecer travada:** os pedaços grandes do jogo levam de 5 a 30 minutos cada para compilar, e nesse tempo o log ficava parado na mesma linha. Agora, a cada minuto sem novidade, o gerador escreve "ainda compilando (N min; [x/y] prontos)", e é essa a linha que o launcher mostra.
- **Ícone do jogo:** o endereço antigo da capa deixou de funcionar (o gerador ficava com o ícone do port); agora a capa vem do servidor do launcher, a mesma imagem da página do jogo.
### en
- **Step 6 (build) no longer looks stuck:** the big parts of the game take 5 to 30 minutes each to compile, and meanwhile the log stayed on the same line. Now, every minute without news, the generator writes "ainda compilando (N min; [x/y] prontos)" ("still compiling"), and that is the line the launcher shows.
- **Game icon:** the old cover address stopped working (the generator fell back to the port icon); the cover now comes from the launcher server, the same image as the game page.
### es
- **Paso 6 (compilar) sin parecer colgado:** las partes grandes del juego tardan de 5 a 30 minutos cada una en compilar, y mientras tanto el log se quedaba en la misma línea. Ahora, cada minuto sin novedades, el generador escribe "ainda compilando (N min; [x/y] prontos)" ("todavía compilando"), y esa es la línea que muestra el launcher.
- **Icono del juego:** la dirección antigua de la portada dejó de funcionar (el generador usaba el icono del port); ahora la portada viene del servidor del launcher, la misma imagen de la página del juego.

## 05/12/2026 · 0.1.29
### pt
- **Motor PS2 0.1.39:** corrige um erro do motor nas contas de vetor (VU0) feitas fora da linha principal do jogo: o registrador vf0, que deve valer sempre (0, 0, 0, 1), começava zerado nelas. No Medal of Honor: European Assault isso travava o jogo; a correção vale para todos os ports.
### en
- **PS2 engine 0.1.39:** fixes an engine bug in vector math (VU0) done outside the game's main thread: the vf0 register, which must always be (0, 0, 0, 1), started zeroed there. In Medal of Honor: European Assault this froze the game; the fix applies to every port.
### es
- **Motor PS2 0.1.39:** corrige un error del motor en los cálculos de vectores (VU0) hechos fuera del hilo principal del juego: el registro vf0, que siempre debe valer (0, 0, 0, 1), empezaba en cero allí. En Medal of Honor: European Assault esto congelaba el juego; la corrección vale para todos los ports.

## 02/12/2026 · 0.1.28
### pt
- **Versão europeia (PAL, SCES-54206):** o gerador aceita agora também o disco europeu ("God of War II (Europe, Australia)"), com a tela de idioma do próprio jogo: inglês, francês, alemão, italiano, russo e espanhol. Ele reconhece sozinho a edição pela ISO e usa os arquivos dela (`jogo/edicoes/SCES-54206`). Quem já gerou com a versão americana e escolhe a europeia (ou o contrário) tem a tradução e a compilação refeitas automaticamente. A versão americana não muda. Vale também no Linux (`scripts/linux/gerar.sh`).
### en
- **European version (PAL, SCES-54206):** the generator now also accepts the European disc ("God of War II (Europe, Australia)"), with the game's own language screen: English, French, German, Italian, Russian and Spanish. It detects the edition from the ISO by itself and uses its files (`jogo/edicoes/SCES-54206`). If you already generated with the US version and choose the European one (or the other way round), translation and build are redone automatically. The US version does not change. The same goes for Linux (`scripts/linux/gerar.sh`).
### es
- **Versión europea (PAL, SCES-54206):** el generador ahora también acepta el disco europeo ("God of War II (Europe, Australia)"), con la pantalla de idioma del propio juego: inglés, francés, alemán, italiano, ruso y español. Reconoce solo la edición por la ISO y usa sus archivos (`jogo/edicoes/SCES-54206`). Si ya generaste con la versión estadounidense y eliges la europea (o al revés), la traducción y la compilación se rehacen automáticamente. La versión estadounidense no cambia. En Linux (`scripts/linux/gerar.sh`) vale lo mismo.

## 02/12/2026 · 0.1.27
### pt
- **Pasta no lugar da ISO:** se você escolher uma pasta, o gerador usa a .iso que estiver nela (até 2 níveis abaixo, como o launcher). Sem nenhuma, ele diz o que achou na pasta (ISO compactada, imagem em outro formato, arquivos extraídos do disco, imagem incompleta ou pasta vazia), em português, inglês e espanhol, em vez de um erro genérico. No Linux (`scripts/linux/gerar.sh`) vale o mesmo.
### en
- **Folder instead of the ISO:** if you choose a folder, the generator uses the .iso inside it (up to 2 levels down, like the launcher). If there is none, it says what it found in the folder (compressed ISO, image in another format, files extracted from the disc, incomplete image or empty folder), in Portuguese, English and Spanish, instead of a generic error. The same goes for Linux (`scripts/linux/gerar.sh`).
### es
- **Carpeta en lugar de la ISO:** si eliges una carpeta, el generador usa la .iso que haya en ella (hasta 2 niveles abajo, como el launcher). Si no hay ninguna, dice lo que encontró en la carpeta (ISO comprimida, imagen en otro formato, archivos extraídos del disco, imagen incompleta o carpeta vacía), en portugués, inglés y español, en lugar de un error genérico. En Linux (`scripts/linux/gerar.sh`) vale lo mismo.

## 01/12/2026 · 0.1.26
### pt
- **Linux (beta):** o port pode ser gerado no Linux com `scripts/linux/gerar.sh --iso <a sua ISO>` (as mesmas etapas do gerar.ps1; as ferramentas de compilação são baixadas na primeira vez) e roda pelo Proton com `jogar.sh`. Corrigido um erro do gerar.sh do Linux que parava na tradução do VU1. No Windows nada muda.
### en
- **Linux (beta):** the port can be generated on Linux with `scripts/linux/gerar.sh --iso <your ISO>` (the same steps as gerar.ps1; the build tools are downloaded the first time) and runs through Proton with `jogar.sh`. Fixed a Linux gerar.sh error that stopped at the VU1 translation. Nothing changes on Windows.
### es
- **Linux (beta):** el port se puede generar en Linux con `scripts/linux/gerar.sh --iso <tu ISO>` (los mismos pasos del gerar.ps1; las herramientas de compilación se descargan la primera vez) y se ejecuta con Proton mediante `jogar.sh`. Se corrigió un error del gerar.sh de Linux que se detenía en la traducción del VU1. En Windows no cambia nada.

## 28/11/2026 · 0.1.25
### pt
- **Motor PS2 0.1.38:** prepara o port para o Linux (Steam Deck e outros, pelo Proton): o save state funciona pelo Proton (lá o estado é gravado sem compressão) e um estado salvo no Windows mostra um aviso em vez de fechar o jogo. No Windows nada muda.
### en
- **PS2 engine 0.1.38:** gets the port ready for Linux (Steam Deck and others, through Proton): save states work through Proton (there the state is saved uncompressed) and a state saved on Windows shows a notice instead of closing the game. Nothing changes on Windows.
### es
- **Motor PS2 0.1.38:** prepara el port para Linux (Steam Deck y otros, con Proton): el save state funciona con Proton (allí el estado se guarda sin compresión) y un estado guardado en Windows muestra un aviso en vez de cerrar el juego. En Windows no cambia nada.

## 27/11/2026 · 0.1.24
### pt
- **Motor PS2 0.1.37:** o save state ficou mais confiável ao carregar um estado na mesma sessão: agora ele guarda também a textura que estava sendo enviada ao GS e a máscara de profundidade, e as texturas não ficam mais com blocos ou lixo colorido depois da carga. Estados salvos na versão anterior não carregam nesta; o aviso na tela explica.
- **Também no motor 0.1.37:** carregar um estado podia corromper a memória e fechar o jogo, e um dado lido como comando pelo VIF1 podia deixar texturas presas na fila (o salvamento era recusado e a imagem sujava). As duas coisas foram corrigidas.
### en
- **PS2 engine 0.1.37:** save states are more reliable when loading a state in the same session: they now also keep the texture that was being sent to the GS and the depth mask, and textures no longer show blocks or colored garbage after loading. States saved in the previous version do not load in this one; the on-screen notice explains it.
- **Also in engine 0.1.37:** loading a state could corrupt memory and close the game, and data read as a command by the VIF1 could leave textures stuck in the queue (saving was refused and the picture got garbage). Both are fixed.
### es
- **Motor PS2 0.1.37:** el save state es más fiable al cargar un estado en la misma sesión: ahora guarda también la textura que se estaba enviando al GS y la máscara de profundidad, y las texturas ya no quedan con bloques ni basura de colores después de cargar. Los estados guardados en la versión anterior no cargan en esta; el aviso en pantalla lo explica.
- **También en el motor 0.1.37:** cargar un estado podía corromper la memoria y cerrar el juego, y un dato leído como comando por el VIF1 podía dejar texturas atascadas en la cola (el guardado se rechazaba y la imagen se ensuciaba). Ambas cosas se corrigieron.

## 25/11/2026 · 0.1.23
### pt
- **Motor PS2 0.1.36:** o primeiro save state da sessão ficou instantâneo (antes levava cerca de 1 s). Estados salvos na versão anterior não carregam nesta; o aviso na tela explica.
### en
- **PS2 engine 0.1.36:** the first save state of a session is now instant (it used to take about 1 s). States saved in the previous version do not load in this one; the on-screen notice explains it.
### es
- **Motor PS2 0.1.36:** el primer save state de la sesión ahora es instantáneo (antes tardaba cerca de 1 s). Los estados guardados en la versión anterior no cargan en esta; el aviso en pantalla lo explica.

## 24/11/2026 · 0.1.22
### pt
- **Salvar e carregar o estado (save state)**, como nos emuladores, em 9 espaços: F5 salva, F8 carrega, F6/F7 trocam o espaço; no controle, segure Select e aperte RB (salvar) ou LB (carregar). Um aviso na tela confirma. Os estados valem para esta versão do port; dá para desligar na página Controles do launcher.
### en
- **Save states**, like in emulators, in 9 slots: F5 saves, F8 loads, F6/F7 change the slot; on the controller, hold Select and press RB (save) or LB (load). An on-screen notice confirms it. States work for this port version; they can be turned off in the launcher's Controls page.
### es
- **Guardar y cargar el estado (save state)**, como en los emuladores, en 9 espacios: F5 guarda, F8 carga, F6/F7 cambian el espacio; en el mando, mantén Select y pulsa RB (guardar) o LB (cargar). Un aviso en pantalla lo confirma. Los estados valen para esta versión del port; se pueden desactivar en la página Controles del launcher.

## 23/11/2026 · 0.1.21
### pt
- **Pasta do port copiada ou movida depois de gerar**: a compilação parava no CMake ("CMakeCache.txt directory ... is different"). Agora o gerador apaga a compilação antiga e compila de novo na pasta nova.
### en
- **Port folder copied or moved after generating**: the build stopped in CMake ("CMakeCache.txt directory ... is different"). The generator now deletes the old build and builds again in the new folder.
### es
- **Carpeta del port copiada o movida después de generar**: la compilación se detenía en CMake ("CMakeCache.txt directory ... is different"). Ahora el generador borra la compilación anterior y compila de nuevo en la carpeta nueva.

## 22/11/2026 · 0.1.20
### pt
- **ISO montada no Windows**: escolhida pela letra do drive (por exemplo, F:\), o gerador agora mostra o caminho do arquivo .iso para escolher no lugar dela.
- **DVD no leitor**: o gerador agora explica que é preciso criar antes a ISO do DVD e escolher esse arquivo.
- **Pasta com a ISO dentro**: com uma só .iso na pasta, o gerador usa essa; com várias, lista os nomes para escolher a certa.
### en
- **ISO mounted in Windows**: when picked by its drive letter (for example, F:\), the generator now shows the path of the .iso file to pick instead.
- **DVD in the drive**: the generator now explains that you first need to make an ISO of the DVD and pick that file.
- **Folder with the ISO inside**: with a single .iso in the folder, the generator uses it; with several, it lists their names so you can pick the right one.
### es
- **ISO montada en Windows**: elegida por la letra de la unidad (por ejemplo, F:\), el generador ahora muestra la ruta del archivo .iso para elegirlo en su lugar.
- **DVD en la unidad**: el generador ahora explica que primero hay que crear la ISO del DVD y elegir ese archivo.
- **Carpeta con la ISO dentro**: con una sola .iso en la carpeta, el generador la usa; con varias, muestra sus nombres para elegir la correcta.

## 19/11/2026 · 0.1.19
### pt
- **Imagem .bin aceita**: além da .iso comum, o gerador e o jogo agora leem imagens .bin/.img de setores brutos (2352 bytes por setor, como as feitas por programas de cópia de CD). Imagens comprimidas (CSO, ZSO, CHD) continuam sem suporte: o gerador avisa qual é o formato.
- **Compilação presa em "build.ninja still dirty"**: arquivos com data no futuro (relógio do Windows errado) agora têm a data corrigida antes de compilar; se ainda assim o ninja não parar, o gerador compila sem a reconfiguração automática e, no último caso, pede para acertar a data e a hora do Windows.
- Motor 0.1.25. Na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **.bin images accepted**: besides a regular .iso, the generator and the game now read raw-sector .bin/.img images (2352 bytes per sector, as made by CD copying programs). Compressed images (CSO, ZSO, CHD) are still not supported: the generator tells which format it is.
- **Build stuck on "build.ninja still dirty"**: files dated in the future (wrong Windows clock) now get their date fixed before compiling; if ninja still loops, the generator compiles without the automatic reconfiguration and, as a last resort, asks you to fix the Windows date and time.
- Engine 0.1.25. On the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Imagen .bin aceptada**: además de la .iso común, el generador y el juego ahora leen imágenes .bin/.img de sectores brutos (2352 bytes por sector, como las hechas por programas de copia de CD). Las imágenes comprimidas (CSO, ZSO, CHD) siguen sin soporte: el generador avisa cuál es el formato.
- **Compilación atascada en "build.ninja still dirty"**: los archivos con fecha en el futuro (reloj de Windows incorrecto) ahora tienen la fecha corregida antes de compilar; si aun así ninja no se detiene, el generador compila sin la reconfiguración automática y, como último recurso, pide corregir la fecha y la hora de Windows.
- Motor 0.1.25. En la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 19/11/2026 · 0.1.18
### pt
- **Aviso claro quando a imagem do disco não é ISO**: se o arquivo escolhido for CSO, ZSO, CHD, BIN de 2352 bytes por setor ou estiver incompleto, o gerador agora diz o que o arquivo parece ser e o tamanho dele, em vez de um erro genérico de leitura.
- Motor 0.1.24: a tabela de funções agora cobre todo o código do executável do jogo (trechos no fim dele ficavam de fora e podiam travar o jogo; achado em outro jogo em teste). Na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Clear message when the disc image is not an ISO**: if the chosen file is a CSO, ZSO, CHD, 2352-byte-per-sector BIN or is incomplete, the generator now says what the file looks like and its size, instead of a generic read error.
- Engine 0.1.24: the function table now covers all of the game executable's code (sections at its end were left out and could freeze the game; found in another game under test). On the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Aviso claro cuando la imagen del disco no es ISO**: si el archivo elegido es CSO, ZSO, CHD, BIN de 2352 bytes por sector o está incompleto, el generador ahora dice qué parece ser el archivo y su tamaño, en lugar de un error genérico de lectura.
- Motor 0.1.24: la tabla de funciones ahora cubre todo el código del ejecutable del juego (tramos al final quedaban fuera y podían congelar el juego; hallado en otro juego en prueba). En la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 19/11/2026 · 0.1.17
### pt
- **Aviso claro quando a janela não abre**: em PCs cujo driver de vídeo não oferece OpenGL 3.3 (driver genérico do Windows, Área de Trabalho Remota, máquina virtual) ou sem monitor ativo, o jogo agora explica o problema numa mensagem em vez de fechar com erro.
- Motor 0.1.23, com correções gerais de compatibilidade achadas em outros jogos em teste: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Clear message when the window cannot open**: on PCs whose graphics driver does not offer OpenGL 3.3 (Windows basic driver, Remote Desktop, virtual machine) or with no active display, the game now explains the problem in a message instead of closing with an error.
- Engine 0.1.23, with general compatibility fixes found in other games under test: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Aviso claro cuando la ventana no se abre**: en PC cuyo controlador de vídeo no ofrece OpenGL 3.3 (controlador básico de Windows, Escritorio remoto, máquina virtual) o sin monitor activo, el juego ahora explica el problema en un mensaje en lugar de cerrarse con un error.
- Motor 0.1.23, con correcciones generales de compatibilidad encontradas en otros juegos en prueba: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 18/11/2026 · 0.1.16
### pt
- **Teclado e mouse**: dá para jogar sem controle e trocar as teclas na página **Controles** do Otavix Launcher. Por padrão, WASD move o personagem (analógico esquerdo), o mouse é o analógico direito e os botões do mouse são ataques; as setas são o direcional. O teclado soma ao controle: os dois funcionam juntos.
- Motor 0.1.22, com correções gerais de compatibilidade achadas em outros jogos em teste: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Keyboard and mouse**: you can play without a controller and rebind the keys on the Otavix Launcher's **Controls** page. By default WASD moves the character (left stick), the mouse is the right stick and the mouse buttons are attacks; the arrow keys are the D-pad. The keyboard adds to the controller: both work together.
- Engine 0.1.22, with general compatibility fixes found in other games under test: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Teclado y ratón**: se puede jugar sin mando y cambiar las teclas en la página **Controles** del Otavix Launcher. Por defecto, WASD mueve al personaje (stick izquierdo), el ratón es el stick derecho y los botones del ratón son ataques; las flechas son la cruceta. El teclado se suma al mando: los dos funcionan juntos.
- Motor 0.1.22, con correcciones generales de compatibilidad encontradas en otros juegos en prueba: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 17/11/2026 · 0.1.15
### pt
- **Ícone do jogo**: o executável, a janela (barra de tarefas e Alt+Tab) e o atalho na área de trabalho agora mostram o ícone do jogo, no lugar do ícone genérico. Na geração, o gerador baixa a capa do jogo e cria o ícone no seu PC; sem internet, usa um ícone próprio do port.
- Motor 0.1.21, com correções gerais de compatibilidade achadas em outros jogos em teste: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Game icon**: the executable, the window (taskbar and Alt+Tab) and the desktop shortcut now show the game icon instead of the generic one. During generation the generator downloads the game cover and builds the icon on your PC; without internet it uses the port's own icon.
- Engine 0.1.21, with general compatibility fixes found in other games under test: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Icono del juego**: el ejecutable, la ventana (barra de tareas y Alt+Tab) y el acceso directo del escritorio ahora muestran el icono del juego en lugar del genérico. En la generación, el generador descarga la carátula del juego y crea el icono en tu PC; sin internet, usa un icono propio del port.
- Motor 0.1.21, con correcciones generales de compatibilidad encontradas en otros juegos en prueba: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 16/11/2026 · 0.1.14
### pt
- **Correção de um fechamento raro**: em cenas com geometria fora da tela o jogo podia fechar sozinho no meio da partida; o defeito foi achado num outro jogo em teste e corrigido no motor.
- Motor 0.1.15: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Fix for a rare crash**: in scenes with off-screen geometry the game could close by itself mid-play; the defect was found in another game under test and fixed in the engine.
- Engine 0.1.15: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Corrección de un cierre raro**: en escenas con geometría fuera de la pantalla el juego podía cerrarse solo en medio de la partida; el defecto se encontró en otro juego en prueba y se corrigió en el motor.
- Motor 0.1.15: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 16/11/2026 · 0.1.13
### pt
- **Mais fps com resolução interna 4x**: a memória de vídeo da resolução interna foi reorganizada e o jogo ficou mais rápido em 4x (no PC de teste, de ~53 para ~55 fps no trecho medido). A imagem é a mesma.
- Motor 0.1.14: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **More fps with 4x internal resolution**: the video memory used by the internal resolution was reorganized and the game got faster at 4x (on the test PC, from ~53 to ~55 fps in the measured section). The image is the same.
- Engine 0.1.14: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Más fps con resolución interna 4x**: la memoria de vídeo de la resolución interna fue reorganizada y el juego quedó más rápido en 4x (en el PC de prueba, de ~53 a ~55 fps en el tramo medido). La imagen es la misma.
- Motor 0.1.14: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 15/11/2026 · 0.1.12
### pt
- **Primeira abertura sem "Não respondendo"**: na primeira vez depois de uma atualização, enquanto os gráficos eram preparados (pode levar alguns minutos num notebook), a janela parava de responder e o Windows oferecia fechá-la; agora ela continua respondendo e o título avisa que os gráficos estão sendo preparados.
- **Menu sem linhas claras com resolução interna (2x/4x)**: o brilho do menu formava linhas verticais claras repetidas pela tela; agora a imagem sai limpa.
- Motor 0.1.13: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **First launch without "Not responding"**: the first time after an update, while the graphics were being prepared (it can take a few minutes on a laptop), the window stopped responding and Windows offered to close it; it now stays responsive and the title says the graphics are being prepared.
- **Menu without bright lines with internal resolution (2x/4x)**: the menu glow drew repeated bright vertical lines across the screen; the image is now clean.
- Engine 0.1.13: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Primera apertura sin "No responde"**: la primera vez después de una actualización, mientras se preparaban los gráficos (puede tardar unos minutos en un portátil), la ventana dejaba de responder y Windows ofrecía cerrarla; ahora sigue respondiendo y el título avisa que se están preparando los gráficos.
- **Menú sin líneas claras con resolución interna (2x/4x)**: el brillo del menú formaba líneas verticales claras repetidas por la pantalla; ahora la imagen sale limpia.
- Motor 0.1.13: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 14/11/2026 · 0.1.11
### pt
- **Texturas nítidas com resolução interna (2x/4x)**: as texturas do cenário e dos personagens continuavam na resolução original ampliada (em blocos) mesmo em 2x/4x; agora saem na resolução escolhida.
- Motor 0.1.12: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Sharp textures with internal resolution (2x/4x)**: scenery and character textures stayed at the original resolution scaled up (blocky) even at 2x/4x; they now render at the chosen resolution.
- Engine 0.1.12: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Texturas nítidas con resolución interna (2x/4x)**: las texturas del escenario y de los personajes seguían en la resolución original ampliada (en bloques) incluso en 2x/4x; ahora salen en la resolución elegida.
- Motor 0.1.12: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 13/11/2026 · 0.1.10
### pt
- **Resolução interna (2x/4x) de verdade**: a imagem final do jogo saía na resolução original ampliada, e por isso ficava pixelada mesmo em 4x. Agora sai na resolução escolhida, bem mais nítida.
- **Imagem suavizada com resolução interna**: com 2x/4x e o escalonador "Nenhum", a imagem esticada para a tela ficava serrilhada; agora é suavizada.
- **Medidor do F10 visível em tela cheia**: o medidor de desempenho não aparecia sobre o jogo em tela cheia; agora é desenhado pelo próprio jogo, no canto da imagem.
- Motor 0.1.11: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Real internal resolution (2x/4x)**: the final image came out at the original resolution scaled up, so it looked pixelated even at 4x. It now renders at the chosen resolution, much sharper.
- **Smoothed image with internal resolution**: with 2x/4x and the "None" scaler, the image stretched to the screen looked jagged; it is now smoothed.
- **F10 overlay visible in fullscreen**: the performance overlay did not show over the game in fullscreen; it is now drawn by the game itself, in the corner of the image.
- Engine 0.1.11: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Resolución interna (2x/4x) de verdad**: la imagen final del juego salía en la resolución original ampliada, y por eso se veía pixelada incluso en 4x. Ahora sale en la resolución elegida, mucho más nítida.
- **Imagen suavizada con resolución interna**: con 2x/4x y el escalador "Ninguno", la imagen estirada a la pantalla se veía dentada; ahora se suaviza.
- **Medidor de F10 visible en pantalla completa**: el medidor de rendimiento no aparecía sobre el juego en pantalla completa; ahora lo dibuja el propio juego, en la esquina de la imagen.
- Motor 0.1.11: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 13/11/2026 · 0.1.9
### pt
- **O vídeo de abertura volta a aparecer**: o ataque a Rodes, logo depois da cena do trono, era pulado e o jogo ia direto para a cidade. Agora ele toca inteiro, com som.
- **Corrigida uma causa de fechamento do jogo com o erro 0xC0000005** depois de alguns minutos de jogo: em certas cenas o motor lia memória fora do lugar ao enviar os gráficos.
- **Geração mais robusta em alguns Windows**: quando o Prompt de Comando do Windows roda um script de inicialização próprio, a extração da ISO não acontecia e o gerador dizia, por engano, que a ISO não era a certa. Agora isso não interfere mais; e se a extração parar sem motivo claro, a mensagem não acusa mais a ISO.
- Motor 0.1.10: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **The opening video is back**: the attack on Rhodes, right after the throne scene, was skipped and the game went straight to the city. It now plays in full, with sound.
- **Fixed a cause of the game closing with error 0xC0000005** after a few minutes of play: in some scenes the engine read memory out of bounds while sending graphics.
- **More reliable generation on some Windows setups**: when the Windows Command Prompt runs a startup script of its own, the ISO was not extracted and the generator wrongly said the ISO was not the right one. This no longer interferes; and if the extraction stops for no clear reason, the message no longer blames the ISO.
- Engine 0.1.10: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **El video de apertura vuelve a aparecer**: el ataque a Rodas, justo después de la escena del trono, se saltaba y el juego iba directo a la ciudad. Ahora se reproduce completo, con sonido.
- **Corregida una causa de cierre del juego con el error 0xC0000005** tras algunos minutos de juego: en ciertas escenas el motor leía memoria fuera de lugar al enviar los gráficos.
- **Generación más robusta en algunos Windows**: cuando el Símbolo del sistema de Windows ejecuta un script de inicio propio, la ISO no se extraía y el generador decía, por error, que la ISO no era la correcta. Eso ya no interfiere; y si la extracción se detiene sin un motivo claro, el mensaje ya no culpa a la ISO.
- Motor 0.1.10: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 12/11/2026 · 0.1.8
### pt
- **Mais fps em processadores de 6 núcleos** (como Core i5 e Ryzen 5) com outros programas abertos: o motor não prende mais as tarefas principais em núcleos fixos do processador. Num Core i5-11400F com outro jogo aberto, a média em jogo foi de ~34 para ~50 fps.
- Motor 0.1.9: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Higher fps on 6-core processors** (such as Core i5 and Ryzen 5) with other programs open: the engine no longer pins its main tasks to fixed cores. On a Core i5-11400F with another game open, the in-game average went from ~34 to ~50 fps.
- Engine 0.1.9: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Más fps en procesadores de 6 núcleos** (como Core i5 y Ryzen 5) con otros programas abiertos: el motor ya no fija sus tareas principales en núcleos fijos. En un Core i5-11400F con otro juego abierto, el promedio en el juego pasó de ~34 a ~50 fps.
- Motor 0.1.9: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 12/11/2026 · 0.1.7
### pt
- **O save fica gravado no disco**: a pasta do memory card não era criada na instalação, e o jogo salvava só enquanto estava aberto. Agora a pasta é criada e o save continua lá ao abrir o jogo de novo.
- Na primeira vez depois de uma atualização, uma mensagem avisa enquanto os gráficos são preparados (pode levar até 1 minuto).
- Motor 0.1.8: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **Saves are kept on disk**: the memory card folder was not created on install, so the game only saved while it was open. The folder is now created and the save is still there when the game is opened again.
- The first time after an update, a message is shown while the graphics are being prepared (it may take up to 1 minute).
- Engine 0.1.8: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **La partida queda grabada en el disco**: la carpeta de la memory card no se creaba en la instalación y el juego solo guardaba mientras estaba abierto. Ahora la carpeta se crea y la partida sigue ahí al abrir el juego de nuevo.
- La primera vez tras una actualización, un mensaje avisa mientras se preparan los gráficos (puede tardar hasta 1 minuto).
- Motor 0.1.8: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 07/11/2026 · 0.1.6
### pt
- **Memory card funciona**: o jogo agora encontra o cartão, salva nos altares e carrega o save. Também ficou mais rápido para ler e gravar.
- Motor 0.1.7: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo). O cartão é novo e é formatado na primeira vez.
### en
- **Memory card works**: the game now finds the card, saves at the altars and loads the save. Reading and writing are faster too.
- Engine 0.1.7: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept). The card is new and gets formatted the first time.
### es
- **La memory card funciona**: el juego ahora encuentra la tarjeta, guarda en los altares y carga la partida. También lee y graba más rápido.
- Motor 0.1.7: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene). La tarjeta es nueva y se formatea la primera vez.

## 06/11/2026 · 0.1.5
### pt
- **Mais fps pelo launcher**: aberto pelo launcher, o jogo deixava de usar a thread própria de desenho e esperava a placa de vídeo a cada quadro. Isso derrubava o fps, principalmente em placas de entrada (RTX 5060, por exemplo). Corrigido.
- **Sem faixa verde no fim da tela**: o efeito de brilho reduzia a imagem lendo uma linha de fora do quadro, o que deixava uma faixa esverdeada embaixo (mais visível em 21:9). Corrigido.
- Motor 0.1.2: na próxima geração o gerador refaz da etapa 3 sozinho (o disco extraído continua valendo).
### en
- **More fps from the launcher**: when opened from the launcher, the game stopped using its own drawing thread and waited for the graphics card every frame. That lowered the fps, mostly on entry-level cards (an RTX 5060, for example). Fixed.
- **No green strip at the bottom of the screen**: the glow effect shrank the picture reading a line from outside the frame, which left a greenish strip at the bottom (most visible in 21:9). Fixed.
- Engine 0.1.2: on the next generation the generator redoes it from step 3 on its own (the extracted disc is kept).
### es
- **Más fps desde el launcher**: abierto desde el launcher, el juego dejaba de usar su propio hilo de dibujo y esperaba a la tarjeta gráfica en cada fotograma. Eso bajaba los fps, sobre todo en tarjetas de entrada (una RTX 5060, por ejemplo). Corregido.
- **Sin franja verde al final de la pantalla**: el efecto de brillo reducía la imagen leyendo una línea de fuera del cuadro, lo que dejaba una franja verdosa abajo (más visible en 21:9). Corregido.
- Motor 0.1.2: en la próxima generación el generador rehace desde la etapa 3 solo (el disco extraído se mantiene).

## 06/11/2026 · 0.1.4
### pt
- **Motor próprio**: o gerador não baixa nem compila mais o PS2Recomp. Agora baixa o motor do port pronto (conferido pelo SHA-256) e compila só o código do jogo: mais rápido (de 5 a 30 minutos, conforme o PC), usa menos memória e não precisa de Git.
- **Sem Python**: as ferramentas do gerador agora vêm dentro do motor (um executável só). Basta instalar o Visual Studio Build Tools; Python e Git não são mais necessários.
- Quem já tinha o port gerado: a próxima geração apaga a pasta `ps2recomp\` antiga e refaz da etapa 3 sozinha.
### en
- **Own engine**: the generator no longer downloads or builds PS2Recomp. It now downloads the prebuilt port engine (checked by SHA-256) and builds only the game code: faster (5 to 30 minutes, depending on the PC), less memory, and no Git needed.
- **No Python**: the generator tools now ship inside the engine (a single executable). Only Visual Studio Build Tools is needed; Python and Git are no longer required.
- If you had already generated the port: the next generation deletes the old `ps2recomp\` folder and redoes it from step 3 on its own.
### es
- **Motor propio**: el generador ya no descarga ni compila PS2Recomp. Ahora descarga el motor del port ya listo (verificado por SHA-256) y compila solo el código del juego: más rápido (de 5 a 30 minutos, según el PC), usa menos memoria y no necesita Git.
- **Sin Python**: las herramientas del generador ahora vienen dentro del motor (un solo ejecutable). Solo hace falta Visual Studio Build Tools; ya no se necesitan Python ni Git.
- Si ya tenías el port generado: la próxima generación borra la carpeta `ps2recomp\` antigua y rehace desde la etapa 3 sola.

## 03/11/2026 · 0.1.3
### pt
- **Desempenho de volta**: a 0.1.2 deixava o jogo lento (menu a 20 fps e gameplay caindo para 30). Agora roda a 60 fps no menu e no gameplay.
- **Cutscenes sem travar nem cortar**: o vídeo chegava ao decodificador em dobro e misturado, o que travava a imagem e encerrava algumas cenas antes da hora.
- Atualizar o port pelo launcher não falha mais ("already exists in working directory"); o gerador também funciona em discos exFAT/FAT e baixa de novo o Git portátil se ele estiver danificado ou bloqueado.
- O ponteiro do mouse some sobre o jogo; com a janela do tamanho do monitor (ex.: 3840 × 2160 numa tela 4K), o jogo abre sem bordas em vez de sobrar para fora da tela.
### en
- **Performance is back**: 0.1.2 made the game slow (menu at 20 fps and gameplay dropping to 30). It now runs at 60 fps in the menu and in gameplay.
- **Cutscenes no longer freeze or cut short**: the video reached the decoder twice and interleaved, which froze the picture and ended some scenes early.
- Updating the port from the launcher no longer fails ("already exists in working directory"); the generator also works on exFAT/FAT drives and downloads the portable Git again if it is damaged or blocked.
- The mouse pointer hides over the game; with the window set to the monitor's size (e.g. 3840 × 2160 on a 4K screen), the game opens borderless instead of spilling off the screen.
### es
- **Vuelve el rendimiento**: la 0.1.2 dejaba el juego lento (menú a 20 fps y gameplay cayendo a 30). Ahora va a 60 fps en el menú y en el gameplay.
- **Cinemáticas sin congelarse ni cortarse**: el vídeo llegaba al decodificador duplicado y mezclado, lo que congelaba la imagen y terminaba algunas escenas antes de tiempo.
- Actualizar el port desde el launcher ya no falla ("already exists in working directory"); el generador también funciona en discos exFAT/FAT y vuelve a descargar el Git portátil si está dañado o bloqueado.
- El puntero del ratón se oculta sobre el juego; con la ventana del tamaño del monitor (p. ej. 3840 × 2160 en una pantalla 4K), el juego se abre sin bordes en lugar de salirse de la pantalla.

## 03/11/2026 · 0.1.2
### pt
- **Vídeos completos e com som**: as cutscenes em vídeo não são mais puladas e o som delas é tocado pelo próprio port.
- Efeitos que leem a profundidade (névoa, luz) agora saem como no PS2.
- **Controle novo**: Xbox (XInput), DualSense e DualShock 4 por USB ou Bluetooth e outros controles USB, com **vibração**. Corrigido o analógico que invertia no fim do curso.
- **Medidor de desempenho (F10)**: FPS, tempo de quadro, uso de CPU/GPU, temperaturas, VRAM e RAM.
- Imagem estável: o entrelaçamento agora junta os dois campos (antes a imagem tremia, principalmente em telas grandes/4K).
- A janela de depuração não abre mais junto com o jogo (F1 mostra, se precisar).
### en
- **Full videos with sound**: video cutscenes are no longer skipped and their sound is played by the port itself.
- Effects that read the depth buffer (fog, light) now look like on the PS2.
- **New controller support**: Xbox (XInput), DualSense and DualShock 4 over USB or Bluetooth and other USB pads, with **vibration**. Fixed the analog stick flipping at the end of its travel.
- **Performance meter (F10)**: FPS, frame time, CPU/GPU usage, temperatures, VRAM and RAM.
- Stable image: interlacing now weaves both fields (the image used to shake, mostly on big/4K screens).
- The debug window no longer opens with the game (F1 shows it if needed).
### es
- **Vídeos completos y con sonido**: las cinemáticas en vídeo ya no se saltan y su sonido lo reproduce el propio port.
- Los efectos que leen la profundidad (niebla, luz) ahora se ven como en PS2.
- **Mando nuevo**: Xbox (XInput), DualSense y DualShock 4 por USB o Bluetooth y otros mandos USB, con **vibración**. Corregido el analógico que se invertía al final del recorrido.
- **Medidor de rendimiento (F10)**: FPS, tiempo de cuadro, uso de CPU/GPU, temperaturas, VRAM y RAM.
- Imagen estable: el entrelazado ahora une los dos campos (antes la imagen temblaba, sobre todo en pantallas grandes/4K).
- La ventana de depuración ya no se abre con el juego (F1 la muestra si hace falta).

## 02/11/2026 · 0.1.1
### pt
- **Telas ultrawide**: a proporção da imagem agora tem 21:9, 32:9 e "Igual ao monitor", além de 4:3 e 16:9. Em tela larga o jogo abre o campo de visão para os lados, sem esticar o cenário nem os personagens, e não precisa ligar a opção WideScreen do jogo. O 21:9 se ajusta ao seu monitor (2560x1080, 3440x1440...). O HUD fica um pouco mais largo e os vídeos continuam em 4:3.
- Correções: imagens desenhadas de baixo para cima saem na posição certa; o gerador diz de que jogo é a ISO quando ela é de outro jogo ou versão.
### en
- **Ultrawide screens**: the aspect ratio now has 21:9, 32:9 and "Match monitor", besides 4:3 and 16:9. On a wide screen the game widens its field of view to the sides, without stretching the scenery or the characters, and no need to turn on the game's WideScreen option. 21:9 adjusts to your monitor (2560x1080, 3440x1440...). The HUD gets a bit wider and videos stay 4:3.
- Fixes: images drawn bottom to top now come out the right way; the generator tells which game an ISO belongs to when it is another game or version.
### es
- **Pantallas ultrawide**: la relación de aspecto ahora tiene 21:9, 32:9 e "Igual al monitor", además de 4:3 y 16:9. En pantalla ancha el juego amplía el campo de visión hacia los lados, sin estirar el escenario ni los personajes, y no hace falta activar la opción WideScreen del juego. El 21:9 se ajusta a tu monitor (2560x1080, 3440x1440...). El HUD queda un poco más ancho y los videos siguen en 4:3.
- Correcciones: las imágenes dibujadas de abajo hacia arriba salen en la posición correcta; el generador indica de qué juego es la ISO cuando es de otro juego o versión.

## 02/11/2026 · 0.1.0
### pt
- **Primeira versão (beta).** O gerador recompila o jogo a partir da sua ISO (versão americana, SCUS-97481).
- Roda do começo, com som, vídeos e a parte gráfica (GS) na placa de vídeo: 60 FPS em PCs atuais.
- **Modo 30 FPS** com o limitador do próprio jogo, para notebooks e PCs mais fracos.
- **Menu de opções** no launcher: modo de tela (janela ou tela cheia; F11 ou Alt+Enter alternam no jogo), tamanho da janela, escalonador (bilinear, AMD FSR 1 ou NVIDIA Image Scaling), nitidez, anti-serrilhamento FXAA, proporção 4:3/16:9 e predefinições Notebook / PC fraco, Equilibrado e Qualidade.
### en
- **First release (beta).** The generator rebuilds the game from your ISO (US release, SCUS-97481).
- It runs from the start, with sound, videos and the graphics chip (GS) on the GPU: 60 FPS on current PCs.
- **30 FPS mode** using the game's own limiter, for laptops and weaker PCs.
- **Options menu** in the launcher: display mode (window or fullscreen; F11 or Alt+Enter switch in game), window size, upscaler (bilinear, AMD FSR 1 or NVIDIA Image Scaling), sharpness, FXAA anti-aliasing, 4:3/16:9 aspect ratio and Laptop / weak PC, Balanced and Quality presets.
### es
- **Primera versión (beta).** El generador recompila el juego a partir de tu ISO (versión americana, SCUS-97481).
- Funciona desde el principio, con sonido, vídeos y el chip gráfico (GS) en la GPU: 60 FPS en PC actuales.
- **Modo 30 FPS** con el limitador del propio juego, para portátiles y PC más débiles.
- **Menú de opciones** en el launcher: modo de pantalla (ventana o pantalla completa; F11 o Alt+Enter alternan en el juego), tamaño de la ventana, escalador (bilineal, AMD FSR 1 o NVIDIA Image Scaling), nitidez, antialiasing FXAA, relación 4:3/16:9 y preajustes Portátil / PC débil, Equilibrado y Calidad.
