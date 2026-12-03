param(
    [string]$MysqlExe = "mysql",
    [string]$User = "root",
    [string]$HostName = "localhost",
    [int]$Port = 3306,
    [string]$Database = "personal_finance_db"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

$Scripts = @(
    (Join-Path $RepoRoot "database\personal_finance.sql"),
    (Join-Path $RepoRoot "database\seed_data.sql"),
    (Join-Path $RepoRoot "database\demo_queries.sql"),
    (Join-Path $RepoRoot "tests\run_tests.sql")
)

Write-Host "Deploying Personal Finance & Budgeting DBMS (CSL0311) into '$Database'..." -ForegroundColor Cyan
$Password = Read-Host -Prompt "Enter MySQL password for '$User'" -AsSecureString
$Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($Password)
$PlainPwd = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($Bstr)

try {
    foreach ($SqlFile in $Scripts) {
        Write-Host "Running $SqlFile ..." -ForegroundColor Yellow
        Get-Content -Raw -Path $SqlFile | & $MysqlExe -h $HostName -P $Port -u $User "-p$PlainPwd" $Database
        if ($LASTEXITCODE -ne 0) {
            throw "Execution failed on $SqlFile (exit code $LASTEXITCODE)"
        }
    }
    Write-Host "All scripts executed successfully." -ForegroundColor Green
}
finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr)
    $PlainPwd = $null
}
