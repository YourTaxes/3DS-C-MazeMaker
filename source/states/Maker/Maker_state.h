#pragma once

#include "datatypes/game_state.h"

typedef struct MenuButton MenuButton;

//returns the state to switch to, just another state logic function
Game_State Maker_Logic(const FrameInput* in, GameContext* ctx);

void Maker_DrawTop(C3D_RenderTarget* target, float eyeOffset);

void Maker_DrawBottom(C3D_RenderTarget* target);

void Maker_End(void);