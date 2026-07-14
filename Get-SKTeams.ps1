function Get-SKTeams {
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

    $existingTeams = Get-MgTeam -All:$true
    $fails = @()

    $teamsItems = $Data | Where-Object { $_.'Workspace Type' -eq 'Microsoft Team' -and $_.'Object Type' -eq 'Site' }
    $Teams = foreach ($team in $teamsItems) {
        if($Teams.Url -contains $team.Url){
            continue
        }
        $teamInfo = $existingTeams | Where-Object { $_.DisplayName -eq $team.'Object Name' }
        if (-not $teamInfo) {
            $fails += $team.'Object Name'
            continue
        }
        $temp = [team]::new($teamInfo)
        $temp.Url = $team.Url
        $temp
    }

    if ($fails) {
        Write-Host "Failed to find corresponding Teams for:" -ForegroundColor Red
        $fails | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    }

    return $Teams
}


<#
    .SYNOPSIS
    Returns a list of Teams mentioned in the report.

    .DESCRIPTION
    Returns the Teams' information found within the given file or access data.

    .LINK
    Get-SKReportContent

    .EXAMPLE
    Get-SKTeams -Path ".\User Access_2026_07_14.xlsx"
    Returns an array of the found Teams.

    .EXAMPLE
    $report = Get-SKReportContent -Path ".\User Access_2026_07_14.xlsx"
    Get-SKTeams -Data $report
    Returns an array of the found Teams.
#>

