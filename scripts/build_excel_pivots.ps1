$ErrorActionPreference='Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$python=if ($env:SALES_REPORT_PYTHON) { $env:SALES_REPORT_PYTHON } else { (Resolve-Path 'venv/Scripts/python.exe').Path }
$dir=(Resolve-Path excel).Path
$dest=Join-Path $dir 'Sales_Pivot_Review.xlsx'
$stage=Join-Path $dir ('PivotReview_'+[guid]::NewGuid().ToString('N')+'.xlsx')
$inputFile=Join-Path $dir 'pivot_input.xlsx'
if (!(Test-Path $inputFile) -or (Get-Item $inputFile).LastWriteTime -lt (Get-Item data/processed/retail_sales_transformed.csv).LastWriteTime) {
    & $python -B scripts/pivot_data.py source $inputFile
    if ($LASTEXITCODE) {throw 'Source preparation failed'}
}
$excel=New-Object -ComObject Excel.Application
$excel.DisplayAlerts=$false
$excel.ScreenUpdating=$false
try {
    $book=$excel.Workbooks.Open((Join-Path $dir 'Sales_Formula_Review.xlsx'),0,$true)
    $book.SaveAs($stage,51)
    $src=$excel.Workbooks.Open($inputFile,0,$true)
    $src.Worksheets.Item(1).Copy([Type]::Missing,$book.Worksheets.Item($book.Worksheets.Count))
    $src.Close($false)
    $data=$book.Worksheets.Item('Transactions')
    $rows=$data.UsedRange.Rows.Count
    $table=$data.ListObjects.Add(1,$data.Range("A1:K$rows"),[Type]::Missing,1)
    $table.Name='SalesTransactions'
    $table.TableStyle='TableStyleMedium2'
    $data.Range('A:K').ColumnWidth=19
    $cache=$book.PivotCaches().Create(1,'SalesTransactions',6)
    foreach($key in 'Period','Category','Region','Channel','Segment'){
        $sheet=$book.Worksheets.Add($data)
        $sheet.Name="Pivot $key"
        $sheet.Range('A1:F1').Merge()
        $sheet.Range('A1').Value2="Sales by $key  |  INR"
        $sheet.Range('A1:F1').Interior.Color=4805394
        $sheet.Range('A1:F1').Font.Color=16777215
        $sheet.Range('A1:F1').Font.Size=16
        $sheet.Range('A1:F1').RowHeight=32
        $sheet.Range('A2:F2').Merge()
        $sheet.Range('A2').Value2='Orders include missing discounts. Revenue and profit use known orders only.'
        $sheet.Range('A2:F2').Interior.Color=15922148
        $sheet.Range('A2:F2').RowHeight=22
        $pt=$cache.CreatePivotTable($sheet.Range('A5'),"SalesBy$key")
        $pt.ManualUpdate=$true
        $pt.PivotFields($key).Orientation=1
        $pt.PivotFields('Year').Orientation=3
        foreach($item in @('Order ID|Orders|-4112','Known|Known orders|-4157','Units|Quantity|-4157','Net Revenue|Revenue (INR)|-4157','Gross Profit|Profit (INR)|-4157')){
            $parts=$item.Split('|')
            $field=$pt.AddDataField($pt.PivotFields($parts[0]),$parts[1],[int]$parts[2])
            $field.NumberFormat=if ($parts[1].Contains('INR')){'#,##0.00;[Red](#,##0.00)'}else{'#,##0'}
        }
        $pt.ManualUpdate=$false
        $pt.RowAxisLayout(1)
        $pt.TableStyle2='PivotStyleMedium9'
        $pt.HasAutoFormat=$false
        if (!$pt.RefreshTable()){throw "Refresh failed $key"}
        $sheet.Range('A:D').ColumnWidth=19
        $sheet.Range('E:F').ColumnWidth=24
        $excel.ActiveWindow.DisplayGridlines=$false
        Write-Output "$key refreshed"
    }
    $book.Worksheets.Item('Pivot Period').Activate()
    $book.Save()
    $book.Close($false)
} finally {
    $excel.Quit()
}
& $python -B scripts/pivot_data.py verify $stage
if ($LASTEXITCODE) {throw 'Pivot readback failed'}
Move-Item -LiteralPath $stage -Destination $dest -Force
Write-Output $dest
