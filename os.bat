@echo off
setlocal enabledelayedexpansion

REM =====================================================
REM  AAROHAN OS – Prototype 0.1
REM  Folder and Blank File Generator (Windows Compatible)
REM =====================================================

set ROOT=%CD%\AAROHAN_OS

echo [*] Creating AAROHAN OS structure...
mkdir "%ROOT%" >nul 2>nul
mkdir "%ROOT%\boot" >nul 2>nul
mkdir "%ROOT%\kernel" >nul 2>nul

REM --- Create Blank Files ---
echo. > "%ROOT%\boot\start.S"
echo. > "%ROOT%\kernel\main.c"
echo. > "%ROOT%\kernel\scheduler.c"
echo. > "%ROOT%\kernel\memory.c"
echo. > "%ROOT%\Makefile"

REM --- Optional Readme to Identify Build ---
(
echo AAROHAN OS – Prototype 0.1
echo ----------------------------------------
echo Blank project structure generated successfully.
echo Use LLVM / QEMU-RISCV64 toolchain for next steps.
) > "%ROOT%\README.txt"

echo [✓] Folder structure and blank files created successfully.
echo Root folder: %ROOT%
pause
