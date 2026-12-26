$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$excel=New-Object -ComObject Excel.Application
try {
$b=$excel.Workbooks.Open((Resolve-Path excel/Sales_Formatted.xlsx).Path,0,$true)
$s=$b.Worksheets.Item('Dashboard')
$tests=foreach($pair in @('Region|South','Category|Electronics','Channel|Online','Segment|Consumer','Year|2025')){
 $parts=$pair.Split('|')
 $fc=$b.SlicerCaches.Item('Dashboard'+$parts[0])
 if($fc.PivotTables.Count -ne 5){throw 'Connection failure'}
 foreach($it in $fc.SlicerItems){if($it.Name -ne $parts[1]){$it.Selected=$false}}
 $excel.CalculateFull()
 $rev=$s.Range('A7').Value2
 $profit=$s.Range('E7').Value2
 foreach($i in 1..4){
   $sum=($s.ChartObjects($i).Chart.SeriesCollection(1).Values | Measure-Object -Sum).Sum
   $base=if($i -eq 3){$profit}else{$rev}
   if([math]::Abs($sum*1000000-$base) -gt .005){throw "Chart $i mismatch for $pair"}
 }
 foreach($key in 'Period','Category','Region','Channel','Segment'){
   $t=$b.Worksheets.Item("Pivot $key").PivotTables(1).TableRange1
   if([math]::Abs($t.Cells.Item($t.Rows.Count,5).Value2-$rev) -gt .005){throw "Pivot $key mismatch"}
 }
 [pscustomobject]@{Added=$pair;Orders=$s.Range('M7').Value2;Revenue=$rev;Profit=$profit;Margin=$s.Range('I7').Value2;AOV=$s.Range('Q7').Value2}
}
$tests | Export-Csv excel/formatted_checks.csv -NoTypeInformation -Encoding UTF8
$tests | Format-Table
$b.Close($false)
}finally{$excel.Quit()}

