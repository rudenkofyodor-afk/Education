param([string]$Compiler = 'g++')

$ErrorActionPreference = 'Stop'
$build = Join-Path ([System.IO.Path]::GetTempPath()) ('education-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $build | Out-Null
$cases = 0

function Test-Program($Program, $InputText, $Expected, $ExitCode = 0) {
    $actual = @($InputText | & (Join-Path $build "$Program.exe") 2>$null)
    $actualExit = $LASTEXITCODE
    if ($actualExit -ne $ExitCode -or ($actual -join '\n') -cne ($Expected -join '\n')) {
        throw "$Program, input [$InputText]: got exit $actualExit and [$actual], expected exit $ExitCode and [$Expected]"
    }
    $script:cases++
}

try {
    foreach ($program in '1-raschet-stoimosti-poezdki', '2-raschet-reytinga-igroka', '1.1-kalkulyator', '1.2-padenie-myachika') {
        & $Compiler -std=c++17 -Wall -Wextra -Wpedantic -Werror (Join-Path $PSScriptRoot "$program.cpp") -o (Join-Path $build "$program.exe")
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $program" }
    }

    Test-Program '1-raschet-stoimosti-poezdki' '250 7.2 60.50' @('18.00', '1089.00')
    Test-Program '1-raschet-stoimosti-poezdki' '50 7.5 60' @('3.75', '225.00')
    Test-Program '1-raschet-stoimosti-poezdki' '0 7.5 60' @('0.00', '0.00')
    Test-Program '1-raschet-stoimosti-poezdki' '10 -1 60' @() 1
    Test-Program '1-raschet-stoimosti-poezdki' '10 7.5' @() 1

    Test-Program '2-raschet-reytinga-igroka' '10' @('10', '12', '11', '11', '10')
    Test-Program '2-raschet-reytinga-igroka' '-2' @('-2', '0', '-1', '-1', '-2')
    Test-Program '2-raschet-reytinga-igroka' '9223372036854775805' @('9223372036854775805', '9223372036854775807', '9223372036854775806', '9223372036854775806', '9223372036854775805')
    Test-Program '2-raschet-reytinga-igroka' '9223372036854775806' @() 1
    Test-Program '2-raschet-reytinga-igroka' '-9223372036854775808' @('-9223372036854775808', '-9223372036854775806', '-9223372036854775807', '-9223372036854775807', '-9223372036854775808')
    Test-Program '2-raschet-reytinga-igroka' 'oops' @() 1

    Test-Program '1.1-kalkulyator' '1.5 2.25 +' @('1.5 + 2.25 = 3.75')
    Test-Program '1.1-kalkulyator' '34 32 -' @('34 - 32 = 2')
    Test-Program '1.1-kalkulyator' '-1.5 4 *' @('-1.5 * 4 = -6')
    Test-Program '1.1-kalkulyator' '7 2 /' @('7 / 2 = 3.5')
    Test-Program '1.1-kalkulyator' '7 2 ^' @()
    Test-Program '1.1-kalkulyator' '7 0 /' @() 1
    Test-Program '1.1-kalkulyator' '7 -0 /' @() 1
    Test-Program '1.1-kalkulyator' '7 x +' @() 1

    Test-Program '1.2-padenie-myachika' '20' @('20.00', '15.10', '0.40', '0.00', '0.00', '0.00')
    Test-Program '1.2-padenie-myachika' '0' @('0.00', '0.00', '0.00', '0.00', '0.00', '0.00')
    Test-Program '1.2-padenie-myachika' '200' @('200.00', '195.10', '180.40', '155.90', '121.60', '77.50')
    Test-Program '1.2-padenie-myachika' '4.9' @('4.90', '0.00', '0.00', '0.00', '0.00', '0.00')
    Test-Program '1.2-padenie-myachika' '-1' @() 1
    Test-Program '1.2-padenie-myachika' 'oops' @() 1

    Write-Output "$cases tests passed."
}
finally {
    Get-ChildItem -LiteralPath $build -Filter '*.exe' -File | Remove-Item
    Remove-Item -LiteralPath $build
}
