# ============================================================
# helper: make_ltr_subfamily_features()
# Purpose:
#   Build biologically curated LTR subfamily feature GRangeList
#   from RepeatMasker LTR elements (mm10).
#
#   - Removes internal ERV fragments (-int, _I, _I-int)
#   - Keeps only true LTR fragments
#   - Groups subfamilies based on curated literature, ref to Kawase & Ichiyanagi 2023
#
# Input:
#   ltr_gr : GRanges (repClass == "LTR"), input upstream by ## helper: load reference mm10 ()
#
# Output:
#   Named list of GRanges (LTR subfamilies)
# ============================================================

make_ltr_subfamily_features <- function(ltr_gr) {
  
  # -----------------------------
  # 1. Remove internal sequences
  # -----------------------------
  # Remove:
  #   - names ending with -int
  #   - names containing _I or _I-
  #   - names ending with _I
  # These correspond to internal ERV regions
  
  is_internal <- grepl(
    "-int$|_I($|-)|_I-int$",
    ltr_gr$repName
  )
  
  ltr_clean <- ltr_gr[!is_internal]
  
  # -----------------------------
  # 2. Define curated subfamilies
  # -----------------------------
  subfam <- GRangesList(
    
    # IAP family (multiple LTR subtypes)
    IAP = ltr_clean[grepl("^IAP", ltr_clean$repName)],
    
    # RLTR10 family
    RLTR10 = ltr_clean[grepl("^RLTR10", ltr_clean$repName)],
    
    # RLTR27
    RLTR27 = ltr_clean[grepl("^RLTR27", ltr_clean$repName)],
    
    # RLTR6
    RLTR6 = ltr_clean[grepl("^RLTR6", ltr_clean$repName)],
    
    # MT family (MTA-MTE)
    MT = ltr_clean[grepl("^MT[A-E]", ltr_clean$repName)],
    
    # MT2 family (MERVL-linked)
    MT2 = ltr_clean[grepl("^MT2", ltr_clean$repName)],
    
    # ORR1 family
    ORR1 = ltr_clean[grepl("^ORR1", ltr_clean$repName)],
    
    # RMER19B
    RMER19B = ltr_clean[grepl("^RMER19B", ltr_clean$repName)],
    
    # ETn-related LTRs
    ETn_LTR = ltr_clean[
      grepl("^(ERVB7_1-LTR|ERVB4_1C-LTR|RLTR13G|RLTRETN)", 
            ltr_clean$repName)
    ]
    
  )
  
  # -----------------------------
  # 3. Remove empty sets
  # -----------------------------
  subfam <- subfam[
    vapply(subfam, length, integer(1)) > 0
  ]
  
  return(subfam)
}


# usage
# ltr_subfamily_features <- make_ltr_subfamily_features(ltr_gr)
# 
# sapply(ltr_subfamily_features, length)