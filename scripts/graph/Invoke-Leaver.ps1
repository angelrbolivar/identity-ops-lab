# Invoke-Leaver.ps1
# Offboards one user: disable the account, revoke sessions, remove direct group memberships.
# Writes a before and an after file, and fails if the after state is not clean.
#
# Refuses admin and breakglass, and refuses to run if the account is already disabled,
# because then "before" and "after" would prove nothing.
#
# Role-assignable groups need RoleManagement.ReadWrite.Directory as well. This script
# does not ask for it, so a leaver in one of those groups is reported as a failure.
#
# Example: ./Invoke-Leaver.ps1 -UserPrincipalName leaver.test@contoso.onmicrosoft.com

#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Users, Microsoft.Graph.Groups

param(
    [Parameter(Mandatory)]
    [string]$UserPrincipalName,

    [string]$OutDir = (Join-Path $PSScriptRoot '../../evidence/graph-exports')
)

$ErrorActionPreference = 'Stop'

$name = $UserPrincipalName.ToLowerInvariant().Split('@')[0]
if ($name -in @('admin', 'breakglass')) {
    throw "Refused. $UserPrincipalName is a protected account."
}

function Get-LeaverState([string]$UserId) {
    $u = Get-MgUser -UserId $UserId -Property Id, DisplayName, UserPrincipalName, AccountEnabled
    $groups = @(Get-MgUserMemberOf -UserId $UserId -All |
        Where-Object { $_.AdditionalProperties['@odata.type'] -eq '#microsoft.graph.group' })
    [pscustomobject]@{
        CapturedAt        = (Get-Date).ToUniversalTime().ToString('s') + 'Z'
        Id                = $u.Id
        DisplayName       = $u.DisplayName
        UserPrincipalName = $u.UserPrincipalName
        AccountEnabled    = $u.AccountEnabled
        Groups            = @($groups | ForEach-Object {
            [pscustomobject]@{ Id = $_.Id; DisplayName = $_.AdditionalProperties['displayName'] }
        })
    }
}

Connect-MgGraph -NoWelcome -Scopes @(
    'User.ReadWrite.All',
    'User.RevokeSessions.All',
    'GroupMember.ReadWrite.All'
)

try {
    $before = Get-LeaverState $UserPrincipalName
    if (-not $before.AccountEnabled) {
        throw "$UserPrincipalName is already disabled. Nothing was changed."
    }

    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
    $prefix = Join-Path $OutDir "$(Get-Date -Format 'yyyyMMdd')-$name"
    $before | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 "$prefix-before.json"

    Update-MgUser -UserId $before.Id -AccountEnabled:$false
    Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/users/$($before.Id)/revokeSignInSessions" | Out-Null

    foreach ($g in $before.Groups) {
        try {
            Remove-MgGroupMemberByRef -GroupId $g.Id -DirectoryObjectId $before.Id
        } catch {
            Write-Warning "Could not remove $($g.DisplayName): $($_.Exception.Message)"
        }
    }

    $after = Get-LeaverState $before.Id
    $after | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8 "$prefix-after.json"

    if ($after.AccountEnabled -or $after.Groups.Count -gt 0) {
        throw "Offboarding incomplete. Enabled: $($after.AccountEnabled). Groups left: $($after.Groups.Count)."
    }
    Write-Host "Offboarded $($after.UserPrincipalName). Disabled, sessions revoked, $($before.Groups.Count) group(s) removed."
}
finally {
    Disconnect-MgGraph | Out-Null
}
