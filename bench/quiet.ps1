# Load of the whole processor in percent, mean of 5 seconds, and who uses most.
$n = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
$s = 1..5 | ForEach-Object { (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime; Start-Sleep 1 }
"load $([math]::Round(($s | Measure-Object -Average).Average)) % of $n threads"
Get-CimInstance Win32_PerfFormattedData_PerfProc_Process | Where-Object { $_.Name -notin '_Total','Idle' } | Sort-Object PercentProcessorTime -Descending | Select-Object -First 5 | ForEach-Object { "  $($_.Name) $([math]::Round($_.PercentProcessorTime / $n, 1)) %" }
