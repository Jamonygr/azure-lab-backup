[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$SubscriptionId,

    [Parameter(Mandatory = $true)]
    [string]$VaultResourceGroupName,

    [Parameter(Mandatory = $true)]
    [string]$VaultName,

    [Parameter(Mandatory = $false)]
    [string]$VmName,

    [Parameter(Mandatory = $false)]
    [string]$StorageAccountName,

    [Parameter(Mandatory = $false)]
    [string]$FileShareName,

    [Parameter(Mandatory = $false)]
    [string]$MonitoringResourceGroupName,

    [Parameter(Mandatory = $false)]
    [string]$WorkspaceName,

    [Parameter(Mandatory = $false)]
    [string]$ResourceGuardId,

    [Parameter(Mandatory = $false)]
    [switch]$SkipMonitoring
)

$ErrorActionPreference = "Stop"

function Write-Check {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [bool]$Passed,

        [Parameter(Mandatory = $false)]
        [string]$Detail = ""
    )

    $status = if ($Passed) { "PASS" } else { "FAIL" }
    $line = "[{0}] {1}" -f $status, $Name
    if ($Detail) {
        $line = "{0} - {1}" -f $line, $Detail
    }
    Write-Host $line

    if (-not $Passed) {
        throw "Validation failed: $Name"
    }
}

function Invoke-AzCliJson {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    $stderrFile = New-TemporaryFile
    try {
        $output = & az @Arguments --only-show-errors --output json 2> $stderrFile
        $errorOutput = Get-Content -LiteralPath $stderrFile -Raw
    }
    finally {
        Remove-Item -LiteralPath $stderrFile -Force -ErrorAction SilentlyContinue
    }

    if ($LASTEXITCODE -ne 0) {
        throw (@($output, $errorOutput) -join [Environment]::NewLine)
    }

    if ([string]::IsNullOrWhiteSpace($output)) {
        return $null
    }

    return $output | ConvertFrom-Json
}

Write-Host "Azure Backup Lab validation starting..."

$account = Invoke-AzCliJson -Arguments @("account", "show")
Write-Check -Name "Azure CLI login" -Passed ($null -ne $account) -Detail $account.user.name

if ($SubscriptionId) {
    & az account set --subscription $SubscriptionId | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to set subscription $SubscriptionId."
    }
    Write-Check -Name "Subscription selected" -Passed $true -Detail $SubscriptionId
}

$vault = Invoke-AzCliJson -Arguments @(
    "backup", "vault", "show",
    "--resource-group", $VaultResourceGroupName,
    "--name", $VaultName
)
Write-Check -Name "Recovery Services Vault exists" -Passed ($null -ne $vault) -Detail $vault.name

$policies = Invoke-AzCliJson -Arguments @(
    "backup", "policy", "list",
    "--resource-group", $VaultResourceGroupName,
    "--vault-name", $VaultName
)

$vmPolicy = @($policies | Where-Object { $_.name -like "bkpol-vm-*" })
Write-Check -Name "VM backup policy exists" -Passed ($vmPolicy.Count -gt 0) -Detail ($vmPolicy.name -join ", ")

if ($VmName) {
    $vmItems = Invoke-AzCliJson -Arguments @(
        "backup", "item", "list",
        "--resource-group", $VaultResourceGroupName,
        "--vault-name", $VaultName,
        "--backup-management-type", "AzureIaasVM",
        "--workload-type", "VM"
    )

    $protectedVm = @($vmItems | Where-Object { $_.properties.friendlyName -eq $VmName -or $_.name -like "*$VmName*" })
    Write-Check -Name "Protected VM registered" -Passed ($protectedVm.Count -gt 0) -Detail $VmName
}

if ($StorageAccountName -and $FileShareName) {
    $fileSharePolicy = @($policies | Where-Object { $_.name -like "bkpol-afs-*" })
    Write-Check -Name "File-share backup policy exists" -Passed ($fileSharePolicy.Count -gt 0) -Detail ($fileSharePolicy.name -join ", ")

    $fileShareItems = Invoke-AzCliJson -Arguments @(
        "backup", "item", "list",
        "--resource-group", $VaultResourceGroupName,
        "--vault-name", $VaultName,
        "--backup-management-type", "AzureStorage",
        "--workload-type", "AzureFileShare"
    )

    $protectedShare = @(
        $fileShareItems | Where-Object {
            $_.properties.friendlyName -eq $FileShareName -or
            $_.name -like "*$FileShareName*" -or
            $_.properties.containerName -like "*$StorageAccountName*"
        }
    )
    Write-Check -Name "Protected file share registered" -Passed ($protectedShare.Count -gt 0) -Detail $FileShareName
}

if (-not $SkipMonitoring) {
    $diagnostics = Invoke-AzCliJson -Arguments @(
        "monitor", "diagnostic-settings", "list",
        "--resource", $vault.id
    )
    Write-Check -Name "Vault diagnostic setting exists" -Passed (@($diagnostics.value).Count -gt 0)

    if ($MonitoringResourceGroupName -and $WorkspaceName) {
        $workspace = Invoke-AzCliJson -Arguments @(
            "monitor", "log-analytics", "workspace", "show",
            "--resource-group", $MonitoringResourceGroupName,
            "--workspace-name", $WorkspaceName
        )
        Write-Check -Name "Log Analytics workspace exists" -Passed ($null -ne $workspace) -Detail $workspace.name
    }
}

if ($ResourceGuardId) {
    $resourceGuard = Invoke-AzCliJson -Arguments @(
        "resource", "show",
        "--ids", $ResourceGuardId
    )
    Write-Check -Name "Resource Guard exists" -Passed ($null -ne $resourceGuard) -Detail $resourceGuard.name
}

Write-Host "Azure Backup Lab validation completed successfully."
