# Apre la schermata a tutto schermo sul secondo monitor, senza coprire quello della cassa.
# Se è già aperta la rimette al suo posto. Non cambia nessuna impostazione di Windows.
#   -Prova   usa l'unico monitor collegato, per provare su un PC che ne ha uno solo
param([switch]$Prova, [string]$Profilo = "$env:LOCALAPPDATA\Lavagna")
$ErrorActionPreference = 'Stop'
$Titolo = 'Monitor di sala (pubblico)'   # lo stesso titolo è scritto in lavagna.src.html

Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System; using System.Text; using System.Runtime.InteropServices;
public static class Finestre {
  public struct RECT { public int L, T, R, B; }
  delegate bool Visita(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] static extern bool EnumWindows(Visita f, IntPtr p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr dopo, int x, int y, int w, int a, uint f);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static IntPtr Trova(string titolo) {
    IntPtr trovata = IntPtr.Zero;
    EnumWindows(delegate(IntPtr h, IntPtr p) {
      if (!IsWindowVisible(h)) return true;
      StringBuilder s = new StringBuilder(256); GetWindowText(h, s, 256);
      if (!s.ToString().StartsWith(titolo)) return true;
      trovata = h; return false;
    }, IntPtr.Zero);
    return trovata;
  }
  // Entra o esce dallo schermo intero. 34030 è il comando interno di Edge (IDC_FULLSCREEN): a differenza
  // del tasto F11 funziona anche quando la finestra attiva è un'altra, per esempio la cassa.
  public static void Intero(IntPtr h) { PostMessage(h, 0x111, (IntPtr)34030, IntPtr.Zero); }
}
"@
# Coordinate vere anche se i due monitor hanno ingrandimenti diversi
[void][Finestre]::SetThreadDpiAwarenessContext([IntPtr](-4))

function Avvisa($testo) {
  [void][System.Windows.Forms.MessageBox]::Show($testo, 'Monitor di sala', 'OK', 'Warning', 'Button1', 'DefaultDesktopOnly')
}
# Edge accorcia di un pixel lo schermo intero quando si lavora su un'altra finestra: si accetta
function Riempie($h, $b) {
  $r = New-Object Finestre+RECT
  [void][Finestre]::GetWindowRect($h, [ref]$r)
  $r.L -eq $b.X -and $r.T -eq $b.Y -and [Math]::Abs($r.R - $r.L - $b.Width) -le 2 -and [Math]::Abs($r.B - $r.T - $b.Height) -le 2
}
function Attendi($secondi, $condizione) {
  $fine = (Get-Date).AddSeconds($secondi)
  while ((Get-Date) -lt $fine) { if (& $condizione) { return $true }; Start-Sleep -Milliseconds 150 }
  $false
}

# Con un doppio clic di troppo il secondo avvio si ferma qui
$unico = New-Object System.Threading.Mutex($false, 'Local\avvia-monitor')
if (-not $unico.WaitOne(0)) { exit 0 }

$h = [Finestre]::Trova($Titolo)
$schermi = [System.Windows.Forms.Screen]::AllScreens
$secondo = $schermi | Where-Object { -not $_.Primary } | Select-Object -First 1
if (-not $secondo -and $Prova) { $secondo = $schermi[0] }
if (-not $secondo) {
  # Senza secondo monitor Windows la porta su quello della cassa: si riduce a icona per non coprirla
  if ($h -ne [IntPtr]::Zero) { [void][Finestre]::ShowWindow($h, 6) }
  Avvisa "Non trovo il secondo monitor.`n`nControlla che sia acceso e collegato. Poi premi Windows+P, scegli «Estendi» e riprova."
  exit 1
}
$b = $secondo.Bounds

if ($h -eq [IntPtr]::Zero) {
  $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe" | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $edge) { Avvisa 'Microsoft Edge non trovato.'; exit 1 }
  $pagina = ([Uri](Join-Path $PSScriptRoot 'lavagna.html')).AbsoluteUri
  # Posizione e misura valgono per tutte le finestre di questo profilo: sono quelle di scrivi.cmd, sul
  # monitor della cassa. Metterci il secondo monitor farebbe aprire lì anche la finestra per scrivere.
  Start-Process $edge "--app=`"$pagina#schermo`" --window-position=40,20 --window-size=1000,680 --no-first-run --hide-crash-restore-bubble --user-data-dir=`"$Profilo`""
  [void](Attendi 25 { [Finestre]::Trova($Titolo) -ne [IntPtr]::Zero })
  $h = [Finestre]::Trova($Titolo)
  if ($h -eq [IntPtr]::Zero) { Avvisa 'La schermata non si è aperta. Riprova tra qualche secondo.'; exit 1 }
  Start-Sleep -Milliseconds 700
}

for ($i = 0; $i -lt 3 -and -not (Riempie $h $b); $i++) {
  [void][Finestre]::ShowWindow($h, 9)
  Start-Sleep -Milliseconds 400
  if ($schermi | Where-Object { Riempie $h $_.Bounds }) { [Finestre]::Intero($h); Start-Sleep -Milliseconds 900 }
  [void][Finestre]::SetWindowPos($h, [IntPtr]::Zero, $b.X + 40, $b.Y + 40, [int]($b.Width * .7), [int]($b.Height * .7), 0x14)
  Start-Sleep -Milliseconds 400
  [Finestre]::Intero($h)
  [void](Attendi 3 { Riempie $h $b })
}
if (-not (Riempie $h $b)) {
  Avvisa "La schermata è aperta ma non riempie il secondo monitor.`n`nFacci clic sopra, premi Windows+Maiusc+freccia per spostarla e poi F11."
  exit 1
}
