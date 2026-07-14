function Get-SKGroups {
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'File')]
        # User access file from which you want to export the user access.
        [System.IO.FileInfo]$Path,

        [Parameter(Mandatory = $true, ParameterSetName = 'Access', ValueFromPipeline = $true)]
        # Access matrix.
        [System.Array]$Data
    )

    if ($PSCmdlet.ParameterSetName -eq 'File') {
        $Data = Get-SKReportContent @PSBoundParameters 
    }

    $existingGroups = Get-MgGroup -All:$true
    $fails = @()

    $givenThrough = 'Security Group', 'SharePoint Group', 'Microsoft 365 Group'
    $workspaceType = 'Microsoft 365 Group', 'SharePoint Site'

    $groupItems = $Data | Where-Object { $givenThrough -contains $_.'Given Through' -and $workspaceType -contains $_.'Workspace Type' }
    $Groups = foreach ($group in $groupItems) {
        if ($group.Details -match ' => ') {
            $groupName = $group.Details.Split('>')[1].Trim()
        }
        else {
            $groupName = $group.Details
        }
        $groupInfo = $existingGroups | Where-Object{$_.DisplayName -eq $groupName}
        if(-not $groupInfo){
            $fails += $groupName
            continue
        }
        $groupInfo
    }

    if ($fails) {
        Write-Host "`nFailed to find corresponding groups for:" -ForegroundColor Red
        $fails | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    }

    return $Groups
}


<#
    .SYNOPSIS
    Return the groups information within the report.

    .DESCRIPTION
    Returns the group information from the Microsoft365 and security groups mentioned in the Syskit access report.

    .LINK
    Get-SKReportContent

    .EXAMPLE
    Get-SKGroups -Path ".\User Access_2026_07_14.xlsx"
    Returns an array of the found groups.

    .EXAMPLE
    $report = Get-SKReportContent -Path ".\User Access_2026_07_14.xlsx"
    Get-SKGroups -Data $report
    Returns an array of the found groups.
#>

