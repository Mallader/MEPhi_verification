param(
    [ValidateNotNullOrEmpty()]
    [string[]]$Tests = $env:COMPARATOR_REGRESSION_TEST,
    [ValidateSet('original', 'fixed')]
    [string]$Rtl = 'fixed'
)

$ErrorActionPreference = 'Stop'
$availableTests = 'comparator_smoke_test', 'comparator_relations_test',
                  'comparator_reset_test', 'comparator_request_spacing_test'
if (!$Tests) { $Tests = $availableTests }
foreach ($test in $Tests) {
    if ($test -cnotin $availableTests) {
        throw "Unknown test '$test'. Choose one of $($availableTests -join ', ')."
    }
}

$root = Split-Path $PSScriptRoot -Parent
$results = Join-Path $PSScriptRoot "results/$($Rtl.ToLowerInvariant())"
$defines = @()
if ($Rtl -eq 'original') { $defines += '+define+COMPARATOR_ORIGINAL_RTL' }
New-Item -ItemType Directory -Force $results | Out-Null
Push-Location $results
try {
    $binDir = Split-Path (Get-Command vlog.exe).Source
    $uvmSrc = Join-Path (Split-Path $binDir) 'verilog_src/uvm-1.1d/src'
    if (!(Test-Path work)) {
        vlib work
        if ($LASTEXITCODE -ne 0) { throw 'vlib failed' }
    }
    vlog -sv -L mtiUvm "+incdir+$uvmSrc" "+incdir+$root" "+incdir+$root/tb" @defines -l compile.log "$root/tb/comparator_tb_sources.sv"
    if ($LASTEXITCODE -ne 0) { throw 'vlog failed' }

    $failed = @()
    $databases = @()
    foreach ($test in $Tests) {
        $commands = "if {[catch {log -r /tb_top/dut/*; run -all; coverage save $test.ucdb} message]} " +
                    "{puts stderr `$message; quit -f -code 2}; quit -f"
        vsim -c -coverage '-voptargs=+acc' -L mtiUvm -sv_seed 1 -onfinish stop -l "$test.log" -wlf "$test.wlf" work.tb_top "+UVM_TESTNAME=$test" -do $commands
        if ($LASTEXITCODE -ne 0) { throw "vsim failed for $test" }

        $log = @(Get-Content -LiteralPath "$test.log")
        $errors = @($log -match '^# UVM_ERROR\s+:\s+\d+\s*$')
        $fatals = @($log -match '^# UVM_FATAL\s+:\s+\d+\s*$')
        if ($errors.Count -ne 1 -or $fatals.Count -ne 1) {
            throw "Incomplete UVM run for $test. See $results/$test.log"
        }
        if ($errors[0] -notmatch ':\s+0\s*$' -or $fatals[0] -notmatch ':\s+0\s*$') {
            $failed += $test
        }
        $databases += "$test.ucdb"
    }

    vcover merge merged.ucdb @databases
    if ($LASTEXITCODE -ne 0) { throw 'vcover merge failed' }
    vcover report -cvg -details -output coverage.txt merged.ucdb
    if ($LASTEXITCODE -ne 0) { throw 'vcover report failed' }
    if ($failed.Count) { throw "UVM regression failed for $($failed -join ', ')" }
} finally {
    Pop-Location
}
