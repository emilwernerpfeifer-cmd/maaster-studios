# Maaster Studios — Backend verbinden

Die Website läuft als statische GitHub-Pages-Seite. Anmeldung, Kontaktformular und Admin-Dashboard verwenden Supabase. Der Code ist vorbereitet, aber die Live-Funktionen bleiben deaktiviert, bis ein Supabase-Projekt verbunden ist.

## 1. Supabase einrichten
1. Erstelle oder öffne dein Supabase-Projekt.
2. Öffne **SQL Editor** und führe `supabase/schema.sql` vollständig aus.
3. Öffne **Project Settings → API** und kopiere die Project URL sowie den Publishable/anon key.
4. Trage beide Werte in `supabase-config.js` ein. Dort gehört niemals ein `service_role`-Key hinein.
5. Lege in Supabase Auth die gewünschte E-Mail-Bestätigung fest. Für echte öffentliche Accounts sollte E-Mail-Bestätigung eingeschaltet bleiben.

## 2. Admin-Konto freischalten
1. Registriere dich auf der Website mit deiner Studio-E-Mail.
2. Bestätige die E-Mail-Adresse.
3. Führe im Supabase SQL Editor die letzte auskommentierte `UPDATE public.profiles`-Anweisung aus und ersetze `YOUR-EMAIL` durch genau diese E-Mail-Adresse.
4. Danach erscheint **Studio Desk** nur für dieses Admin-Konto. Besucher erhalten automatisch die Rolle `member`.

## 3. Discord
Als Discord-Kontakt wird der Nutzername **emilio100267** angezeigt. Ein direkt anklickbarer Discord-Profillink benötigt zusätzlich die Discord-Nutzer-ID oder einen Einladungslink; beides wird nicht geraten.

## Enthaltene Funktionen
- Besucher-Registrierung und E-Mail/Passwort-Anmeldung
- Kontaktformular ohne Anmeldepflicht
- Nachrichten-Eingang nur für Admins
- Devlog-Veröffentlichung im Studio Desk
- Öffentliche Anzeige veröffentlichter Updates
- Row Level Security für Tabellen und Rollen

## Datenschutz & Sicherheit
Es werden nur die für Konto oder Kontakt notwendigen Angaben verarbeitet. Es gibt keine öffentliche Nachrichtenliste und Besucher können ihre Rolle nicht selbst ändern. Der Browser erhält ausschließlich den Supabase Publishable/anon key; niemals einen Service-Role-Key. Das Kontaktformular speichert Nachrichten in Supabase, sendet aber noch keine E-Mail-Benachrichtigung.
