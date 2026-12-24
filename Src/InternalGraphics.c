// MIT LICENSE - Copyright (c) Ralph Desir 2025
// Description: Internal Window Subsystem Management
#include "Internal.h"

#define NORMAL_VSYNC 1

// Misc Functions

PUBLIC
SDL_Surface *CreateSurfaceForTTFont(const char *path, const char *text, float ptsize) {
    SDL_Surface  *surface = NULL;
    BufferSize    size    = 0;
    char         *buf     = NULL;
    SDL_IOStream *io      = NULL;
    TTF_Font     *font    = NULL;
    SDL_Color     color   = {255, 255, 255, 255};

    buf = GetFileBuffer(path, &size);
    if(!buf) {
        return NULL;
    }

    io = SDL_IOFromMem(buf, size);
    if(!io) {
        FreeBuffer(buf);

        return NULL;
    }

    font = TTF_OpenFontIO(io, false, ptsize);
    if(!font) {
        IGNORE_RETURN SDL_CloseIO(io);

        FreeBuffer(buf);

        return NULL;
    }

    surface = TTF_RenderText_Solid(font, text, 0, color);
    if(!surface) {
        TTF_CloseFont(font);

        IGNORE_RETURN SDL_CloseIO(io);

        FreeBuffer(buf);

        return NULL;
    }

    TTF_CloseFont(font);

    if(!SDL_CloseIO(io)) {
        FreeBuffer(buf);

        return NULL;
    }

    FreeBuffer(buf);

    return surface;
}

// Initialization and Deinitialization Functions

PUBLIC
bool InitGraphicsSubsystem(bool disable) {
    bool status = false;

    if(disable) {
        return true;
    }

    status = TTF_Init();
    if(!status) {
        return false;
    }

    return true;
}

PUBLIC
void QuitGraphicsSubsystem(void) {
    TTF_Quit();
}
