extends Node2D

signal rung


func interact():
    Sfx.play("bell")
    rung.emit()
