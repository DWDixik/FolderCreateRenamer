#Requires -Version 5.1
<#
.SYNOPSIS
    Переименовывает все папки в указанной директории по шаблону <YYYYMMDD>_<имя папки>.

.DESCRIPTION
    Скрипт принимает путь к папке и переименовывает каждую вложенную папку,
    добавляя перед именем дату создания в формате YYYYMMDD.
    Папки, уже соответствующие шаблону, пропускаются.

.PARAMETER Path
    Путь к папке, содержимое которой нужно переименовать.

.EXAMPLE
    .\Rename-FoldersByCreationDate.ps1 -Path "C:\Мои документы"

.EXAMPLE
    .\Rename-FoldersByCreationDate.ps1 "D:\Projects"
#>

[CmdletBinding(SupportsShouldProcess)]
param (
    [Parameter(Mandatory, Position = 0)]
    [ValidateScript({ Test-Path $_ -PathType Container })]
    [string]$Path
)

$Path = (Resolve-Path $Path).Path
$folders = Get-ChildItem -LiteralPath $Path -Directory

if ($folders.Count -eq 0) {
    Write-Host "В папке '$Path' нет вложенных папок." -ForegroundColor Yellow
    exit 0
}

$renamed = 0
$skipped = 0
$errors  = 0

foreach ($folder in $folders) {
    $creationDate = $folder.CreationTime.ToString('yyyyMMdd')
    $prefix = "${creationDate}_"

    if ($folder.Name -match '^\d{8}_') {
        Write-Verbose "Пропуск (уже переименована): $($folder.Name)"
        $skipped++
        continue
    }

    $newName = "${prefix}$($folder.Name)"
    $newPath = Join-Path $Path $newName

    if (Test-Path -LiteralPath $newPath) {
        Write-Warning "Папка '$newName' уже существует — пропуск '$($folder.Name)'."
        $skipped++
        continue
    }

    try {
        if ($PSCmdlet.ShouldProcess($folder.FullName, "Переименовать в '$newName'")) {
            Rename-Item -LiteralPath $folder.FullName -NewName $newName -ErrorAction Stop
            Write-Host "Переименовано: '$($folder.Name)' -> '$newName'" -ForegroundColor Green
            $renamed++
        }
    }
    catch {
        Write-Error "Ошибка при переименовании '$($folder.Name)': $_"
        $errors++
    }
}

Write-Host "`nИтого: переименовано — $renamed, пропущено — $skipped, ошибок — $errors." -ForegroundColor Cyan
