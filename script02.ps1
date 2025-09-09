Get-ChildItem .\main.tf -Recurse | ForEach-Object {
    $content = Get-Content $_.FullName
    $content | ForEach-Object {
        if ($_ -match 'resource "aws_instance"') {
            Write-Host $_
        }
    }
}