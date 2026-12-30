# 창이 가려진 에뮬레이터를 Windows가 절전 속도로 돌리지 않게 한다. 시간을 재기 전에 한 번 실행한다 (에뮬레이터를 새로 띄우면 다시).
# 사용: powershell -ExecutionPolicy Bypass -File unthrottle.ps1
Add-Type @'
using System; using System.Runtime.InteropServices;
public class Power { [StructLayout(LayoutKind.Sequential)] public struct State { public uint Version, ControlMask, StateMask; }
 [DllImport("kernel32.dll", SetLastError=true)] public static extern bool SetProcessInformation(IntPtr process, int kind, ref State state, int size); }
'@
$ProcessPowerThrottling = 4
foreach ($p in Get-Process qemu-system-x86_64 -ErrorAction Stop) {
    $state = New-Object Power+State -Property @{ Version = 1; ControlMask = 1; StateMask = 0 }
    if (-not [Power]::SetProcessInformation($p.Handle, $ProcessPowerThrottling, [ref]$state, 12)) { throw "실패: $($p.Id)" }
    $p.PriorityClass = 'High'
    "PID $($p.Id): 절전 끔, 우선순위 $($p.PriorityClass)"
}
