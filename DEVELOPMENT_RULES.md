

# MEAL PREP PLATFORM — Vývojová pravidla + technický rámec (v1)

> **Účel:** Jediný zdroj pravdy pro vývoj a rozhodování.
> **Princip:** Co není vynucené nástroji (CI / branch protection), je jen přání.
> **Jazyk týmu:** CZ/EN dle potřeby, ale pravidla jsou závazná.

---

## 1) Stack (závazné rozhodnutí)

Používáme:
- **IDE:** Visual Studio Code
- **Frontend:** Next.js (TypeScript)
- **Backend/DB/Auth:** Supabase (Postgres + Auth + RLS)
- **Hosting:** Vercel
- **VCS:** GitHub

---

## 2) Scope control (aby z toho nebyla “appka na všechno”)

### 2.1 Produktové jádro (MVP)
MVP řeší pouze:
1) **Týdenní plán (Mon–Fri)** s cook days (**Sunday + Wednesday**)
2) **Nákupní seznam** rozdělený na 2 objednávky (Sunday/Wednesday)
3) **Porce + krabičky** (multipliery per user, bez vaření zvlášť)

### 2.2 Co je mimo MVP (BACKLOG moduly)
- Sklad/inventář s množstvím/expirací (je to černá díra edge-caseů)
- Sociální vrstva (komentáře, feed, veřejné sdílení)
- AI jako “jediný mozek” plánování (AI jen generuje kandidáty; pravidla musí být deterministická)

**Pravidlo:** Jakýkoliv nápad mimo MVP se zapisuje do `BACKLOG.md`. Neimplementuje se “jen tak”.

---

## 3) Multi-tenant pravidla (rodiny / tenancy)

### 3.1 Zvolená varianta (MVP)
**Jedna databáze, všude `tenant_id`, a RLS na `tenant_id`.**

- Levné, rychlé, škáluje pro early SaaS.
- Enterprise “DB/schema per tenant” není MVP.

### 3.2 Bezpečnost dat (RLS)
- Všechny tenantové tabulky musí mít `tenant_id`.
- Všechny SELECT/INSERT/UPDATE/DELETE musí být kryté RLS policy.
- Bez RLS = bug / blocker.

---

## 4) Recepty: globální katalog + tenant kuchařka (zásadní pravidlo)

### 4.1 Globální recepty
Recepty jsou **globální** (sdílený katalog). Tenant si je nepřepisuje “v místě”.

### 4.2 Tenant kuchařka (výběr + případné přizpůsobení)
Každý tenant si recept **přidá** do vlastní kuchařky.

**Datový princip:**
- `recipes` = globální tabulka (owner = platform)
- `tenant_cookbook_entries` (nebo `tenant_recipes`) = join tabulka:
  - `tenant_id`
  - `recipe_id`
  - `status` (active/hidden)
  - `tags_override` (volitelné)
  - `notes_override` (volitelné)
  - `portion_rules_override` (volitelné)
- Pokud tenant chce “variantu”, vzniká:
  - buď **override metadata** v `tenant_cookbook_entries`
  - nebo **tenant copy** pouze jako řízená funkce (není MVP, pokud to otevře duplicity a chaos)

**Pravidlo kvality:**
Aby nákupní seznam nebyl peklo, jednotky a suroviny jsou standardizované (g/ml/ks).

---

## 5) Planner engine: deterministická pravidla první, AI až potom

### 5.1 Deterministické jádro (must)
Plánování musí být debugovatelné:
- cook days (Sunday/Wednesday)
- počet dní (Mon–Fri)
- hard constraints per user (alergie, “Petr: no legumes/bell peppers/cucumber”)
- variability rules (ne stejná večeře 2 dny po sobě)
- weekly constraints (např. 1× fish / 1× tuna / 1× shrimp pro Lůcu)

### 5.2 Role AI (optional / later)
AI je povolené pouze jako:
- generátor kandidátů (8–12 návrhů)
- pomocník pro texty, instrukce, varianty
Ne jako jediný zdroj pravdy pro výběr.

---

## 6) Git workflow (GitHub) — krokově a čistě

### 6.1 Branching
- `main` = production-ready
- `staging` = staging-ready (integrační větev)
- `feature/<name>` / `fix/<name>` / `chore/<name>`

### 6.2 PR pravidla
- Žádné přímé commity do `main` ani `staging`.
- Každá změna = PR.
- PR musí být malé (1 záměr, minimální diff).

**PR popis musí obsahovat:**
- co se změnilo (1–5 bodů)
- proč (1–3 body)
- jak otestovat (konkrétní kroky)

---

## 7) Prostředí (Vercel) — mapování na branche

- PR → **Preview deploy** (Vercel)
- `staging` → **Staging deploy**
- `main` → **Production deploy**

**Pravidlo:** Secrets a env proměnné jsou ve Vercelu/Supabase, ne v repu.

---

## 8) Clean code standard

Závazné:
- TypeScript (nové JS jen s odůvodněním)
- Čitelnost > chytrost
- Bez mrtvého kódu, bez zakomentovaných bloků
- Malé funkce, jasné názvy podle domény
- Žádné “temporary hacky” bez backlog itemu

---

## 9) CI gates (nevyjednatelné)

CI musí failnout na:
- Type errors
- Lint errors
- Test failures (jakmile testy existují)

Minimální sada:
- `npm run lint`
- `npm run typecheck`
- `npm test` (jakmile zavedeme test framework)

---

## 10) Dokumentace a rozhodnutí

- `README.md` musí obsahovat:
  - jak spustit lokálně
  - jak fungují prostředí (Preview/Staging/Prod)
  - jak funguje tenancy a recepty (globální vs tenant kuchařka)
- Ne-triviální rozhodnutí jdou do `docs/adr/` (1 rozhodnutí = 1 ADR).

---

## 11) Definition of Done (DoD)

Hotovo = pouze když:
- PR merged přes review
- CI green
- Preview ověřeno (a staging, pokud se týká)
- Bez TODO, které mění chování (TODO jen na neblokující úklid)

---

## 12) První repozitářové soubory (bootstrap checklist)

Jakmile založíme repo, musí vzniknout minimálně:
- `README.md`
- `BACKLOG.md`
- `DEVELOPMENT_RULES.md` (tento soubor)
- `.editorconfig`
- `package.json` scripts (lint/typecheck/test)
- GitHub branch protection pro `main` a `staging`

---

## 13) Exekuční protokol: úpravy kódu, VSCode kroky, Supabase (povinné)

Tento protokol platí pro jakoukoliv žádost typu:
- „uprav kód“
- „přidej balíček“
- „nastav Supabase“
- „zprovozni lokální běh“
- „dejte mi kroky ve VSCode“
- „vytvoř tabulky/policy v Supabase“

### 13.1 Formát odpovědi (must follow)
Každá instrukce musí být:
1) **Kroková** (1,2,3… žádné skoky)
2) **Deterministická** (co přesně udělat + proč)
3) **Ověřitelná** (po každém bloku kroků musí být check, co máš vidět)

Každý výstup musí obsahovat:
- **Předpoklady** (co musí být už nainstalované / nastavené)
- **Kroky** (příkazy / klikací postup ve VSCode)
- **Verification** (jak poznáš, že krok dopadl OK)
- **Rollback** (co vrátit zpět, když to spadne) — alespoň u rizikových kroků

### 13.2 Úpravy kódu (PR-ready změny)
Při každé změně kódu dodám:
- seznam souborů a přesné cesty
- konkrétní diff / úryvky kódu
- minimální rozsah (1 záměr, žádné „mimochodem“)
- lokální ověření:
  - `npm run lint`
  - `npm run typecheck`
  - `npm test` (jakmile existuje)

### 13.3 Instalace balíčků / tooling
Když řekneš „přidej balíček“ nebo „nastav tooling“, vždy dostaneš:
- příkaz (`npm i ...` / `pnpm add ...` — podle toho, co v projektu zvolíme)
- změny v `package.json`
- případné změny konfigurací (ESLint/Prettier/TS)
- ověření (spuštění skriptů + očekávaný výsledek)

### 13.4 VSCode postupy
Pokud bude potřeba krok ve VSCode, vždy to bude:
- menu/část UI (např. Extensions → hledat → Install)
- název rozšíření / nastavení (konkrétní)
- kde se to projeví (např. autoformat on save, lint warnings)
- verifikační krok (co uvidíš, jak poznáš, že funguje)

### 13.5 Supabase workflow (SQL, migrace, RLS)
Jakmile saháme na DB/Supabase, platí:
- **Schema je kód**: změny se dělají reprodukovatelně (migrace / skripty), ne „naklikám to a hotovo“.
- Každá tabulka pro tenant data musí mít `tenant_id`.
- RLS je povinné pro tenantové tabulky.

Při každém DB kroku dodám:
- SQL (CREATE TABLE / ALTER / INDEX / POLICY)
- pořadí aplikace změn
- ověření dotazy (SELECT… které musí vrátit očekávané výsledky)
- upozornění na rizika (např. locky, RLS “zamknutí sebe sama”)

### 13.6 „Stop-the-line“ pravidlo (když je něco nejasné)
Pokud chybí kritická informace, zastavíme se jen na **minimu dotazů**, typicky:
- pokrývané dny (Mon–Fri / + víkend) — pro meal prep logiku
- volba package manageru (npm vs pnpm) — pro dev workflow
- zda Supabase budeme řídit přes UI, CLI nebo obojí — pro migrace