enum objectType {
    site
    documentLibrary
    folder
}

enum accessSource {
    teams
    sharePoint
    security
    microsoft
}

class permission {
    [System.String]$Name
    [System.String]$Url
    [objectType]$Type
    [accessSource]$Source
}

class team {
    [System.String]$DisplayName
    [System.String]$Id
    [System.String]$Description
    [System.String]$Url
    [channel[]]$Channels
    team (
        $Object
    ) {
        $this.DisplayName = $Object.DisplayName
        $this.Id = $Object.Id
        $this.Description = $Object.Description
    }

    [System.String] ToString(){
        return $this.DisplayName
    }
}

class channel {
    [System.String]$ChannelName
    [System.String]$ChannelId
    [System.String]$ChannelUrl
    [System.String] ToString(){
        return $this.ChannelName
    }
}

. $PSScriptRoot\Get-SKReportContent.ps1
. $PSScriptRoot\Get-SKTeams.ps1
. $PSScriptRoot\Get-SKGroups.ps1
. $PSScriptRoot\Get-SKTeamChannels.ps1