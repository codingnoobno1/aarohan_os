# AAROHAN OS build script for Windows without GNU make.
#
#   .\build.ps1          build build\aarohan.elf
#   .\build.ps1 run      build, then boot in QEMU (exit with Ctrl-A then X)
#   .\build.ps1 debug    build, then boot in QEMU waiting for gdb on :1234
#   .\build.ps1 clean    delete build\
#
# Needs LLVM (clang, ld.lld) on PATH and QEMU. Keep the flags in step with the Makefile.
# Set EXTRA_CFLAGS (e.g. -Werror) to add compiler flags.

param([ValidateSet('build', 'run', 'debug', 'clean')][string]$Task = 'build')

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$Target = 'build/aarohan.elf'
$Qemu = if ($env:QEMU) { $env:QEMU } else { 'C:\Program Files\qemu\qemu-system-riscv64.exe' }

# Newer clang wants the CSR instructions' Zicsr extension named explicitly;
# clang 16 and older reject the name. Use it only if the compiler accepts it.
function Get-March {
    $probe = 'rv64imac_zicsr_zifencei'
    try {
        '' | & clang --target=riscv64-unknown-elf "-march=$probe" -x c -c - -o NUL 2>$null
        if ($LASTEXITCODE -eq 0) { return $probe }
    } catch {}
    return 'rv64imac'
}

$Arch = @('--target=riscv64-unknown-elf', "-march=$(Get-March)", '-mabi=lp64', '-mcmodel=medany', '-mno-relax')
$Extra = if ($env:EXTRA_CFLAGS) { $env:EXTRA_CFLAGS -split '\s+' | Where-Object { $_ } } else { @() }
$CFlags = $Arch + @('-std=c11', '-ffreestanding', '-fno-stack-protector', '-fno-pic',
    '-fno-asynchronous-unwind-tables', '-Wall', '-Wextra', '-O2', '-g', '-Ikernel') + $Extra
$AsFlags = $Arch + @('-g')

$Srcs = @('boot/start.S', 'kernel/trap_entry.S', 'kernel/main.c', 'kernel/sbi.c', 'kernel/printf.c',
    'kernel/trap.c', 'kernel/timer.c', 'kernel/fdt.c', 'kernel/memory.c', 'kernel/scheduler.c')

function Invoke-Tool([string]$Exe, [string[]]$ToolArgs) {
    Write-Host "$Exe $($ToolArgs -join ' ')"
    & $Exe @ToolArgs
    if ($LASTEXITCODE -ne 0) { throw "$Exe failed with exit code $LASTEXITCODE" }
}

function Build-Kernel {
    $objs = foreach ($src in $Srcs) {
        $obj = 'build/' + [IO.Path]::ChangeExtension($src, '.o')
        New-Item -ItemType Directory -Force (Split-Path $obj) | Out-Null
        $flags = if ($src.EndsWith('.S')) { $AsFlags } else { $CFlags }
        Invoke-Tool 'clang' ($flags + @('-c', $src, '-o', $obj))
        $obj
    }
    Invoke-Tool 'ld.lld' (@('-T', 'linker.ld', '--no-relax', '-nostdlib', '-o', $Target) + $objs)
}

$QemuArgs = @('-machine', 'virt', '-nographic', '-bios', 'default', '-m', '128M', '-kernel', $Target)

switch ($Task) {
    'build' { Build-Kernel }
    'run'   { Build-Kernel; & $Qemu @QemuArgs }
    'debug' { Build-Kernel; & $Qemu @($QemuArgs + @('-s', '-S')) }
    'clean' { if (Test-Path build) { Remove-Item -Recurse -Force build } }
}
