# BLVD 1954 Foundation Phase (Systems 1-4 + 13 Core)

This phase delivers the foundational framework for:

1. Evidence Framework
2. Case File System
3. Heat System
4. Business Front System
5. In-Game Tutorial and Help Framework

All systems are server-authoritative, validated by role and distance, and structured so later mafia modules (protection, bookmaking, den raids, blackmail, loans, informants) can plug into the same data and evidence/case backbone.

---

## 1) File / Folder Structure

```text
lua/
  autorun/
    blvd1954_foundation.lua

  blvd1954/
    config/
      sh_config.lua
    core/
      sh_core.lua
      sv_data.lua
      sv_network.lua
      cl_style.lua
    modules/
      evidence/
        sh_evidence.lua
        sv_evidence.lua
        cl_evidence.lua
      casefiles/
        sh_casefiles.lua
        sv_casefiles.lua
        cl_casefiles.lua
      heat/
        sh_heat.lua
        sv_heat.lua
        cl_heat.lua
      business/
        sh_business.lua
        sv_business.lua
        cl_business.lua
      tutorial/
        sh_tutorial.lua
        sv_tutorial.lua
        cl_tutorial.lua

  entities/
    blvd_evidence_room/
      shared.lua
      init.lua
      cl_init.lua
    blvd_evidence_item/
      shared.lua
      init.lua
      cl_init.lua
    blvd_case_desk/
      shared.lua
      init.lua
      cl_init.lua
    blvd_oc_board/
      shared.lua
      init.lua
      cl_init.lua
    blvd_business_clerk/
      shared.lua
      init.lua
      cl_init.lua
    blvd_tutorial_npc/
      shared.lua
      init.lua
      cl_init.lua

docs/
  FOUNDATION_PHASE1.md
```

---

## 2) How This Works for Criminals

- Criminal activity (especially suspicious deposits and laundering through fronts) now creates heat and paper trails.
- Dirty/suspicious business workflows can build long-form RP because they generate:
  - accumulating heat for businesses/districts,
  - ledger trail risk,
  - potential police inspections and business-record evidence.
- Mafia-connected players can use the “Lay Low” action to reduce pressure slowly instead of a grind reset mechanic.
- The system supports future rackets/bookmaking by already having:
  - reusable evidence creation (`BLVD1954.Evidence.CreateEvidence`),
  - case attachment hooks,
  - heat escalation and decay loops.

---

## 3) How This Works for Police

- Officers collect scene evidence into chain-of-custody bags and secure it in evidence room lockers.
- Detectives build case files with suspects/victims/witnesses/evidence/charges and can run warrant-readiness checks.
- Supervisors/DA-role tags can sign reviews on case files.
- Organized crime detectives use the heat board to track high-pressure districts and annotate observations.
- Police inspections of fronts can produce high-value business-record evidence tied to likely laundering patterns.

---

## 4) Civilians / Business Owners

- Civilians can register businesses, track legitimate records, and build a visible legal paper trail.
- Owners may still engage in suspicious/dirty workflows, but these now risk escalating heat and investigations.
- Staff/employee records and ledger notes provide story hooks for witnesses, audits, and investigative interviews.
- Help-driven UI explains every next step in-world (no external docs required).

---

## 5) Entity / Item / Menu Breakdown

### Entities

1. `blvd_evidence_room`
   - Police-only evidence ledger and locker interactions.
   - Opens evidence menu.

2. `blvd_evidence_item`
   - Scene evidence pickup marker.
   - Police can bag on use.

3. `blvd_case_desk`
   - Detective folder workstation.
   - Opens case file manager.

4. `blvd_oc_board`
   - District heat / organized crime pressure board.
   - Opens heat board UI.

5. `blvd_business_clerk`
   - Business registration + financial record menu.
   - Includes inspection workflow for police.

6. `blvd_tutorial_npc`
   - In-world tutorial contact.
   - Provides the six requested advisor profiles in the tutorial menu:
     - Police Desk Sergeant
     - Detective Lieutenant
     - Mafia Consigliere
     - Bookie Trainer
     - Business Clerk
     - Court Clerk

### Menus

All major menus include:

- “What is this?”
- “What do I do next?”
- step-by-step instruction labels
- roleplay tooltips
- failure guidance messages

Implemented menus:

- Evidence Room Menu
- Detective Case Files Menu
- Organized Crime Heat Board Menu
- Business Front Registry Menu
- City Tutorial Desk Menu

---

## 6) Core Security / Validation Design

- Server-authoritative net handling only.
- Server validates:
  - player validity,
  - role permissions (police/supervisor/mafia tags),
  - entity class and interaction distance,
  - evidence/case/business ID existence,
  - amount ranges and non-negative values,
  - text length and sanitization.
- Client never directly mutates authoritative records.
- Chain-of-custody maintained server-side with actor/time/notes/case links.

---

## 7) Persistence

- JSON persistence file:
  - `data/blvd1954/foundation_data_v1.json`
- Stores:
  - evidence records,
  - case files,
  - heat buckets,
  - business records,
  - tutorial-read flags,
  - next ID counters.
- Save is queued to reduce write spam.

---

## 8) Testing Checklist

1. Load gamemode and verify no startup Lua errors.
2. Spawn entities:
   - `blvd_evidence_room`
   - `blvd_case_desk`
   - `blvd_oc_board`
   - `blvd_business_clerk`
   - `blvd_tutorial_npc`
3. Run `blvd1954_spawn_evidence ledger` as admin.
4. As police role:
   - bag evidence,
   - store in locker,
   - attach to case.
5. Create case:
   - add suspect and witness,
   - add note,
   - run warrant check.
6. As supervisor/DA-tag role:
   - review/sign case.
7. Register business as civilian:
   - deposit legal and suspicious income,
   - launder portion.
8. As police:
   - inspect business,
   - confirm evidence item gets created when irregularities exist.
9. Use heat board:
   - verify district values,
   - annotate district,
   - refresh board.
10. Open tutorial:
    - verify all six advisor profiles and topic cards.
11. Restart server:
    - verify data restored from JSON.

---

## 9) Common Errors + Fixes

1. **“Stand at [entity] first”**
   - Move within interaction distance (`Config.UseDistance`) and use the correct entity.

2. **“Only police can…”**
   - Ensure job/team name contains a configured police tag in `sh_config.lua`.

3. **Case warrant not ready**
   - Add at least one witness or physical evidence item.

4. **Business action denied**
   - Only owner/admin can manage private business records.

5. **No net message response**
   - Confirm addon loaded and `sv_network.lua` runs before module net usage.

6. **Money actions fail**
   - Integrate your gamemode’s money API in `sh_core.lua` wrappers if needed.

---

## 10) Player-Facing In-Game Explanation (Short)

> **Welcome to Boulevard of Dreams, 1954.**  
> The city runs on paper trails, whispers, and reputation.  
> Police: build real case files with witness statements and physical evidence.  
> Criminals: every shortcut makes money but leaves heat and records behind.  
> Business owners: keep your books straight, because a bad ledger can ruin a career.  
> If you’re lost, ask a tutorial contact and follow the “What do I do next?” prompts.
