class_name Layers
extends RefCounted
## Physics layer bits shared by every combat node.

const WORLD := 1
const PLAYER_BODY := 1 << 1
const ENEMY_BODY := 1 << 2
const PLAYER_HURTBOX := 1 << 3
const ENEMY_HURTBOX := 1 << 4
