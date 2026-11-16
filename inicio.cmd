@echo off
title Servidor de Inventario FONPESCA - Localhost:5002
color 0B
echo =======================================================================
echo          SISTEMA DE CONTROL DE INVENTARIO INSTITUCIONAL
echo                            FONPESCA
echo =======================================================================
echo.
echo  [*] Iniciando el servidor local de desarrollo...
echo  [*] El sistema se abrira automaticamente en tu navegador web.
echo  [*] Direccion local: http://localhost:5002
echo  [*] Presione CTRL+C en esta consola para detener el servidor.
echo.
echo =======================================================================
echo.

:: Open the default browser to the localhost address
start "" "http://localhost:5002"

:: Run the Flask application
python app.py

echo.
echo =======================================================================
echo  Servidor detenido. Presione cualquier tecla para cerrar.
echo =======================================================================
pause > null
