# MultiLogin Hub

MultiLogin Hub ist eine Flutter-App für Taxiunternehmen, die mehrere Logins für **eine** Website (PortalPlus) verwalten und blitzschnell zwischen Accounts wechseln müssen. Standardmäßig arbeitet die App über WebView-Sessions mit getrennten Storage-Containern (Option B). Falls eine API/OAuth später verfügbar ist, ist eine Option-A-Integration vorgesehen.

## Setup & Run
```bash
flutter pub get
flutter run
```

## Konfiguration
Die zentrale Konfiguration liegt in `lib/core/config/app_config.dart`:
- `baseUrl` (PortalPlus URL)
- `loginSuccessDetection` (URL-Pattern/Cookie-Heuristik)
- `logoutUrl` (optional)

## Login Success Detection anpassen
In `AppConfig.loginSuccessDetection` kannst du z. B.:
- Ein URL-Pattern angeben (z. B. `/dashboard`)
- Einen Cookie-Namen prüfen
- Ein DOM-Element (später via JS-Bridge) abfragen

## Einschränkungen / Hinweise
- Ohne API arbeiten wir mit WebView-Session-Isolation. Je nach Website können SameSite- oder HttpOnly-Cookies das Verhalten einschränken.
- Für robuste Multi-Session-Unterstützung nutzt die App pro Account eine eigene WebView-Partition (Storage-Key). Falls das WebView-Package diese Isolation nicht zuverlässig bietet, muss auf ein Package wie `flutter_inappwebview` mit `userDataDirectory`/`sharedCookiesEnabled` gewechselt werden.

## Architektur-Entscheidung
- **Default: Option B (WebView + Session-Isolation)**, da keine API vorhanden ist.
- **Option A** ist als Interface vorbereitet (Token/Session-Store).

