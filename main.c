#include <SDL3/SDL.h>
#include <stdio.h>
#include <stdlib.h>
#include "lua.h"
#include "lualib.h"
#include "lauxlib.h"

#ifdef __EMSCRIPTEN__
#include <emscripten.h>
#endif

SDL_Window *window;
SDL_Renderer *renderer;

int lua_key (lua_State *L){
   SDL_Scancode sc = SDL_GetScancodeFromName (luaL_checkstring(L,1));
   const bool *keys = SDL_GetKeyboardState(NULL); 
   lua_pushboolean (L, sc != SDL_SCANCODE_UNKNOWN && keys[sc]);
   return 1;
}

void rect(float x, float y, float w, float h, Uint8 r, Uint8 g, Uint8 b){
    SDL_FRect rect = {x,y,w,h};
    SDL_SetRenderDrawColor(renderer, r, g, b, 255);
    SDL_RenderFillRect(renderer, &rect);
}

int lua_rect(lua_State *L){
    float x = luaL_checknumber(L, 1);
    float y = luaL_checknumber(L, 2);
    float w = luaL_checknumber(L, 3);
    float h = luaL_checknumber(L, 4);
    Uint8 r = luaL_optinteger(L, 5, 255);
    Uint8 g = luaL_optinteger(L, 6, 255);
    Uint8 b = luaL_optinteger(L, 7, 255);
    rect(x, y, w, h, r, g, b);
    return 0;
}


int lua_text(lua_State *L){
    float x = luaL_checknumber(L, 1);
    float y = luaL_checknumber(L, 2);
    const char *label = luaL_checkstring(L, 3);
    SDL_SetRenderDrawColor(renderer, 255, 255, 255, 255);
    SDL_RenderDebugText(renderer, x, y, label);
    return 0;
}

static bool frame(lua_State *L)
{
    SDL_Event event;
    while (SDL_PollEvent(&event)) {
        if (event.type == SDL_EVENT_QUIT) {
            return false;
        }
    }

    lua_getglobal(L, "update");
    lua_pcall(L, 0, 0, 0);

    SDL_SetRenderDrawColor(renderer, 0, 0, 0, 255);
    SDL_RenderClear(renderer);
    lua_getglobal(L, "draw");
    lua_pcall(L, 0, 0, 0);
    SDL_RenderPresent(renderer);
    return true;
}







static void shutdown_game(lua_State *L)
{
    lua_close(L);
    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    SDL_Quit();
}

#ifdef __EMSCRIPTEN__
static void web_frame(void *data)
{
    lua_State *L = data;
    if (!frame(L)) {
        emscripten_cancel_main_loop();
        shutdown_game(L);
    }
}
#endif

int main () {

    SDL_Init(SDL_INIT_VIDEO);
    window = SDL_CreateWindow("Mastermind", 640, 480, 0);
    renderer = SDL_CreateRenderer(window, NULL);
    if (window == NULL) {

        SDL_LogError(SDL_LOG_CATEGORY_ERROR, "Could not create window: %s\n", SDL_GetError());
        return 1;
    }

    lua_State *L = luaL_newstate();  

    luaL_openlibs(L);
        if (luaL_dofile(L,"game.lua") != LUA_OK) {
        fprintf(stderr, "%s\n", lua_tostring(L, -1));
        lua_close(L);
        return 1;
    }

    lua_register(L, "rect", lua_rect);
    lua_register(L, "key", lua_key);
    lua_register(L, "text", lua_text);

#ifdef __EMSCRIPTEN__
    emscripten_set_main_loop_arg(web_frame, L, 0, true);
#else
    while (frame(L)) {
        SDL_Delay(40);
    }
    shutdown_game(L);
#endif
    return 0;
}
