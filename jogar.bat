@echo off
cd /d "%~dp0"
if exist "C:\Godot\Godot_v4.7.2-stable_win64.exe" (
  start "" "C:\Godot\Godot_v4.7.2-stable_win64.exe" --path "."
) else (
  echo Godot nao encontrado em C:\Godot\Godot_v4.7.2-stable_win64.exe
  pause
)
