<#
.SYNOPSIS
    EzPy Turtle example
.DESCRIPTION
    Shows using Turtle with EzPy

    Takes 10 different random steps with Python's Turtle.

    Constructs the object and main loop, and invokes it a few times.
#>
$turtleLoop = ezpy "for i in range(10)" @(
    "t.speed(10)"
    "steps = int(random() * 100)"
    "angle = int(random() * 360)"
    "t.right(angle)"
    "t.fd(steps)"
    "t.right(angle)"
    "t.fd(steps)"
) 


$turtlePy = ezpy "
from turtle import Turtle
from random import random

t = Turtle()
$TurtleLoop

t.screen.mainLoop()
"

$turtlePy.Invoke()
$turtlePy | Invoke-EzPy 
$turtlePy.Invoke()

return 
