$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$e=New-Object -ComObject Excel.Application
$e.Visible=$true
$b=$e.Workbooks.Open((Resolve-Path excel/Sales_Automated.xlsx).Path,0,$true)
$s=$b.Worksheets.Item('Dashboard')
$e.ScreenUpdating=$true
$e.Visible=$true
$e.WindowState=-4137
$s.Activate()
$e.ActiveWindow.Zoom=65
$e.ActiveWindow.ScrollRow=1
$cache=$b.SlicerCaches.Item('DashboardYear')
$years=@{'2023'=494383469.49;'2024'=568154730.86;'2025'=639766551.36;'All'=1702304751.71}
try{
foreach($yr in '2023','2024','2025','All'){
 $cache.ClearManualFilter()
 if($yr -ne 'All'){foreach($it in $cache.SlicerItems){if($it.Name -ne $yr){$it.Selected=$false}}}
 $e.CalculateFull()
 $e.StatusBar="Step 99.8  |  Year: $yr  |  Checking revenue, profit, orders and charts"
 Start-Sleep -Seconds 8
 $r=$s.Range('A7').Value2
 if([math]::Abs($r-$years[$yr]) -gt .005){throw "Revenue $yr"}
 foreach($idx in 1..4){
 $series=$s.ChartObjects($idx).Chart.SeriesCollection(1)
 $sum=($series.Values|Measure-Object -Sum).Sum
 $expected=if($idx -eq 3){$s.Range('E7').Value2}else{$r}
 if([math]::Abs($sum*1000000-$expected) -gt .005){throw "Chart $idx"}
 }
 "$yr $r $($s.Range('E7').Value2) $($s.Range('M7').Value2)"
}
foreach($tab in 'Pivot Category','Validation'){
 $b.Worksheets.Item($tab).Activate()
 $e.StatusBar="Step 99.8  |  $tab"
 Start-Sleep -Seconds 6
}
"Sheets $($b.Worksheets.Count) slicers $($b.SlicerCaches.Count) charts $($s.ChartObjects().Count)"
foreach($fc in $b.SlicerCaches){if($fc.PivotTables.Count -ne 5){throw 'Pivot link'}}
}finally{$cache.ClearManualFilter();$s.Activate();$e.StatusBar=$false}
