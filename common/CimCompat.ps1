<#
.SYNOPSIS
    Universal Dual-Engine CIM / WMI Compatibility Layer
.DESCRIPTION
    Provides unified queries across Windows PowerShell 2.0 - 5.1 and modern PowerShell Core 6.0 - 7.5+.
    Uses Get-CimInstance where supported (WS-Management / DCOM) and seamlessly falls back to Get-WmiObject on legacy hosts.
#>

function Get-SystemWmiInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$ClassName,

        [Parameter(Position = 1)]
        [string]$Namespace = "root/cimv2",

        [Parameter(Position = 2)]
        [string]$Filter = "",

        [int]$TimeoutSeconds = 10
    )

    if (Get-Command Get-CimInstance -ErrorAction SilentlyContinue) {
        $params = @{
            ClassName = $ClassName
            ErrorAction = "SilentlyContinue"
        }
        if ($Namespace) { $params.Namespace = $Namespace }
        if ($Filter) { $params.Filter = $Filter }
        if ($TimeoutSeconds -gt 0) {
            $cimOpt = New-CimSessionOption -Protocol Dcom
            # Fall back to standard CIM invocation
        }
        return (Get-CimInstance @params)
    } else {
        $params = @{
            Class = $ClassName
            ErrorAction = "SilentlyContinue"
        }
        if ($Namespace) { $params.Namespace = $Namespace }
        if ($Filter) { $params.Filter = $Filter }
        return (Get-WmiObject @params)
    }
}
