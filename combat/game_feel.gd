class_name GameFeel
extends RefCounted
## Impact feedback switches. A settings menu can flip these; tests can turn them off.

## Camera shake on heavy hits and kills. Off for players sensitive to motion.
static var screen_shake := true
## Short freeze of attacker and target when a hit lands.
static var hitstop := true
