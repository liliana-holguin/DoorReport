$cardholderFile = "I:\DNAFusion Test\cardholder.ttx"
$accessLogFile = "I:\DNAFusion Test\test.ttx"

$startTime = [DateTime]::Parse("12:00:00AM")
$endTime = [DateTime]::Parse("9:00:00AM")

$seenPerDay = @{}

$cardholderContent = Get-Content -Path $cardholderFile
$nameToGroup = @{}
$currentGroup = ""

foreach ($line in $cardholderContent) {
    if ($line -match '"Group:\s*([^"]+)"') {
        $currentGroup = $matches[1]
    }
    elseif ($line -match '^"([^"]+)"\s+' -and $currentGroup -ne "" -and $line -notmatch '"ID"' -and $line -notmatch '"Group:"' -and $line -notmatch '"Unknown"' -and $line -notmatch '"Outside Contractors"') {
        $name = $matches[1]
        if ($name -ne "" -and $name -ne "Name") {
            $normalizedName = $name -replace ', ', ','
            $nameToGroup[$normalizedName] = $currentGroup
        }
    }
}

$allResults = @()
$operationsResults = @()
$accountingResults = @()
$HRResults = @()
$ITResults = @()
$executiveResults = @()

$accessLogContent = Get-Content -Path $accessLogFile

foreach ($line in $accessLogContent) {
    if ($line -match '^(\d{1,2}/\d{1,2}/\d{4})\s+(\d{1,2}:\d{2}:\d{2}[AP]M)\s+"([^"]+)".+"([^"]+)"\s+') {
        $date = $matches[1]
        $time = $matches[2]
        $address = $matches[3]
        $name = $matches[4]
        
        $eventTime = [DateTime]::Parse($time)
        if ($eventTime.TimeOfDay -ge $startTime.TimeOfDay -and $eventTime.TimeOfDay -le $endTime.TimeOfDay) {
            $group = if ($nameToGroup.ContainsKey($name)) { $nameToGroup[$name] } else { "Unknown" }
            
            if ($group -eq "Unknown" -or $group -eq "Outside Contractors") {
                continue
            }

            $dayKey = "$date|$name"
            if ($seenPerDay.ContainsKey($dayKey)) {
                continue
            }
            $seenPerDay[$dayKey] = $true
            
            $record = [PSCustomObject]@{
                Date = $date
                Name = $name
                Time = $time
                Address = $address
                Group = $group
            }
            $allResults += $record
            if ($group -eq "System Operators" -or $group -eq "lineCrew" -or $group -eq "Substation Techs" -or $group -eq "Engineering" -or $group -eq "Metering") {
                $operationsResults += $record
            }
            elseif ($group -eq "Accounting" -or $group -eq "CSR" -or $group -eq "Warehouse") {
                $accountingResults += $record
            }
            elseif ($group -eq "HR") {
                $HRResults += $record
            }
            elseif ($group -eq "IT") {
                $ITResults += $record
            }
            elseif ($group -eq "Executive") {
                $executiveResults += $record
            }
            
        }
    }
}
$allResults | Export-Csv -Path "I:\DNAFusion Test\Door Reports\Door_Report.csv" -NoTypeInformation
$operationsResults | Export-Csv -Path "I:\DNAFusion Test\Door Reports\SystemOps_Linecrew_SubstationTech_Engineering_Metering_Door_Reports.csv" -NoTypeInformation
$accountingResults | Export-Csv -Path "I:\DNAFusion Test\Door Reports\Accounting_CSR_Warehouse_Door_Report.csv" -NoTypeInformation
$HRResults | Export-Csv -Path "I:\DNAFusion Test\Door Reports\HR_Door_Report.csv" -NoTypeInformation
$ITResults | Export-Csv -Path "I:\DNAFusion Test\Door Reports\IT_Door_Report.csv" -NoTypeInformation
$executiveResults | Export-Csv -Path "I:\DNAFusion Test\Door Reports\Executive_Door_Report.csv" -NoTypeInformation


Write-Host "Door Report: $($allResults.Count) records exported to Door_Report.csv" -ForegroundColor Green
Write-Host "Operations: $($operationsResults.Count) records exported to SystemOps_Linecrew_SubstationTech_Engineering_Metering_Door_Reports.csv" -ForegroundColor Green
Write-Host "Accounting: $($accountingResults.Count) records exported to Accounting_CSR_Warehouse_Door_Report.csv" -ForegroundColor Green
Write-Host "HR: $($HRResults.Count) records exported to HR_Door_Report.csv" -ForegroundColor Green
Write-Host "IT: $($ITResults.Count) records exported to IT_Door_Report.csv" -ForegroundColor Green
Write-Host "Executive: $($executiveResults.Count) records exported to Executive_Door_Report.csv" -ForegroundColor Green