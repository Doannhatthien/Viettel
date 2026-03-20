@echo off
echo ===================================
echo  Restart SQL Server SQLEXPRESS
echo ===================================
net stop "MSSQL$SQLEXPRESS"
timeout /t 2 /nobreak >nul
net start "MSSQL$SQLEXPRESS"
echo.
echo ===================================
echo  XONG! SQL Server da restart.
echo  Quay lai VS Code va thu lai.
echo ===================================
pause
