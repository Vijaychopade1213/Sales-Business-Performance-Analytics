$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$dir=(Resolve-Path excel).Path
$dest=Join-Path $dir 'Sales_Interactive.xlsx'
$stage=Join-Path $dir ('Build_'+[guid]::NewGuid().ToString('N')+'.xlsx')
$excel=New-Object -ComObject Excel.Application
$excel.DisplayAlerts=$false
$excel.ScreenUpdating=$false
try {
 $b=$excel.Workbooks.Open((Join-Path $dir 'Sales_Pivot_Review.xlsx'),0,$true)
 $s=$b.Worksheets.Add($b.Worksheets.Item(1))
 $s.Name='Dashboard'
 $excel.ActiveWindow.DisplayGridlines=$false
 $excel.ActiveWindow.Zoom=70
 $canvas=$s.Range('A1:Y35')
 $canvas.ColumnWidth=10
 $canvas.RowHeight=18
 $canvas.Interior.Color=16118258
 $canvas.Font.Name='Calibri'
 function Set-SalesBlock($addr,$value,$bg,$fg,$size){
    $r=$s.Range($addr)
    $r.Merge()
    $r.Interior.Color=$bg
    $r.Font.Color=$fg
    $r.Font.Bold=$true
    $r.Font.Size=$size
    $r.HorizontalAlignment=-4108
    $r.VerticalAlignment=-4108
    if($value.StartsWith('=')){$r.Cells.Item(1,1).Formula=$value}else{$r.Cells.Item(1,1).Value2=$value}
 }
 $navy=4805394
 $teal=7367680
 $white=16777215
 Set-SalesBlock 'A1:M3' 'RETAIL SALES    /    Performance dashboard' $navy $white 20
 Set-SalesBlock 'A4:M4' 'INR   |   Use the slicers to filter sales. Clear each filter to reset.' $teal $white 11
 $keys=@('Period','Category','Region','Channel','Segment')
 $pivots=@()
 foreach($key in $keys){$pivots+=$b.Worksheets.Item("Pivot $key").PivotTables(1)}
 $cache=$b.SlicerCaches.Add($pivots[0],'Year','DashboardYear')
 foreach($i in 1..4){$cache.PivotTables.AddPivotTable($pivots[$i])}
 $sl=$cache.Slicers.Add($s,[Type]::Missing,'SalesYear','YEAR',$s.Range('N1').Top,$s.Range('N1').Left,$s.Range('N1:T4').Width,72)
 $sl.NumberOfColumns=3
 $sl.Style='SlicerStyleLight2'
 $sl.Height=72
 $fields=@('Region','Category','Channel','Segment')
 $slots=@('U1:Y10','U11:Y20','U21:Y27','U28:Y35')
 foreach($k in 0..3){
   $key=$fields[$k]
   $fc=$b.SlicerCaches.Add($pivots[0],$key,"Dashboard$key")
   foreach($j in 1..4){$fc.PivotTables.AddPivotTable($pivots[$j])}
   $box=$s.Range($slots[$k])
   $filter=$fc.Slicers.Add($s,[Type]::Missing,"Sales$key",$key.ToUpper(),($box.Top+3),($box.Left+6),($box.Width-10),($box.Height-6))
   $filter.Style='SlicerStyleLight2'
   $filter.RowHeight=19
   $filter.Height=$box.Height-6
 }
 $labels=@('NET REVENUE','GROSS PROFIT','GROSS MARGIN','ORDERS','AVERAGE ORDER VALUE')
 $ranges=@('A','E','I','M','Q')
 $ends=@('D','H','L','P','T')
 $link="'Pivot Period'!`$A`$5"
 $formulas=@(
  ('=GETPIVOTDATA("Revenue (INR)",'+$link+')'),
  ('=GETPIVOTDATA("Profit (INR)",'+$link+')'),
  '=IFERROR(E7/A7,0)',
  ('=GETPIVOTDATA("Orders",'+$link+')'),
  ('=IFERROR(A7/GETPIVOTDATA("Known orders",'+$link+'),0)')
 )
 foreach($i in 0..4){
   $a=$ranges[$i];$z=$ends[$i]
   Set-SalesBlock ($a+'6:'+$z+'6') $labels[$i] $teal $white 10
   Set-SalesBlock ($a+'7:'+$z+'8') $formulas[$i] $white $navy 16
   $s.Range($a+'7').NumberFormat=@('#,##0.00','#,##0.00','0.00%','#,##0','#,##0.00')[$i]
 }
 $helper=$b.Worksheets.Add($s)
 $helper.Name='Chart Data'
 $areas=@('A10:J21','K10:T21','A22:J33','K22:T33')
 $titles=@('Monthly revenue  |  INR million','Revenue by category  |  INR million','Gross profit by region  |  INR million','Revenue by segment  |  INR million')
 foreach($i in 0..3){
   $idx=@(0,1,2,4)[$i]
   $key=$keys[$idx]
   $col=@('A','D','G','J')[$i];$num=@('B','E','H','K')[$i]
   $last=@(37,6,6,4)[$i]
   $metric=@('E','E','F','E')[$i]
   $helper.Range($col+'1').Value2=$key
   $helper.Range($num+'1').Value2='INR million'
   foreach($j in 2..$last){
      $row=$j+4
      $helper.Range($col+$j).Formula=("=IF(OR('Pivot {0}'!A{1}=`"Grand Total`",'Pivot {0}'!A{1}=`"`"),`"`",'Pivot {0}'!A{1})" -f $key,$row)
      $helper.Range($num+$j).Formula=("=IF({0}{1}=`"`",NA(),'Pivot {2}'!{3}{4}/1000000)" -f $col,$j,$key,$metric,$row)
   }
   $area=$s.Range($areas[$i])
   $obj=$s.ChartObjects().Add($area.Left+4,$area.Top+4,$area.Width-8,$area.Height-8)
   $ch=$obj.Chart
   $ch.ChartType=@(4,57,57,51)[$i]
   $series=$ch.SeriesCollection().NewSeries()
   $series.Name=$titles[$i]
   foreach($letter in $col,$num){
      $formula="=OFFSET('Chart Data'!"+'$'+$letter+'$2,0,0,MAX(1,COUNT('+ "'Chart Data'!" + '$'+$num+'$2:$'+$num+'$'+$last+')),1)'
      $b.Names.Add("Series$letter",$formula) | Out-Null
   }
   $series.Formula="=SERIES(,'"+$b.Name+"'!Series"+$col+",'"+$b.Name+"'!Series"+$num+",1)"
   $ch.HasTitle=$true
   $ch.ChartTitle.Text=$titles[$i]
   $ch.ChartTitle.Font.Size=12
   $ch.ChartTitle.Font.Color=$navy
   $ch.HasLegend=$false
   $ch.PlotVisibleOnly=$false
   if($i -eq 0){$series.Format.Line.ForeColor.RGB=$teal;$series.Format.Line.Weight=2.5}
   else{$series.Format.Fill.ForeColor.RGB=@($teal,$navy,$teal,$navy)[$i]}
 }
 Set-SalesBlock 'A35:T35' 'Orders include missing discounts. Revenue, profit and average order value use financially complete orders only.' $navy $white 11
 $s.Activate()
 $helper.Visible=0
 $s.PageSetup.PrintArea='A1:Y35'
 $s.PageSetup.Orientation=2
 $s.PageSetup.Zoom=$false
 $s.PageSetup.FitToPagesWide=1
 $s.PageSetup.FitToPagesTall=1
 $excel.CalculateFull()
 $b.SaveAs($stage,51)
 $b.Close($false)
 $b=$excel.Workbooks.Open($stage,0,$true)
 $s=$b.Worksheets.Item('Dashboard')
 $cache=$b.SlicerCaches.Item('DashboardYear')
 if($cache.PivotTables.Count -ne 5 -or $s.ChartObjects().Count -ne 4){throw 'Missing dashboard objects'}
 foreach($yr in '2023','2024','2025','All'){
    $cache.ClearManualFilter()
    if($yr -ne 'All'){foreach($item in $cache.SlicerItems){if($item.Name -ne $yr){$item.Selected=$false}}}
    $excel.CalculateFull()
    $n=$s.ChartObjects(1).Chart.SeriesCollection(1).Points().Count
    $rev=$s.Range('A7').Value2
    "$yr $rev $n"
    if($n -ne $(if($yr -eq 'All'){36}else{12})){throw 'Period count'}
    foreach($i in 1..4){
       $sum=($s.ChartObjects($i).Chart.SeriesCollection(1).Values | Measure-Object -Sum).Sum
       $base=if($i -eq 3){$s.Range('E7').Value2}else{$rev}
       if([math]::Abs($sum*1000000-$base) -gt .005){throw "Chart $i mismatch"}
    }
 }
 $b.Close($false)
 Move-Item -LiteralPath $stage -Destination $dest -Force
} finally {$excel.Quit()}

