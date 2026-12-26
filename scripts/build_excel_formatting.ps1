$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$dir=(Resolve-Path excel).Path
$stage=Join-Path $dir ('Format_'+[guid]::NewGuid().ToString('N')+'.xlsx')
$dest=Join-Path $dir 'Sales_Formatted.xlsx'
$excel=New-Object -ComObject Excel.Application
$excel.DisplayAlerts=$false
$excel.ScreenUpdating=$false
function Set-ReviewRule($range,$expression,$fill,$ink){
    $rule=$range.FormatConditions.Add(2,[Type]::Missing,$expression)
    $rule.Interior.Color=$fill
    $rule.Font.Color=$ink
    $rule.Font.Bold=$true
    $rule.SetFirstPriority()
    $rule.StopIfTrue=$true
}
function Set-ProfitStyle($range,$ref){
    Set-ReviewRule $range ('=AND(ISNUMBER('+ $ref +'),'+$ref+'<0)') 13551615 393372
    Set-ReviewRule $range ('=AND(ISNUMBER('+ $ref +'),'+$ref+'=0)') 10284031 24832
    Set-ReviewRule $range ('=AND(ISNUMBER('+ $ref +'),'+$ref+'>0)') 13561798 24832
}
try {
    $book=$excel.Workbooks.Open((Join-Path $dir 'Sales_Interactive.xlsx'),0,$true)
    $dash=$book.Worksheets.Item('Dashboard')
    Set-ProfitStyle $dash.Range('E7:H8') '$E$7'
    Set-ProfitStyle $dash.Range('I7:L8') '$I$7'
    $explorer=$book.Worksheets.Item('KPI Explorer')
    foreach($address in 'B10','B11','B22','B23'){
        Set-ProfitStyle $explorer.Range($address) $address
    }
    foreach($name in 'Monthly','Category','Region','Channel'){
        $sheet=$book.Worksheets.Item($name)
        $last=4+$sheet.ListObjects.Item(1).ListRows.Count
        $bar=$sheet.Range("D5:D$last").FormatConditions.AddDatabar()
        $bar.MinPoint.Modify(0,0)
        $bar.MaxPoint.Modify(2)
        $bar.BarColor.Color=14600832
        $bar.ShowValue=$true
        $scale=$sheet.Range("F5:F$last").FormatConditions.AddColorScale(2)
        $scale.ColorScaleCriteria.Item(1).FormatColor.Color=16774105
        $scale.ColorScaleCriteria.Item(2).FormatColor.Color=13030526
        Set-ProfitStyle $sheet.Range("E5:E$last") 'E5'
        Set-ReviewRule $sheet.Range("F5:F$last") '=AND(ISNUMBER(F5),F5<0)' 13551615 393372
        $sheet.Range('A2').Value2='INR   |   Bars show revenue from zero. Darker teal = higher margin within this sheet. Red = loss, amber = break-even.'
    }
    $tx=$book.Worksheets.Item('Transactions')
    $last=$tx.ListObjects.Item(1).ListRows.Count+1
    Set-ReviewRule $tx.Range("J2:J$last") '=AND(ISNUMBER(J2),J2<0)' 13551615 393372
    Set-ReviewRule $tx.Range("I2:K$last") '=$K2=0' 10284031 24832
    $validation=$book.Worksheets.Item('Validation')
    Set-ReviewRule $validation.Range('E5:E21') '=E5="PASS"' 13561798 24832
    Set-ReviewRule $validation.Range('E5:E21') '=E5="FAIL"' 13551615 393372
    $dash.Activate()
    $book.SaveAs($stage,51)
    $book.Close($false)
    $book=$excel.Workbooks.Open($stage,0,$true)
    $dash=$book.Worksheets.Item('Dashboard')
    $tx=$book.Worksheets.Item('Transactions')
    if($book.SlicerCaches.Count -ne 5 -or $dash.ChartObjects().Count -ne 4){throw 'Dashboard structure'}
    foreach($name in 'Monthly','Category','Region','Channel'){
        $sheet=$book.Worksheets.Item($name)
        if($sheet.Range('D5').FormatConditions.Item(1).Type -ne 4 -or $sheet.Range('F5').FormatConditions.Count -ne 2){throw "Rules missing on $name"}
    }
    $loss=$false
    $unknown=$false
    for($i=2;$i -le $last -and !($loss -and $unknown);$i++){
        $cell=$tx.Cells.Item($i,10)
        if(!$loss -and $cell.Value2 -lt 0 -and $null -ne $cell.Value2){
            if($cell.DisplayFormat.Interior.Color -ne 13551615){throw "Loss style row $i"}
            $loss=$true
        }
        if(!$unknown -and $tx.Cells.Item($i,11).Value2 -eq 0){
            if($cell.DisplayFormat.Interior.Color -ne 10284031){throw "Missing style row $i"}
            $unknown=$true
        }
    }
    if(!$loss -or !$unknown){throw 'No examples found'}
    foreach($year in '2023','2024','2025'){
        $cache=$book.SlicerCaches.Item('DashboardYear')
        $cache.ClearManualFilter()
        foreach($item in $cache.SlicerItems){if($item.Name -ne $year){$item.Selected=$false}}
        $excel.CalculateFull()
        if($dash.Range('E7').DisplayFormat.Interior.Color -ne 13561798 -or $dash.Range('I7').DisplayFormat.Interior.Color -ne 13561798){throw 'KPI style'}
        Write-Output "$year profit $($dash.Range('E7').Value2)"
    }
    $book.Close($false)
    Move-Item -LiteralPath $stage -Destination $dest -Force
    Write-Output $dest
} finally {$excel.Quit()}
