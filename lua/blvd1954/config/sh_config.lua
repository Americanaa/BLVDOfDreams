BLVD1954 = BLVD1954 or {}
BLVD1954.Config = BLVD1954.Config or {}

local cfg = BLVD1954.Config

cfg.Debug = false
cfg.DataFile = "blvd1954/foundation_data_v1.json"
cfg.UseDistance = 160

cfg.Modules = {
    evidence = true,
    casefiles = true,
    heat = true,
    business = true,
    tutorial = true
}

cfg.MaxTextLength = {
    short = 64,
    medium = 256,
    long = 1024
}

cfg.Roles = {
    policeTags = {
        "police",
        "officer",
        "detective",
        "deputy",
        "marshal"
    },
    supervisorTags = {
        "captain",
        "lieutenant",
        "sergeant",
        "district attorney",
        "da"
    },
    mafiaTags = {
        "mafia",
        "mob",
        "syndicate",
        "family"
    }
}

cfg.EvidenceTypes = {
    betting_slip = {name = "Betting Slip", quality = 2, category = "document"},
    ledger = {name = "Ledger", quality = 5, category = "document"},
    fingerprints = {name = "Fingerprints", quality = 4, category = "physical"},
    photograph = {name = "Photograph", quality = 3, category = "document"},
    marked_bills = {name = "Marked Bills", quality = 5, category = "financial"},
    witness_statement = {name = "Witness Statement", quality = 3, category = "testimonial"},
    blackmail_photos = {name = "Blackmail Photos", quality = 4, category = "document"},
    stolen_contracts = {name = "Stolen Contracts", quality = 4, category = "document"},
    shipment_serial_numbers = {name = "Shipment Serial Numbers", quality = 3, category = "document"},
    tire_tracks = {name = "Tire Tracks", quality = 2, category = "physical"},
    matchbooks = {name = "Matchbook", quality = 2, category = "physical"},
    business_records = {name = "Business Records", quality = 4, category = "financial"}
}

cfg.Heat = {
    maxHeat = 100,
    passiveDecay = 1,
    passiveDecayInterval = 300,
    districtAlertThreshold = 45,
    businessCooperationPenalty = 55,
    buyerPricePenaltyThreshold = 60
}

cfg.Business = {
    frontTypes = {
        "barber_shop",
        "florist",
        "restaurant",
        "boxing_gym",
        "record_shop",
        "tailor",
        "nightclub",
        "taxi_company",
        "warehouse",
        "film_equipment_rental_office",
        "private_social_club"
    },
    defaultLicenseDays = 14,
    maxDepositPerAction = 5000,
    launderRate = 0.75
}

cfg.Case = {
    witnessRequirement = 1,
    minPhysicalForWarrant = 1
}
