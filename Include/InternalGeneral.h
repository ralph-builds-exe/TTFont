// MIT LICENSE - Copyright (c) Ralph Desir 2026
// Description: 
#ifndef INTERNALGENERAL_H
#define INTERNALGENERAL_H

#include "Native/Native.h"

// Initialization and Deinitialization Functions

PUBLIC
bool InitFileInternal(mrb_state *mrb);

PUBLIC
void QuitFileInternal(void);

PUBLIC
Buffer *GetFileBuffer(const char *path, BufferSize *get_size);

#endif // INTERNALGENERAL_H
