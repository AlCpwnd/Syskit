function Get-SKReportContent {
    param(
        [Parameter(Mandatory = $true)]
        # User access file from which you want to export the data.
        [System.IO.FileInfo]$Path
    )

    $xls = Import-Excel @PSBoundParameters
    if ($xls[0].'User Access') {
        $xls = Import-Excel @PSBoundParameters -StartRow 6
    }

    return $xls
}


<#
    .SYNOPSIS
    Extracts the contents of the given report.

    .DESCRIPTION
    Return the contents of the given Syskit Excel access report.

    .NOTES
    This script assumes the user access report has been exported in English.
    This function is mainly used by other functions in case a file is used instead of the access data directly.

    .LINK
    https://github.com/AlCpwnd/Syskit#

    .LINK
    Import-Excel

    .EXAMPLE
    Get-SKReportContent -Path ".\User Access_2026_07_14.xlsx"

    .EXAMPLE
    $report = Get-SKReportContent -Path ".\User Access_2026_07_14.xlsx"
#>

