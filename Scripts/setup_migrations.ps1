<#
.SYNOPSIS
    Applies incremental Database-as-Code migrations V1 through V5 into a target database.
.EXAMPLE
    .\scripts\setup_migrations.ps1 -MysqlExe "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -Database personal_finance_db
#>
param(
    [string]$MysqlExe = "mysql",
    [string]$User = "root",
    [string]$HostName = "localhost",
    [int]$Port = 3306,
    [string]$Database = "personal_finance_db"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$MigrationDir = Join-Path $RepoRoot "migrations"

$Migrations = Get-ChildItem -Path $MigrationDir -Filter "V*.sql" | Sort-Object Name

$Password = Read-Host -Prompt "Enter MySQL password for '$User'" -AsSecureString
$Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($Password)
$PlainPwd = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($Bstr)

try {
    Write-Host "Ensuring database '$Database' exists..." -ForegroundColor Cyan
    "CREATE DATABASE IF NOT EXISTS ``$Database`` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" |
        & $MysqlExe -h $HostName -P $Port -u $User "-p$PlainPwd"

    foreach ($File in $Migrations) {
        Write-Host "Applying migration $($File.Name) ..." -ForegroundColor Yellow
        Get-Content -Raw -Path $File.FullName | & $MysqlExe -h $HostName -P $Port -u $User "-p$PlainPwd" $Database
        if ($LASTEXITCODE -ne 0) {
            throw "Migration failed on $($File.Name) (exit code $LASTEXITCODE)"
        }
    }
    Write-Host "All migrations applied successfully." -ForegroundColor Green
}
finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr)
    $PlainPwd = $null
}
