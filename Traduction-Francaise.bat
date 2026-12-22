@echo off
rem Lanceur Windows de la traduction francaise de Conbunn Cardboard.
rem Double-clic : menu interactif. Arguments : install | uninstall | status [--path DOSSIER_DATA]
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Traduction-Francaise.ps1" %*
if errorlevel 1 pause
