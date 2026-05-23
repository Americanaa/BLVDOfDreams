BLVD1954 = BLVD1954 or {}
BLVD1954.Tutorial = BLVD1954.Tutorial or {}

local tutorial = BLVD1954.Tutorial

tutorial.Topics = {
    evidence_room = {
        title = "Evidence Room - Property Ledger",
        what = "This room is where officers bag, label, and secure physical or paper evidence. Every item needs chain-of-custody notes so court can trust it.",
        next = "Step 1: Collect or receive bagged evidence.\nStep 2: Store it in the locker.\nStep 3: Attach it to a case file.\nStep 4: Add a note explaining where and why it matters."
    },
    case_files = {
        title = "Case Files - Detective Folder",
        what = "Case files organize suspects, witnesses, evidence, and charges. Supervisors and the DA can review this folder before warrants.",
        next = "Step 1: Create a case title and crime type.\nStep 2: Add at least one witness statement or physical evidence item.\nStep 3: Attach supporting evidence.\nStep 4: Assign officers and submit for review."
    },
    heat_board = {
        title = "Organized Crime Heat Board",
        what = "Heat tracks how much attention criminal activity has attracted. High heat means more patrol pressure, nervous informants, and less cooperative fronts.",
        next = "Police: watch districts above alert level and build targeted cases.\nCriminals: reduce heat by laying low, running legitimate business, and stopping flashy operations."
    },
    business_fronts = {
        title = "Business Front Ledger",
        what = "Businesses can be clean, suspicious, or dirty. Ledgers and employee records can support legal trade or expose laundering and extortion patterns.",
        next = "Owners: register your business and keep records straight.\nPolice: inspect licenses and compare cash flow.\nCriminals: dirty money can be washed here, but records can become evidence."
    },
    tutorial_desk = {
        title = "City Tutorial Desk",
        what = "These advisors explain major systems in-world so nobody needs outside guides.",
        next = "Pick a desk officer profile, read the steps, then use nearby entities to perform the workflow."
    }
}

tutorial.Profiles = {
    desk_sergeant = {
        name = "Police Desk Sergeant",
        description = "Keeps patrolmen on paperwork, statements, and desk complaints.",
        briefing = "Listen close, officer: every complaint starts a paper trail. Take statements properly and never lose your chain-of-custody."
    },
    detective_lieutenant = {
        name = "Detective Lieutenant",
        description = "Runs organized crime files and approves investigation priorities.",
        briefing = "Cases are won in the folder before they are won in court. Build timelines, witnesses, and corroborating evidence."
    },
    mafia_consigliere = {
        name = "Mafia Consigliere",
        description = "Explains heat, fronts, and long-game discretion.",
        briefing = "The city forgives profit, not noise. Keep your fronts tidy, keep your men quiet, and watch your heat."
    },
    bookie_trainer = {
        name = "Bookie Trainer",
        description = "Teaches period bookmaking paperwork and runner handling.",
        briefing = "A sloppy ledger hangs a whole crew. Keep slips sorted and settle accounts before someone starts talking."
    },
    business_clerk = {
        name = "Business Clerk",
        description = "Handles licenses, records, and legitimacy checks.",
        briefing = "If your books don’t match your story, expect detectives in your back office."
    },
    court_clerk = {
        name = "Court Clerk",
        description = "Prepares warrant packets and charge summaries.",
        briefing = "Judges want specifics: who, where, when, and which exhibits prove it."
    }
}
