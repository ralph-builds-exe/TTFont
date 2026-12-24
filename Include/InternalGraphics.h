// MIT LICENSE - Copyright (c) Ralph Desir 2025
// Description: Internal Graphics Subsystem Management
#ifndef INTERNAL_GRAPHICS_H
#define INTERNAL_GRAPHICS_H

#include "Native/Native.h"

#define DEFAULT_WINDOW_WIDTH  1280
#define DEFAULT_WINDOW_HEIGHT 720

typedef struct {
    double       angle;
    SDL_Texture *texture;
    int          flip;
    int          blend;
}TTFont;

// Misc Functions

PUBLIC
SDL_Surface *CreateSurfaceForTTFont(const char *path, const char *text, float ptsize);

// Initialization and Deinitialization Functions

PUBLIC
bool InitGraphicsSubsystem(bool disable);

PUBLIC
void QuitGraphicsSubsystem(void);

// Graphics Subsystem

PUBLIC
void DefineTTFontClass(mrb_state *mrb, SDL_Renderer *renderer);

#endif // INTERNAL_GRAPHICS_H
