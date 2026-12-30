class_name NeilCombo
extends Node

# One press starts one swing. Only a fresh press can request the return swing.
var second := false
var queued := false
var recovery := 0.0
@export var continuation_window := 0.22

func tick(delta: float) -> void:
	recovery = maxf(0.0, recovery - delta)

func start() -> void:
	second = recovery > 0
	queued = false
	recovery = 0

func first_frame() -> int:
	return 6 if second else 0

func queue_next() -> void:
	if not second:
		queued = true

func advance() -> bool:
	if not second and queued:
		second = true
		queued = false
		return true
	recovery = 0 if second else continuation_window
	return false

func reset() -> void:
	second = false
	queued = false
