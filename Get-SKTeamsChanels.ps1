function Get-SKTeamChannels {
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

    $channelItems = $Data | Where-Object { $_.'Workspace Type' -eq 'Private Channel' -and $_.'Object Type' -eq 'Site' }
    
    $teams = Get-SKTeams -Data $Data

    $fails = @()

    $i = 0
    $iMax = $teams.Count

    $ChannelReport = foreach ($team in $teams) {
        Write-Progress -Activity "Going over teams" -Status $team.DisplayName -PercentComplete (($i/$iMax)*100)
        $teamChannels = $channelItems | Where-Object { $_.'Object Name' -match "$($team.DisplayName)-" -or $_.URL -match $team.Url }
        $channels = Get-MgTeamChannel -TeamId $team.Id -Filter "membershipType eq 'private'"
        foreach ($channel in $teamChannels) {
            $temp = [channel]::new($team)
            $channelInfo = $channels | Where-Object{$channel.'Object Name' -eq "$($team.DisplayName)-$($_.DisplayName)"}
            if(-not $channelInfo){
                $fails += $channel.'Object Name'
                continue
            }
            $temp.ChannelId = $channelInfo.Id
            $temp.ChannelName = $channelInfo.DisplayName
            $temp.ChannelUrl = $channel.Url
            $temp
        }
        $i++
    }

    if ($fails) {
        Write-Host "`nFailed to find corresponding channels for:" -ForegroundColor Red
        $fails | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    }

    return $ChannelReport
}


<#
    .SYNOPSIS
    Returns a list of Teams channels mentioned in the report.

    .DESCRIPTION
    Returns an array containing the Teams and channel information found within the Syskit access report.

    .NOTES
    This will use the Get-SKTeams command in order to recover the Teams information first.

    .LINK
    Get-SKReportContent

    .LINK
    Get-SKTeams

    .EXAMPLE
    Get-SKTeamChannels -Path ".\User Access_2026_07_14.xlsx"
    Returns an array containing the Teams and channel information.

    .EXAMPLE
    $report = Get-SKReportContent -Path ".\User Access_2026_07_14.xlsx"
    $teams = Get-SKTeams -Data $report
    Get-SKTeamChannels -Data $teams
    Returns an array containing the Teams and channel information.
#>