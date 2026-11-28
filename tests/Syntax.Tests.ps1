# ==============================================================================
# Pester AST Syntax Validation Suite
# Validates all .ps1 scripts in WindowsAdminScript for syntax & token validity
# ==============================================================================

Describe "PowerShell AST Syntax Validation" {
    $scriptRoot = Split-Path -Parent $PSScriptRoot
    $scriptFiles = Get-ChildItem -Path $scriptRoot -Recurse -Filter "*.ps1" | 
        Where-Object { $_.FullName -notmatch '\\tests\\' }

    foreach ($file in $scriptFiles) {
        $relPath = $file.FullName.Replace($scriptRoot, "").TrimStart("\")
        It "Script '$relPath' must parse without syntax errors" {
            $tokens = $null
            $errors = $null
            [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors) | Out-Null
            $errorCount = $errors.Count
            if ($errorCount -gt 0) {
                $msg = ($errors | ForEach-Object { "Line $($_.Extent.StartLineNumber): $($_.Message)" }) -join "; "
                Write-Host "Parser Error in $relPath : $msg" -ForegroundColor Red
            }
            $errorCount | Should Be 0
        }
    }
}
