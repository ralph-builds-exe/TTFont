// MIT LICENSE - Copyright (c) 2025 Ralph Desir
// Description: Native Entry Point
#include "Internal.h"

#define USE_RUNTIME_ENVIRONMENT true
#define GRAPHICS_ENABLED(environment) !SDL_GetEnvironmentVariable(environment, GAME_NO_GRAPHICS_NAME)

PRIVATE SDL_Environment *private_environment = NULL;
PRIVATE const char      *private_no_graphics = NULL;

PRIVATE
bool InitEnvironment(void) {
    private_environment = SDL_CreateEnvironment(USE_RUNTIME_ENVIRONMENT);
    if(!private_environment) {
        return false;
    }

    private_no_graphics = SDL_GetEnvironmentVariable(private_environment, GAME_NO_GRAPHICS_NAME);

    return true;
}

PRIVATE
void QuitEnvironment(void) {
    SDL_DestroyEnvironment(private_environment);
}

PUBLIC
bool NativeEntryPoint(mrb_state *mrb, SDL_Window *window, SDL_Renderer *renderer, SDL_Event *event) {
    UNUSED_ARGUMENT window;
    UNUSED_ARGUMENT event;

    bool status = false;

    status = InitEnvironment();
    if(!status) {
        return false;
    }

    status = InitGraphicsSubsystem(private_no_graphics);
    if(!status) {
        return false;
    }

    IGNORE_RETURN InitFileInternal(mrb);

    if(GRAPHICS_ENABLED(private_environment)) {
        DefineTTFontClass(mrb, renderer);
    }

    return true;
}

PUBLIC
void NativeExitPoint(mrb_state *mrb) {
    UNUSED_ARGUMENT mrb;

    QuitFileInternal();
    QuitEnvironment();
}
