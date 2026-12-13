# Mastermind

Угадайте код из пяти цветов за десять попыток. Клавиши **1–8** выбирают цвет, **Backspace** удаляет последний, **Enter** проверяет попытку, **R** начинает новую игру.

## Для всех версий

Скачайте [Lua 5.5.1](https://www.lua.org/ftp/lua-5.5.1.tar.gz) и распакуйте в `deps/`. Файл `lua.h` должен оказаться в `deps/lua-5.5.1/src/`.

Все команды сборки выполняйте из папки проекта, где лежит `Makefile`.

## Windows

1. Установите [MSYS2](https://www.msys2.org/). В терминале **MSYS2 MINGW64** установите GCC и Make.

   ```bash
   pacman -S mingw-w64-x86_64-gcc mingw-w64-x86_64-make
   ```

2. Скачайте [SDL3 3.4.22 для MinGW](https://github.com/libsdl-org/SDL/releases/download/release-3.4.22/SDL3-devel-3.4.22-mingw.tar.gz) и распакуйте в `deps/`. Должна появиться папка `deps/SDL3-3.4.22/x86_64-w64-mingw32/`.
3. Откройте **PowerShell** в папке проекта и выполните:

   ```powershell
   $env:Path = "C:\msys64\mingw64\bin;$env:Path"
   mingw32-make
   cd build
   .\program.exe
   ```

   Если MSYS2 установлен в другую папку, подставьте её в первой команде.

## Linux (Ubuntu или WSL 2)

1. Скачайте [исходники SDL3 3.4.22](https://github.com/libsdl-org/SDL/releases/download/release-3.4.22/SDL3-3.4.22.tar.gz) и распакуйте в `deps/source/`. Должна появиться папка `deps/source/SDL3-3.4.22/`.
2. В терминале Ubuntu установите инструменты и запустите сборку из папки проекта. Для проекта в `C:\unic\mastermind` путь в WSL — `/mnt/c/unic/mastermind`.

   ```bash
   sudo apt update
   sudo apt install build-essential cmake pkg-config libx11-dev libxext-dev
   make
   ./build/linux/mastermind
   ```

Первый `make` сам соберёт SDL3. Для запуска окна в WSL нужна поддержка графических приложений.

## Web (сборка в Windows)

На Windows понадобится `mingw32-make`. SDL3 скачает Emscripten при первой сборке.

1. Если папки `deps/emsdk` ещё нет, установите [Git](https://git-scm.com/download/win) и [Python](https://www.python.org/downloads/windows/) с доступом из PowerShell. Затем установите Emscripten:

   ```powershell
   git clone --depth 1 https://github.com/emscripten-core/emsdk.git deps/emsdk
   python .\deps\emsdk\emsdk.py install 7.0.5
   python .\deps\emsdk\emsdk.py activate 7.0.5
   ```

2. Соберите игру и запустите локальный сервер из папки проекта:

   ```powershell
   $env:Path = "C:\msys64\mingw64\bin;$env:Path"
   . .\deps\emsdk\emsdk_env.ps1
   mingw32-make web
   .\deps\emsdk\python\3.13.3_64bit\python.exe -m http.server 8000 --bind 127.0.0.1 --directory build/web
   ```

3. Откройте [игру в браузере](http://127.0.0.1:8000/). Чтобы остановить сервер, нажмите **Ctrl+C** в PowerShell.
