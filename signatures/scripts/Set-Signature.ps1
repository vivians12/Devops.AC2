param(
    [string]$TemplateRoot = "\\SEU-SERVIDOR\NETLOGON\signatures\templates",
    [string]$SignatureName = "Bonini"
)

$ErrorActionPreference = 'Stop'

function Get-TemplateByMonth {
    param([int]$Month)
    switch ($Month) {
        4 { 'campanha-autismo.htm' }
        6 { 'campanha-doacao-sangue.htm' }
        10 { 'campanha-outubro-rosa.htm' }
        11 { 'campanha-novembro-azul.htm' }
        default { 'padrao.htm' }
    }
}

function Get-AdUserData {
    try {
        Import-Module ActiveDirectory -ErrorAction Stop
        $u = Get-ADUser -Identity $env:USERNAME -Properties DisplayName,Title,telephoneNumber
        return [pscustomobject]@{
            Nome = if ($u.DisplayName) { $u.DisplayName } else { $env:USERNAME }
            Cargo = if ($u.Title) { $u.Title } else { ' ' }
            Telefone = if ($u.telephoneNumber) { $u.telephoneNumber } else { ' ' }
        }
    }
    catch {
        return [pscustomobject]@{
            Nome = $env:USERNAME
            Cargo = ' '
            Telefone = ' '
        }
    }
}

$month = (Get-Date).Month
$templateFile = Get-TemplateByMonth -Month $month
$templatePath = Join-Path $TemplateRoot $templateFile

if (-not (Test-Path $templatePath)) {
    throw "Template não encontrado: $templatePath"
}

$userData = Get-AdUserData
$html = Get-Content -LiteralPath $templatePath -Raw -Encoding UTF8
$html = $html.Replace('{{NOME}}', $userData.Nome)
$html = $html.Replace('{{CARGO}}', $userData.Cargo)
$html = $html.Replace('{{TELEFONE}}', $userData.Telefone)

$sigDir = Join-Path $env:APPDATA 'Microsoft\Signatures'
if (-not (Test-Path $sigDir)) { New-Item -Path $sigDir -ItemType Directory -Force | Out-Null }

$signatureFile = Join-Path $sigDir ("$SignatureName.htm")
Set-Content -Path $signatureFile -Value $html -Encoding UTF8

$officeVersions = @('16.0')
foreach ($ver in $officeVersions) {
    $mailSettingsPath = "HKCU:\Software\Microsoft\Office\$ver\Common\MailSettings"
    if (-not (Test-Path $mailSettingsPath)) { New-Item -Path $mailSettingsPath -Force | Out-Null }
    New-ItemProperty -Path $mailSettingsPath -Name NewSignature -Value $SignatureName -PropertyType String -Force | Out-Null
    New-ItemProperty -Path $mailSettingsPath -Name ReplySignature -Value $SignatureName -PropertyType String -Force | Out-Null
}
