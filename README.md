# Dell WD19DC Temperature Monitor

**English** | [Deutsch 🇩🇪](README_DE.md)

Monitor a dock-associated temperature channel of the Dell Performance Dock WD19DC under Windows using the Dell BIOS SMM interface exposed through WMI. No additional hardware driver or Dell Command | Monitor installation was needed on the tested system.

This independent project was developed by **BeyondTheManual** in collaboration with ChatGPT (OpenAI). It documents a practical investigation of persistent dock fan noise and an experimentally identified temperature channel.

## Quick start

1. Download the repository using **Code → Download ZIP** and extract it to a local folder.
2. Make sure PowerShell 7 (`pwsh.exe`) is installed and available on your PATH.
3. Review the [monitor script](WD19DC-Temperatur.cmd) before running it, and save any open work.
4. Double-click `WD19DC-Temperatur.cmd` and confirm the Windows administrator prompt.
5. Press **Ctrl+C** or close the PowerShell window to stop monitoring.

The initial version has German console messages and displays a reading approximately every 10 seconds:

```text
13:38:33 | WD19DC | 51 °C
13:38:43 | WD19DC | 50 °C
13:38:53 | WD19DC | 50 °C
```

`Kein Messwert` means no available reading (raw value zero); `Ungueltiger Messwert` means an invalid reading according to the script's filter. Neither should be interpreted as a measured temperature of 0 °C.

The [optional icon](WD19DC-Temperatur.ico) can be assigned to a Windows desktop shortcut pointing to the CMD file. Keep both files in a permanent location.

The launcher uses Windows PowerShell to start an elevated PowerShell 7 process. Its embedded, human-readable script is encoded as Base64 solely for passing it to that process. The script does not install software, write measurement logs or intentionally modify BIOS, firmware or fan settings.

## Tested configuration

| Component | Tested configuration |
| --- | --- |
| Notebook | Dell Precision 7750 |
| Notebook BIOS | 1.43.0 |
| Operating system | Windows 10, 64-bit |
| PowerShell | 7.7.1 |
| Dock | Dell Performance Dock WD19DC (dual USB-C) |
| Dock EC firmware | 01.01.00.16 |
| Dock MST firmware | 05.07.08 |
| Dock Gen1 / Gen2 hub firmware | 01.25 / 01.66 |
| BIOS graphics mode during temperature tests | SwitchableGraphics enabled; GraphicSpecMode enabled |
| Test dates | 15–16 December 2026 |

Only this configuration has been tested. Compatibility with other computers, BIOS revisions or dock models has not been established. Changing the graphics mode is not a documented prerequisite for the monitor; its necessity was not tested.

## Technical finding

The existing Dell ACPI/WMI diagnostics interface was accessible through:

| Parameter | Value |
| --- | --- |
| WMI namespace | `root\dcim\sysman\diagnostics` |
| Class | `LegacyDiags` |
| Method | `Execute` |
| SMM command (EAX) | `0x10A3` (read temperature) |
| Sensor index (EBX) | `6` |
| ECX / EDX input | `0` |

Each input register is supplied as a four-byte little-endian array. The documented interface returns the temperature in the low byte of EAX. On the tested system the valid readings had zero upper bytes, as expected by the supplied script.

The SMM command itself was already documented by the Linux kernel community. The specific finding of this project is the empirical association of sensor index 6 with the WD19DC on the tested Windows/Dell configuration.

### Disconnect/reconnect test

| Condition | Raw EAX value | Interpreted reading |
| --- | --- | --- |
| Dock connected | `0x00000035` | 53 °C |
| Dock disconnected | `0x00000000` | No reading |
| Dock reconnected | `0x00000035` | 53 °C |

This supports the identification of channel 6 as dock-associated. The exact physical sensor location, measurement calibration and internal data path have not been independently verified. Sensor type queries were unsuccessful on the tested BIOS. The tool does not measure fan RPM or control the fan.

## Thermal troubleshooting: preliminary case study

The original symptom was a dock fan running continuously at apparently maximum speed. A cold start with only the power supply connected left the fan quiet after its initial brief spin. Once the notebook was connected, the fan became loud after 141 seconds and remained loud even after the notebook was disconnected.

At fan onset the reported temperature was 48 °C, below the previously observed maximum of 52 °C. Many temperature requests returned zero despite the dock remaining connected.

The dock was subsequently disassembled. The original thermal pad was found to be very hard, with component impressions. It was mechanically reworked with ordinary silicone grease and the dock was reassembled. The following comparison was recorded:

| Observation | Before reassembly | After reassembly |
| --- | --- | --- |
| Connected samples | 39 | 67 |
| Valid samples | 13 | 67 |
| Missing samples | 26 | 0 |
| Maximum reported temperature | 52 °C | 52 °C |
| Fan behaviour | Persistent loud operation after onset | Quiet or inaudible during the observed period |

These are observations from two different measurement runs, not a controlled thermal experiment. The reassembly, power interruption and pad treatment were not isolated from one another. The cause of the improvement is therefore unknown. No direct RPM measurement was available, and other internal hot spots or sensors were not measured.

Ordinary silicone grease is **not recommended as a replacement for a correctly specified thermal gap pad**. A replacement pad was ordered but had not yet been installed at the time of this report. The original pad thickness, long-term repair outcome and any connection to previous Windows crashes remain unverified.

## Safety and limitations

This is an experimental, independent diagnostic utility, not an official Dell tool. The SMM temperature command is intended for reading only; firmware-level diagnostic calls can nevertheless have side effects. The Linux kernel documentation reports possible brief system stalls and audio glitches on some Dell machines. Save your work, do not run multiple instances, and stop the monitor if unexpected behaviour occurs. The 10-second polling interval was used on the tested system, not validated as universally safe.

Do not use the reported temperature as proof that all dock components are adequately cooled. This utility does not replace thermal protection or professional hardware diagnosis. Do not disable or override automatic fan control.

## References

- [Linux kernel documentation: dell-smm-hwmon](https://www.kernel.org/doc/html/latest/hwmon/dell-smm-hwmon.html) — WMI interface, SMM command semantics and firmware limitations.
- [Dell WD19DC manuals and documents](https://www.dell.com/support/product-details/de-de/product/dell-wd19dc-dock/resources/manuals) — official dock documentation.
- [Dell support: Error Your Dock Fan Has Failed](https://www.dell.com/support/kbdoc/en-us/000130177/aew-wd19-sc-dc-tb-error-your-dock-fan-has-failed) — vendor troubleshooting guidance.

## Contributing

Independent reproduction is welcome. When reporting results, please include notebook model, BIOS version, dock model and firmware version, OS, sensor index, and connected/disconnected readings. Please do not include service tags, serial numbers, personal data or memory dumps.

## License and credits

See [LICENSE](LICENSE) for the MIT license. Dell and WD19DC are used for identification only; this project is not affiliated with or endorsed by Dell.

**BeyondTheManual — Human curiosity meets AI expertise. Measure instead of guessing. Share the findings openly.**
