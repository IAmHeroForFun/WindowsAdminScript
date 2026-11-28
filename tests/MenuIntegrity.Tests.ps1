# ==============================================================================
# Pester Menu Integrity & Path Validation Suite
# Validates that all menu items in windows_it_toolkit.ps1 and install.ps1 resolve to existing scripts
# ==============================================================================

Describe "Master Menu & Bootstrapper Path Integrity" {
    $repoRoot = Split-Path -Parent $PSScriptRoot

    $expectedTools = @(
        @{ Id = "1"; Name = "Local Inventory"; Path = "inventory\get_inventory.ps1" }
        @{ Id = "2"; Name = "Network Subnet Discovery"; Path = "inventory\scan_network.ps1" }
        @{ Id = "3"; Name = "Remote WMI Inventory"; Path = "inventory\remote_inventory.ps1" }
        @{ Id = "4"; Name = "Network Security & Socket Auditor"; Path = "network_auditor\audit_network.ps1" }
        @{ Id = "5"; Name = "Shared Folder & Permissions Auditor"; Path = "inventory\audit_folder_permissions.ps1" }
        @{ Id = "6"; Name = "Sherlock Slow PC Debugger"; Path = "slowness_debug\slowness_detective.ps1" }
        @{ Id = "7"; Name = "Windows Search & Indexing Repair"; Path = "search_fixer\fix_search.ps1" }
        @{ Id = "8"; Name = "Windows 11 Debloat & Privacy"; Path = "win11_debloater\debloat.ps1" }
        @{ Id = "9"; Name = "Windows Update & WSUS Repair"; Path = "update_fixer\fix_windows_update.ps1" }
        @{ Id = "10"; Name = "Server Security & Forensic Audit"; Path = "server_audit\audit_server.ps1" }
        @{ Id = "11"; Name = "Printer Manager & Spooler Fixer"; Path = "printer_manager\manage_printers.ps1" }
        @{ Id = "12"; Name = "Network Sharing & SMB Fixer"; Path = "network_sharing_fixer\fix_sharing.ps1" }
        @{ Id = "13"; Name = "Remote Desktop (RDP) Fixer"; Path = "rdp_fixer\fix_rdp.ps1" }
        @{ Id = "14"; Name = "Office Diagnostic & Repair"; Path = "office_fixer\Repair-Office.ps1" }
        @{ Id = "15"; Name = "Outlook PST Recovery & Expander"; Path = "office_fixer\Repair-PST.ps1" }
        @{ Id = "16"; Name = "SQL Database Port & Protocol Fixer"; Path = "sql_database_fixer\fix_sql.ps1" }
        @{ Id = "17"; Name = "Windows Defender Exclusion Engine"; Path = "antivirus_fixer\fix_antivirus.ps1" }
    )

    Context "Target Script File Existence" {
        foreach ($tool in $expectedTools) {
            It "Tool [$($tool.Id)] '$($tool.Name)' target script should exist" {
                $targetFile = Join-Path $repoRoot $tool.Path
                (Test-Path $targetFile) | Should Be $true
            }
        }
    }

    Context "Master Console Menu Matching" {
        $masterMenuScript = Join-Path $repoRoot "windows_it_toolkit.ps1"

        It "Master Console script 'windows_it_toolkit.ps1' exists" {
            (Test-Path $masterMenuScript) | Should Be $true
        }

        $menuContent = Get-Content -Path $masterMenuScript -Raw
        foreach ($tool in $expectedTools) {
            It "windows_it_toolkit.ps1 includes case for Tool [$($tool.Id)]" {
                $expectedCase = "`"$($tool.Id)`""
                $menuContent.Contains($expectedCase) | Should Be $true
            }
        }
    }

    Context "Cloud Bootstrapper Parameter Matching" {
        $installScript = Join-Path $repoRoot "install.ps1"

        It "install.ps1 script exists" {
            (Test-Path $installScript) | Should Be $true
        }

        $installContent = Get-Content -Path $installScript -Raw
        foreach ($tool in $expectedTools) {
            It "install.ps1 dispatches -Tool [$($tool.Id)]" {
                $expectedParam = "-eq `"$($tool.Id)`""
                $installContent.Contains($expectedParam) | Should Be $true
            }
        }
    }
}
