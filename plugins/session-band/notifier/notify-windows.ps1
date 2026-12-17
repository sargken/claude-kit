# Posts one Windows toast notification for session-band (Windows PowerShell 5.1,
# built-ins only: the WinRT Windows.UI.Notifications API, nothing to install).
#
#   powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File notify-windows.ps1
#
# The text comes from environment variables, never from the command line, and is
# put into the toast XML as text nodes and attributes, so nothing in it is parsed:
#   SESSION_BAND_TITLE    the toast's first line (required)
#   SESSION_BAND_MESSAGE  its body (required)
#   SESSION_BAND_GROUP    a tag: a later toast with the same tag replaces this one
#   SESSION_BAND_OPEN     a URL opened when the toast is clicked (protocol activation)
#
# The toast is posted under Windows PowerShell's own AppUserModelID, which Windows
# allows to show toasts with no registration. Exits 0 once posted, 64 on missing
# text, 1 when posting failed.

$ErrorActionPreference = 'Stop'

$title = $env:SESSION_BAND_TITLE
$message = $env:SESSION_BAND_MESSAGE
if ([string]::IsNullOrEmpty($title) -or [string]::IsNullOrEmpty($message)) { exit 64 }

try {
  $null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
  $null = [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]

  $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
  $xml.LoadXml('<toast><visual><binding template="ToastGeneric"><text/><text/></binding></visual></toast>')

  $texts = $xml.GetElementsByTagName('text')
  $null = $texts.Item(0).AppendChild($xml.CreateTextNode($title))
  $null = $texts.Item(1).AppendChild($xml.CreateTextNode($message))

  $open = $env:SESSION_BAND_OPEN
  if (-not [string]::IsNullOrEmpty($open)) {
    $toastElement = $xml.SelectSingleNode('/toast')
    $toastElement.SetAttribute('activationType', 'protocol')
    $toastElement.SetAttribute('launch', $open)
  }

  $toast = New-Object Windows.UI.Notifications.ToastNotification $xml
  $group = $env:SESSION_BAND_GROUP
  if (-not [string]::IsNullOrEmpty($group)) {
    # Windows caps a tag at 64 characters.
    $toast.Tag = if ($group.Length -gt 64) { $group.Substring(0, 64) } else { $group }
    $toast.Group = 'session-band'
  }

  $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
  [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
  exit 0
} catch {
  [Console]::Error.WriteLine($_.Exception.Message)
  exit 1
}
