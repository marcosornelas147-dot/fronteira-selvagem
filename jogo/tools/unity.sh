#!/bin/bash
set -eu
cd "$(dirname "$0")"/..
mkdir -p UnityURP/Assets/Resources
cp art/*_n.png art/*.jpg art/{capim,salvia,folha,icon}.png art/*.wav art/Rye.ttf art/rye.LICENSE UnityURP/Assets/Resources/
godot --headless -s tools/ponte.gd
