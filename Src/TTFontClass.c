// MIT LICENSE - Copyright (c) Ralph Desir 2026
// Description: 
#include "Internal.h"

PRIVATE SDL_Renderer *private_renderer = NULL;

// TTFont Class Functions

PRIVATE
void DestroyTTFont(TTFont *ttfont) {
    if(!ttfont) {
        return;
    }

    if(ttfont->texture) {
        SDL_DestroyTexture(ttfont->texture);
    }

    FreeBuffer(ttfont);
}

PRIVATE
TTFont *CreateTTFont(const char *path, const char *text, float ptsize) {
    TTFont      *ttfont  = NULL;
    SDL_Surface *surface = NULL;

    ttfont = CallocBuffer(1, sizeof(TTFont));
    if(!ttfont) {
        return NULL;
    }

    surface = CreateSurfaceForTTFont(path, text, ptsize);
    if(!surface) {
        DestroyTTFont(ttfont);

        return NULL;
    }

    ttfont->texture = SDL_CreateTextureFromSurface(private_renderer, surface);
    if(!ttfont->texture) {
        SDL_DestroySurface(surface);

        DestroyTTFont(ttfont);

        return NULL;
    }

    SDL_DestroySurface(surface);

    ttfont->blend = SDL_BLENDMODE_BLEND;
    ttfont->flip  = SDL_FLIP_NONE;
    ttfont->angle = 0.0;

    return ttfont;
}

PUBLIC
bool UpdateTTFont(TTFont     *ttfont,
                  SDL_FRect  *src,
                  SDL_FRect  *dest,
                  SDL_FPoint *center,
                  SDL_Color  *color) {
    bool status = true;

    status = SDL_SetTextureBlendMode(ttfont->texture, ttfont->blend);
    if(!status) {
        return false;
    }

    status = SDL_SetTextureAlphaMod(ttfont->texture, color->a);
    if(!status) {
        return false;
    }

    status = SDL_SetTextureColorMod(ttfont->texture,
                                    color->r,
                                    color->g,
                                    color->b);
    if(!status) {
        return false;
    }

    status = SDL_RenderTextureRotated(private_renderer,
                                      ttfont->texture,
                                      src,
                                      dest,
                                      ttfont->angle,
                                      center,
                                      ttfont->flip);
    if(!status) {
        return false;
    }

    return true;
}

// Graphics Subsystem

PRIVATE
void SetInstanceVariableDest(mrb_state *mrb, mrb_value self, SDL_Texture *texture) {
    mrb_value argument_values[4] = {0};
    float     width              = 0.0;
    float     height             = 0.0;

    if(!SDL_GetTextureSize(texture, &width, &height)) {
        RaiseRuntimeError(mrb);
    }

    argument_values[0] = mrb_float_value(mrb, 0.0);
    argument_values[1] = mrb_float_value(mrb, 0.0);
    argument_values[2] = mrb_float_value(mrb, width);
    argument_values[3] = mrb_float_value(mrb, height);

    SetInstanceVariable(mrb, self, "@dest", MrbObjNew(mrb, "Rect", 4, argument_values));
}

PRIVATE
void SetInstanceVariableColor(mrb_state *mrb, mrb_value self) {
    mrb_value argument_values[4] = {0};

    argument_values[0] = mrb_int_value(mrb, 255);
    argument_values[1] = mrb_int_value(mrb, 255);
    argument_values[2] = mrb_int_value(mrb, 255);
    argument_values[3] = mrb_int_value(mrb, 255);

    SetInstanceVariable(mrb, self, "@color", MrbObjNew(mrb, "Color", 4, argument_values));
}

PRIVATE
void SetInstanceVariableCenter(mrb_state *mrb, mrb_value self) {
    mrb_value argument_values[4] = {0};

    argument_values[0] = mrb_float_value(mrb, 0.0);
    argument_values[1] = mrb_float_value(mrb, 0.0);

    SetInstanceVariable(mrb, self, "@center", MrbObjNew(mrb, "Point", 2, argument_values));
}

PRIVATE
void DupInstanceVariableDest(mrb_state *mrb, mrb_value original, mrb_value copy) {
    SetInstanceVariable(mrb,
                        copy,
                        "@dest",
                        MrbObjDup(mrb, original, "@dest"));
}

PRIVATE
void DupInstanceVariableCenter(mrb_state *mrb, mrb_value original, mrb_value copy) {
    SetInstanceVariable(mrb,
                        copy,
                        "@center",
                        mrb_obj_dup(mrb, GetInstanceVariable(mrb, original, "@center")));
}

PRIVATE
void DupInstanceVariableColor(mrb_state *mrb, mrb_value original, mrb_value copy) {
    SetInstanceVariable(mrb,
                        copy,
                        "@color",
                        mrb_obj_dup(mrb, GetInstanceVariable(mrb, original, "@color")));
}

PRIVATE
void ttfont_dispose(mrb_state *mrb, Buffer *ttfont) {
    UNUSED_ARGUMENT mrb;

    DestroyTTFont(ttfont);
}

PRIVATE struct mrb_data_type ttfont_data = { "TTFont", ttfont_dispose };

PRIVATE
mrb_value initialize(mrb_state *mrb, mrb_value self) {
    TTFont   *ttfont = NULL;
    mrb_value path   = {0};
    mrb_value str    = {0};
    mrb_float ptsize = 0;

    IGNORE_RETURN mrb_get_args(mrb, "SSf", &path, &str, &ptsize);

    ttfont = CreateTTFont(mrb_str_to_cstr(mrb, path),
                          mrb_str_to_cstr(mrb, str),
                          ptsize);
    if(!ttfont) {
        RaiseRuntimeError(mrb);
    }

    SetInstanceVariableDest  (mrb, self, ttfont->texture);
    SetInstanceVariableCenter(mrb, self);
    SetInstanceVariableColor (mrb, self);

    DATA_PTR(self)  = ttfont;
    DATA_TYPE(self) = &ttfont_data;

    return self;
}

PRIVATE
mrb_value initialize_copy(mrb_state *mrb, mrb_value copy) {
    mrb_value  original = {0};
    TTFont    *source   = NULL;
    TTFont    *dest     = NULL;

    IGNORE_RETURN mrb_get_args(mrb, "o", &original);

    source = DATA_PTR(original);
    dest   = mrb_calloc(mrb, 1, sizeof(TTFont));
    *dest  = *source;

    source->texture->refcount++;

    DupInstanceVariableDest  (mrb, original, copy);
    DupInstanceVariableCenter(mrb, original, copy);
    DupInstanceVariableColor (mrb, original, copy);

    DATA_PTR(copy)  = dest;
    DATA_TYPE(copy) = DATA_TYPE(original);

    return copy;
}

PRIVATE
mrb_value update(mrb_state *mrb, mrb_value self) {

    if(!UpdateTTFont(DATA_PTR(self),
                     NULL,
                     DATA_PTR(GetInstanceVariable(mrb, self, "@dest")),
                     DATA_PTR(GetInstanceVariable(mrb, self, "@center")),
                     DATA_PTR(GetInstanceVariable(mrb, self, "@color")))) {
        RaiseRuntimeError(mrb);
    }

    return mrb_nil_value();
}

PRIVATE
mrb_value dest(mrb_state *mrb, mrb_value self) {
    return GetInstanceVariable(mrb, self, "@dest");
}

PRIVATE
mrb_value color(mrb_state *mrb, mrb_value self) {
    return GetInstanceVariable(mrb, self, "@color");
}

PRIVATE
mrb_value center(mrb_state *mrb, mrb_value self) {
    return GetInstanceVariable(mrb, self, "@center");
}

PRIVATE
mrb_value get_angle(mrb_state *mrb, mrb_value self) {
    TTFont *ttfont = DATA_PTR(self);

    return mrb_float_value(mrb, ttfont->angle);
}

PRIVATE
mrb_value get_flip(mrb_state *mrb, mrb_value self) {
    TTFont *ttfont = DATA_PTR(self);

    return mrb_int_value(mrb, ttfont->flip);
}

PRIVATE
mrb_value get_blend(mrb_state *mrb, mrb_value self) {
    TTFont *ttfont = DATA_PTR(self);

    return mrb_int_value(mrb, ttfont->blend);
}

PRIVATE
mrb_value set_angle(mrb_state *mrb, mrb_value self) {
    TTFont     *ttfont = NULL;
    mrb_float  angle = 0.0;

    IGNORE_RETURN mrb_get_args(mrb, "f", &angle);

    ttfont        = DATA_PTR(self);
    ttfont->angle = angle;

    return mrb_float_value(mrb, ttfont->angle);
}

PRIVATE
mrb_value set_flip(mrb_state *mrb, mrb_value self) {
    TTFont   *ttfont = NULL;
    mrb_int  flip  = 0;

    IGNORE_RETURN mrb_get_args(mrb, "i", &flip);

    ttfont       = DATA_PTR(self);
    ttfont->flip = flip;

    return mrb_int_value(mrb, ttfont->flip);
}

PRIVATE
mrb_value set_blend(mrb_state *mrb, mrb_value self) {
    TTFont   *ttfont = NULL;
    mrb_int  blend = 0;

    IGNORE_RETURN mrb_get_args(mrb, "i", &blend);

    ttfont        = DATA_PTR(self);
    ttfont->blend = blend;

    return mrb_int_value(mrb, ttfont->blend);
}

PUBLIC
void DefineTTFontClass(mrb_state *mrb, SDL_Renderer *renderer) {
    struct RClass *ttfont = NULL;

    private_renderer = renderer;

    SAVE_ARENA(mrb, arena_index);

    ttfont = mrb_define_class(mrb, "TTFont", mrb->object_class);
    SET_INSTANCE_TYPE(ttfont);

    mrb_define_method(mrb, ttfont, "initialize",      initialize,      MRB_ARGS_REQ(3));
    mrb_define_method(mrb, ttfont, "initialize_copy", initialize_copy, MRB_ARGS_REQ(1));
    mrb_define_method(mrb, ttfont, "update",          update,          MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "dest",            dest,            MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "color",           color,           MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "center",          center,          MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "angle",           get_angle,       MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "flip",            get_flip,        MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "blend",           get_blend,       MRB_ARGS_NONE());
    mrb_define_method(mrb, ttfont, "angle=",          set_angle,       MRB_ARGS_REQ(1));
    mrb_define_method(mrb, ttfont, "flip=",           set_flip,        MRB_ARGS_REQ(1));
    mrb_define_method(mrb, ttfont, "blend=",          set_blend,       MRB_ARGS_REQ(1));

    RESTORE_ARENA(mrb, arena_index);
}
