Add-Type -AssemblyName System.Windows.Forms

$DateDirFormat = "%Y/%Y-%m-%d"

#dummy form for bringing folder dialogs to foreground
$ownerForm = New-Object System.Windows.Forms.Form -Property @{TopMost = $true}

#asking for source folder
$CameraFolder = New-Object System.Windows.Forms.FolderBrowserDialog -Property @{
    RootFolder = [System.Environment+SpecialFolder]'MyComputer'
    Description = 'Select directory with photos'
}
[void]$CameraFolder.ShowDialog($ownerForm)
if ([string]::IsNullOrEmpty($CameraFolder.SelectedPath)) {
    exit
}

#asking for destenation folder
$StorageFolder = New-Object System.Windows.Forms.FolderBrowserDialog -Property @{
    RootFolder = [System.Environment+SpecialFolder]'MyComputer'
    Description = 'Select directory for storing photos'
}
[void]$StorageFolder.ShowDialog($ownerForm)
if ([string]::IsNullOrEmpty($StorageFolder.SelectedPath)) {
    exit
}

#asking for file type
$CameraBrand = Read-Host "Input camera brand:`n`t1 for Canon`n`t2 for Nikon`n`t3 for Samsung`n`t4 for Fujifilm`n`t5 for DNG + jpg`n`t"
switch ($CameraBrand) {
    1 {
        $Fileformat = "*.cr2", "*.jpg"
        break
    }
    2 {
        $Fileformat = "*.nef", "*.jpg"
        break
    }
    3 {
        $Fileformat = "*.srw", "*.jpg"
        break
    }
    4 {
        $Fileformat = "*.raf", "*.jpg"
        break
    }
    5 {
        $Fileformat = "*.dng", "*.jpg"
        break
    }
    default {
        Write-Host "Please enter valid variant"
    }
}

#running scrip for copying and creating folder structure
Get-ChildItem -Path "$($CameraFolder.SelectedPath)" -Recurse -File -Include $Fileformat | ForEach-Object {
    exiftool -o . -d "$($StorageFolder.SelectedPath)\$DateDirFormat" "-directory<datetimeoriginal" $_.FullName
    if ($LASTEXITCODE -ne 0) { Write-Warning "exiftool failed: $($_.FullName)" }
}

Read-Host "Сopying completed"