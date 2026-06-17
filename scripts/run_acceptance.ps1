$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot

Write-Host "Test 1: single-cycle CPU, Test_30_Instr.dat"
Push-Location "$Root/src/single-cycle"
iverilog -g2012 -o sccpu.out *.v
vvp sccpu.out +PROGRAM=Test_30_Instr.dat +PROGRAM_WORDS=56 +MAX_CYCLES=60 +DETAIL
Pop-Location

Write-Host ""
Write-Host "Test 2: pipeline CPU, Test_30_Instr.dat"
Push-Location "$Root/src/pipeline"
iverilog -g2012 -o plcpu.out *.v
vvp plcpu.out +PROGRAM=Test_30_Instr.dat +PROGRAM_WORDS=56 +MAX_CYCLES=80 +DETAIL
Pop-Location

Write-Host ""
Write-Host "Test 3: single-cycle CPU, student-ID sorting"
Push-Location "$Root/src/single-cycle"
iverilog -g2012 -o sccpu_sort.out *.v
vvp sccpu_sort.out +PROGRAM=riscv_sidascsorting_sim.dat +PROGRAM_WORDS=55 +MAX_CYCLES=600 +DETAIL
Pop-Location

Write-Host ""
Write-Host "Test 4: pipeline CPU, student-ID sorting"
Push-Location "$Root/src/pipeline"
iverilog -g2012 -o plcpu_sort.out *.v
vvp plcpu_sort.out +PROGRAM=riscv_sidascsorting_sim.dat +PROGRAM_WORDS=55 +MAX_CYCLES=800 +DETAIL
Pop-Location

