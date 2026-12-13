CC = gcc
LUA = deps/lua-5.5.1/src
SOURCES = main.c $(filter-out $(LUA)/lua.c $(LUA)/luac.c,$(wildcard $(LUA)/*.c))
HEADERS = $(wildcard $(LUA)/*.h)
CFLAGS = -std=c99 -I$(LUA) -I$(SDL)/include

.PHONY: program web

ifeq ($(OS),Windows_NT)
SDL = deps/SDL3-3.4.22/x86_64-w64-mingw32
LDFLAGS = -L$(SDL)/lib
LDLIBS = -lSDL3

program: build/program.exe
	powershell -NoProfile -Command "Copy-Item '$(SDL)/bin/SDL3.dll', 'game.lua' -Destination build"

build/program.exe: $(SOURCES) $(HEADERS) $(SDL)/lib/libSDL3.dll.a Makefile
	powershell -NoProfile -Command "New-Item -ItemType Directory -Force build | Out-Null"
	$(CC) $(CFLAGS) $(SOURCES) $(LDFLAGS) $(LDLIBS) -o $@

else
SDL = deps/source/SDL3-3.4.22
SDL_BUILD = build/linux/sdl
LDFLAGS = -L$(SDL_BUILD) -Wl,-rpath,'$$ORIGIN/sdl'
LDLIBS = -lSDL3 -lm

program: build/linux/mastermind

build/linux/mastermind: $(SOURCES) $(HEADERS) $(SDL_BUILD)/libSDL3.so Makefile
	$(CC) $(CFLAGS) $(SOURCES) $(LDFLAGS) $(LDLIBS) -o $@

$(SDL_BUILD)/libSDL3.so: $(SDL)/CMakeLists.txt Makefile
	cmake -S $(SDL) -B $(SDL_BUILD) -DCMAKE_BUILD_TYPE=Release \
		-DSDL_TEST_LIBRARY=OFF \
		-DSDL_X11_XCURSOR=OFF -DSDL_X11_XINPUT=OFF -DSDL_X11_XFIXES=OFF \
		-DSDL_X11_XRANDR=OFF -DSDL_X11_XSCRNSAVER=OFF -DSDL_X11_XTEST=OFF
	cmake --build $(SDL_BUILD) --parallel 4
	touch -c $@

endif

web:
	powershell -NoProfile -Command "New-Item -ItemType Directory -Force build/web | Out-Null"
	emcc -I$(LUA) $(SOURCES) --use-port=sdl3 --embed-file game.lua@/game.lua -o build/web/index.html
