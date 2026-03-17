# StandardLife-MoneyMoney

Ein inoffizielles [MoneyMoney](https://moneymoney-app.com) Web-Scraping-Plugin zur Anbindung von **Standard Life Deutschland** (`my.standardlife.de`).

> ⚠️ **Hinweis:** Dies ist kein offizielles Plugin von Standard Life oder MoneyMoney. Die Nutzung erfolgt auf eigene Verantwortung.

---

## Features

- ✅ Zeigt den aktuellen Vertragswert direkt in MoneyMoney an
- ✅ Unterstützt mehrere Verträge
- ✅ Automatischer Login und Logout
- ✅ Funktioniert mit dem Produkt „Suxxess" und anderen Standard Life Produkten

---

## Voraussetzungen

- [MoneyMoney](https://moneymoney-app.com) für macOS (Version 2.4 oder neuer)
- Ein aktives Kundenkonto bei [my.standardlife.de](https://my.standardlife.de)

---

## Installation

### Schritt 1 – Plugin-Datei herunterladen

Lade die Datei `StandardLife.lua` aus diesem Repository herunter:

- Klicke oben rechts auf den grünen Button **„Code"**
- Wähle **„Download ZIP"**
- Entpacke das ZIP und entnehme die Datei `StandardLife.lua`

### Schritt 2 – Datei in den MoneyMoney Extensions-Ordner kopieren

Öffne den Finder und navigiere zu folgendem Ordner (am einfachsten über **Gehe zu → Gehe zum Ordner…** im Finder-Menü):

```
~/Library/Containers/com.moneymoney-app.retail/Data/Library/Application Support/MoneyMoney/Extensions/
```

Kopiere `StandardLife.lua` in diesen Ordner.

> 💡 Falls der Ordner `Extensions` nicht existiert, erstelle ihn einfach.

### Schritt 3 – MoneyMoney neu starten

Starte MoneyMoney neu, damit das Plugin geladen wird.

### Schritt 4 – Konto hinzufügen

1. In MoneyMoney: **Konto → Konto hinzufügen**
2. Suche nach **„Standard Life DE"**
3. Gib deinen Benutzernamen und dein Passwort von `my.standardlife.de` ein
4. Fertig! 🎉

---

## Bekannte Einschränkungen

- Es werden keine Transaktionen abgerufen, nur der aktuelle Vertragswert
- Das Plugin nutzt Web Scraping – sollte Standard Life die Website-Struktur ändern, kann das Plugin aufhören zu funktionieren

---

## Probleme & Feedback

Falls das Plugin nicht funktioniert oder du einen Fehler gefunden hast, öffne bitte ein [Issue](../../issues) auf GitHub.

---

## Lizenz

MIT License – siehe [LICENSE](LICENSE)

---

## Autor

**Georg J. Lutz** – [@iSchorsch](https://github.com/iSchorsch)
