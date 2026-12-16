# Dell WD19DC – Temperaturmonitor

[English documentation](README.md)

Dieses Werkzeug ermöglicht die Überwachung eines der Dell Performance Dock WD19DC zugeordneten Temperaturkanals unter Windows über die Dell-BIOS-SMM-Schnittstelle, die mittels WMI zugänglich ist. Auf dem getesteten System waren weder zusätzliche Hardwaretreiber noch eine Installation von Dell Command | Monitor erforderlich.

Dieses unabhängige Projekt wurde von **BeyondTheManual** in Zusammenarbeit mit ChatGPT (OpenAI) entwickelt. Es dokumentiert die praktische Untersuchung eines dauerhaft laut laufenden Dockingstation-Lüfters und eines experimentell identifizierten Temperaturkanals.

## Schnellstart

1. Das Repository über **Code → Download ZIP** herunterladen und in einen lokalen Ordner entpacken.
2. Sicherstellen, dass PowerShell 7 (`pwsh.exe`) installiert und über die Umgebungsvariable PATH erreichbar ist.
3. Das [Monitorskript](WD19DC-Temperatur.cmd) vor der Ausführung prüfen und geöffnete Dokumente speichern.
4. `WD19DC-Temperatur.cmd` per Doppelklick starten und die Windows-Administratorabfrage bestätigen.
5. Die Messung mit **Strg+C** oder durch Schließen des PowerShell-Fensters beenden.

Die erste Version verwendet deutschsprachige Konsolenausgaben und zeigt etwa alle zehn Sekunden einen Messwert an:

```text
13:38:33 | WD19DC | 51 °C
13:38:43 | WD19DC | 50 °C
13:38:53 | WD19DC | 50 °C
```

`Kein Messwert` kennzeichnet einen fehlenden Messwert (Rohwert null). `Ungueltiger Messwert` bezeichnet einen gemäß Skriptfilter ungültigen Wert. Keiner dieser beiden Zustände ist als gemessene Temperatur von 0 °C zu interpretieren.

Das [optionale Icon](WD19DC-Temperatur.ico) kann einer Windows-Desktopverknüpfung zur CMD-Datei zugewiesen werden. Beide Dateien sollten an einem dauerhaften Speicherort verbleiben.

Die Startdatei verwendet Windows PowerShell, um einen PowerShell-7-Prozess mit Administratorrechten zu starten. Das darin eingebettete Skript ist lediglich zur Übergabe an diesen Prozess Base64-kodiert. Es installiert keine Software, schreibt keine Messprotokolle und nimmt keine beabsichtigten Änderungen an BIOS, Firmware oder Lüftereinstellungen vor.

## Getestete Konfiguration

| Komponente | Getestete Konfiguration |
| --- | --- |
| Notebook | Dell Precision 7750 |
| Notebook-BIOS | 1.43.0 |
| Betriebssystem | Windows 10, 64 Bit |
| PowerShell | 7.7.1 |
| Dockingstation | Dell Performance Dock WD19DC (Dual-USB-C) |
| Dock-EC-Firmware | 01.01.00.16 |
| Dock-MST-Firmware | 05.07.08 |
| Dock-Gen1-/Gen2-Hub-Firmware | 01.25 / 01.66 |
| BIOS-Grafikmodus während der Temperaturmessungen | SwitchableGraphics aktiviert; GraphicSpecMode aktiviert |
| Testzeitraum | 15.–16. Dezember 2026 |

Ausschließlich diese Konfiguration wurde getestet. Die Kompatibilität mit anderen Computern, BIOS-Versionen oder Dockingstationen wurde nicht nachgewiesen. Eine Änderung des Grafikmodus ist keine dokumentierte Voraussetzung für den Monitor; ihre Notwendigkeit wurde nicht getestet.

## Technischer Befund

Die vorhandene Dell-ACPI/WMI-Diagnoseschnittstelle war über folgende Parameter zugänglich:

| Parameter | Wert |
| --- | --- |
| WMI-Namespace | `root\dcim\sysman\diagnostics` |
| Klasse | `LegacyDiags` |
| Methode | `Execute` |
| SMM-Befehl (EAX) | `0x10A3` (Temperatur lesen) |
| Sensorindex (EBX) | `6` |
| ECX-/EDX-Eingabe | `0` |

Jedes Eingaberegister wird als vier Byte langes Little-Endian-Array übergeben. Die dokumentierte Schnittstelle liefert die Temperatur im niederwertigsten Byte von EAX. Bei gültigen Messwerten des getesteten Systems waren die übrigen Bytes null, entsprechend der Auswertung im bereitgestellten Skript.

Der SMM-Befehl selbst war bereits durch die Linux-Kernel-Community dokumentiert. Die spezifische Erkenntnis dieses Projekts ist die experimentelle Zuordnung des Sensorindex 6 zur WD19DC auf der getesteten Windows-/Dell-Konfiguration.

### Trenn- und Wiederanschlusstest

| Zustand | EAX-Rohwert | Interpretation |
| --- | --- | --- |
| Dockingstation angeschlossen | `0x00000035` | 53 °C |
| Dockingstation getrennt | `0x00000000` | Kein Messwert |
| Dockingstation erneut angeschlossen | `0x00000035` | 53 °C |

Dieser Versuch stützt die Zuordnung von Kanal 6 zur Dockingstation. Die genaue physische Sensorposition, die Kalibrierung und der interne Übertragungsweg wurden nicht unabhängig verifiziert. Abfragen des Sensortyps waren beim getesteten BIOS erfolglos. Das Werkzeug misst keine Lüfterdrehzahl und steuert den Lüfter nicht.

## Thermische Fehlersuche: vorläufige Fallstudie

Das ursprüngliche Fehlerbild war ein dauerhaft mit offenbar maximaler Drehzahl laufender Dockingstation-Lüfter. Bei einem Kaltstart mit ausschließlich angeschlossenem Netzteil blieb der Lüfter nach einem kurzen anfänglichen Anlauf ruhig. Nach Anschluss des Notebooks wurde der Lüfter nach 141 Sekunden laut und blieb es auch nach der Trennung vom Notebook.

Beim Hochdrehen des Lüfters betrug die gemeldete Temperatur 48 °C und lag damit unter dem zuvor beobachteten Maximum von 52 °C. Zahlreiche Temperaturabfragen lieferten trotz angeschlossener Dockingstation den Rohwert null.

Anschließend wurde die Dockingstation zerlegt. Das ursprüngliche Wärmeleitpad war sehr hart und wies deutliche Bauteilabdrücke auf. Es wurde mechanisch mit gewöhnlichem Silikonfett bearbeitet und die Dockingstation wieder zusammengebaut. Dabei ergab sich folgender Vergleich:

| Beobachtung | Vor dem Zusammenbau | Nach dem Zusammenbau |
| --- | ---: | ---: |
| Messungen bei angeschlossener Dockingstation | 39 | 67 |
| Gültige Messwerte | 13 | 67 |
| Fehlende Messwerte | 26 | 0 |
| Maximale gemeldete Temperatur | 52 °C | 52 °C |
| Lüfterverhalten | Nach dem Hochdrehen dauerhaft laut | Während der Beobachtung leise oder nicht hörbar |

Es handelt sich um Beobachtungen aus zwei unterschiedlichen Messreihen, nicht um ein kontrolliertes thermisches Experiment. Zusammenbau, Stromunterbrechung und Bearbeitung des Pads wurden nicht als einzelne Einflussgrößen untersucht. Die Ursache der Verbesserung ist daher unbekannt. Die Lüfterdrehzahl konnte nicht direkt gemessen werden. Weitere interne Sensoren oder lokale Übertemperaturen wurden nicht erfasst.

Gewöhnliches Silikonfett wird **nicht als Ersatz für ein korrekt spezifiziertes Wärmeleitpad empfohlen**. Zum Zeitpunkt dieser Dokumentation war ein Ersatzpad bestellt, aber noch nicht eingebaut. Die ursprüngliche Padstärke, der langfristige Reparaturerfolg und ein möglicher Zusammenhang mit früheren Windows-Abstürzen sind weiterhin ungeklärt.

## Sicherheit und Einschränkungen

Dies ist ein experimentelles, unabhängiges Diagnosewerkzeug und kein offizielles Dell-Programm. Der SMM-Temperaturbefehl dient dem Lesen von Messwerten; Diagnoseschnittstellen auf Firmwareebene können dennoch Nebenwirkungen haben. Die Linux-Kernel-Dokumentation beschreibt mögliche kurzzeitige Systemunterbrechungen und Audiostörungen bei bestimmten Dell-Systemen. Vor der Verwendung geöffnete Dokumente speichern, keine parallelen Instanzen ausführen und die Messung bei unerwartetem Verhalten beenden. Das Abfrageintervall von zehn Sekunden wurde auf dem getesteten System verwendet, ist jedoch nicht allgemein als sicher validiert.

Die gemeldete Temperatur ist kein Nachweis dafür, dass sämtliche Komponenten der Dockingstation ausreichend gekühlt werden. Das Werkzeug ersetzt weder thermische Schutzfunktionen noch eine fachgerechte Hardwarediagnose. Die automatische Lüfterregelung darf nicht deaktiviert oder übersteuert werden.

## Quellen

- [Linux-Kernel-Dokumentation: dell-smm-hwmon](https://www.kernel.org/doc/html/latest/hwmon/dell-smm-hwmon.html) — WMI-Schnittstelle, Bedeutung der SMM-Befehle und Firmware-Einschränkungen.
- [Dell WD19DC – Handbücher und Dokumente](https://www.dell.com/support/product-details/de-de/product/dell-wd19dc-dock/resources/manuals) — offizielle Dokumentation zur Dockingstation.
- [Dell Support: Error Your Dock Fan Has Failed](https://www.dell.com/support/kbdoc/en-us/000130177/aew-wd19-sc-dc-tb-error-your-dock-fan-has-failed) — Hinweise des Herstellers zur Fehlersuche.

## Mitwirken

Unabhängige Reproduktionen sind ausdrücklich willkommen. Bei der Meldung von Ergebnissen bitte Notebookmodell, BIOS-Version, Dockingstation-Modell und Firmwareversion, Betriebssystem, Sensorindex sowie Messwerte bei angeschlossener und getrennter Dockingstation angeben. Bitte keine Service-Tags, Seriennummern, personenbezogenen Daten oder Speicherabbilder veröffentlichen.

## Lizenz und Mitwirkende

Es gilt die MIT-Lizenz, siehe [LICENSE](LICENSE). Dell und WD19DC dienen ausschließlich der Produktidentifikation. Dieses Projekt steht in keiner Verbindung zu Dell und wird nicht von Dell unterstützt.

**BeyondTheManual — Menschliche Neugier trifft auf KI-Expertise. Messen statt raten. Erkenntnisse offen teilen.**
